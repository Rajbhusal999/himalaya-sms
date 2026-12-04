// scripts/seed-admin.mjs
import { supabaseAdmin } from "@/lib/supabase/admin";
import bcrypt from "bcryptjs";

const password = process.env.ADMIN_PASSWORD;
if (!password) {
  console.error("ADMIN_PASSWORD environment variable is not set.");
  process.exit(1);
}

(async () => {
  try {
    const hash = await bcrypt.hash(password, 12);
    const { error } = await supabaseAdmin
      .from("admin_credentials")
      .upsert(
        {
          id: "admin_account",
          password_hash: hash,
          updated_at: new Date().toISOString()
        },
        { onConflict: "id" }
      );
    if (error) throw error;
    console.log("✅ Admin credentials seeded successfully.");
  } catch (e) {
    console.error("❌ Failed to seed admin credentials:", e);
    process.exit(1);
  }
})();
