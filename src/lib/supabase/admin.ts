// src/lib/supabase/admin.ts
import { createClient } from "@supabase/supabase-js";

/**
 * Service‑role Supabase client used for privileged server‑side operations.
 * Uses the `SUPABASE_SERVICE_ROLE_KEY` environment variable which should be kept
 * server‑only and never exposed to the browser.
 */
export const supabaseAdmin = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
);

// Optional helper type export
export type SupabaseAdmin = typeof supabaseAdmin;
