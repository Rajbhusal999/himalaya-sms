import { supabase } from "@/lib/supabase/client";
import * as OTPAuth from "otpauth";
import bcrypt from "bcryptjs";

// Removed hard‑coded admin password. Use an environment variable for seeding.
// const DEFAULT_ADMIN_PASSWORD = "RJAryan@986107"; // <-- deprecated
const SALT = "_shbs_secure_salt_2083";

/**
 * Computes a secure SHA-256 cryptographic hash of a password with salt.
 */
/*
 * Legacy SHA‑256 hash (kept for backward compatibility where needed).
 */
export async function hashPasswordSHA256(password: string): Promise<string> {
  const encoder = new TextEncoder();
  const data = encoder.encode(password + SALT);
  const hashBuffer = await crypto.subtle.digest("SHA-256", data);
  const hashArray = Array.from(new Uint8Array(hashBuffer));
  return hashArray.map((b) => b.toString(16).padStart(2, "0")).join("");
}

/**
 * Bcrypt‑based password hash used for admin, teachers, and accountants.
 * The salt rounds are set to 12 for a good security‑performance trade‑off.
 */
export async function hashPasswordBcrypt(password: string): Promise<string> {
  const saltRounds = 12;
  const hash = await bcrypt.hash(password, saltRounds);
  return hash;
}

/**
 * Verify a bcrypt password against a stored hash.
 */
export async function verifyPasswordBcrypt(hash: string, input: string): Promise<boolean> {
  return bcrypt.compare(input, hash);
}

/**
 * Retrieves the stored bcrypt password hash for the admin account.
 * If no hash exists, the function throws – the admin must be seeded via the
 * `scripts/seed-admin.mjs` script which reads `process.env.ADMIN_PASSWORD`.
 */
export async function getStoredAdminPasswordHash(): Promise<string> {
  const { data, error } = await supabase
    .from("admin_credentials")
    .select("password_hash")
    .eq("id", "admin_account")
    .single();

  if (error) {
    throw new Error("Admin credentials not found. Run the seed script.");
  }
  if (!data || !data.password_hash) {
    throw new Error("Admin password hash missing. Run the seed script.");
  }
  return data.password_hash;
}

/**
 * Verifies an entered password against the stored SHA-256 password hash.
 */
export async function verifyAdminPassword(inputPassword: string): Promise<boolean> {
  const storedHash = await getStoredAdminPasswordHash();
  return verifyPasswordBcrypt(storedHash, inputPassword);
}

/**
 * Updates the admin password in Supabase database using bcrypt.
 */
export async function updateAdminPasswordHash(newPassword: string): Promise<boolean> {
  const newHash = await hashPasswordBcrypt(newPassword);
  const payload = {
    id: "admin_account",
    password_hash: newHash,
    updated_at: new Date().toISOString(),
  };

  const { error } = await supabase
    .from("admin_credentials")
    .upsert(payload, { onConflict: "id" });

  if (error) {
    throw new Error(error.message);
  }

  return true;
}

// ────────────────────────────────────────────────────────────────────────────
// TOTP / 2FA Helpers
// ────────────────────────────────────────────────────────────────────────────

/**
 * Generates a cryptographically random Base32 TOTP secret (20 bytes → 32 Base32 chars).
 */
export function generateTOTPSecret(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(20));
  // Base32 encode (RFC 4648)
  const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  let secret = "";
  let buffer = 0;
  let bitsLeft = 0;
  for (const byte of bytes) {
    buffer = (buffer << 8) | byte;
    bitsLeft += 8;
    while (bitsLeft >= 5) {
      bitsLeft -= 5;
      secret += chars[(buffer >> bitsLeft) & 31];
    }
  }
  if (bitsLeft > 0) {
    secret += chars[(buffer << (5 - bitsLeft)) & 31];
  }
  return secret;
}

/**
 * Returns an otpauth:// URI for QR code generation.
 * @param secret  - Base32 TOTP secret
 * @param email   - Admin email to show as the account label in the authenticator app
 */
export function getTOTPUri(secret: string, email: string = "Admin"): string {
  const totp = new OTPAuth.TOTP({
    issuer: "Himalaya SMS",
    label: email,          // ← shows the real email in Google Authenticator
    algorithm: "SHA1",
    digits: 6,
    period: 30,
    secret: OTPAuth.Secret.fromBase32(secret),
  });
  return totp.toString();
}

/**
 * Verifies a 6-digit TOTP token against the given secret.
 * Allows ±1 time-step window for clock drift.
 */
export function verifyTOTPToken(secret: string, token: string): boolean {
  try {
    const totp = new OTPAuth.TOTP({
      issuer: "Himalaya SMS",
      label: "Admin",
      algorithm: "SHA1",
      digits: 6,
      period: 30,
      secret: OTPAuth.Secret.fromBase32(secret),
    });
    const delta = totp.validate({ token, window: 1 });
    return delta !== null;
  } catch {
    return false;
  }
}

/**
 * Fetches the 2FA status (enabled + secret) from Supabase.
 */
export async function get2FAStatus(): Promise<{ enabled: boolean; secret: string | null }> {
  try {
    const { data, error } = await supabase
      .from("admin_credentials")
      .select("totp_enabled, totp_secret")
      .eq("id", "admin_account")
      .single();

    if (data && !error) {
      return { enabled: data.totp_enabled ?? false, secret: data.totp_secret ?? null };
    }
  } catch (e) {
    console.warn("Could not fetch 2FA status from Supabase.", e);
  }
  return { enabled: false, secret: null };
}

/**
 * Saves the TOTP secret and enables 2FA in Supabase.
 * Uses a two-step approach:
 *  1. Ensure the admin_credentials row exists (upsert with password_hash).
 *  2. Update only the TOTP columns.
 */
export async function enable2FA(secret: string): Promise<void> {
  // Step 1: Make sure the row exists with a valid password_hash
  const existingHash = await getStoredAdminPasswordHash();
  await supabase
    .from("admin_credentials")
    .upsert(
      {
        id: "admin_account",
        password_hash: existingHash,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "id" }
    );

  // Step 2: Update only the TOTP fields (no risk of null password_hash)
  const { error } = await supabase
    .from("admin_credentials")
    .update({ totp_secret: secret, totp_enabled: true, updated_at: new Date().toISOString() })
    .eq("id", "admin_account");

  if (error) throw new Error(error.message);
}


/**
 * Disables 2FA in Supabase (clears secret).
 */
export async function disable2FA(): Promise<void> {
  const { error } = await supabase
    .from("admin_credentials")
    .update({ totp_secret: null, totp_enabled: false, updated_at: new Date().toISOString() })
    .eq("id", "admin_account");
  if (error) throw new Error(error.message);
}
