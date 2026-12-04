-- ==============================================================================
-- Migration: Tighten Public-Facing Tables (Safe Step)
-- Target Tables: admissions, ratings, news, messages
-- Project: HimalayaSMS (hfmjqklagcuplujtwfqr)
-- ==============================================================================

-- 1. Table: admissions
-- - Keep anon INSERT: required by /apply form for public applicants.
-- - Retain anon SELECT & UPDATE temporarily: admin dashboard (/admin/dashboard),
--   ManageAdmissions.tsx, and print forms (/admin/admissions/print/[id]) currently
--   query and update admissions using the client-side anon key until Supabase Auth is completed.
-- - SAFE CHANGE: Drop anon DELETE policy. No component in the application deletes admissions.
DROP POLICY IF EXISTS "Enable delete for anon users" ON public.admissions;

-- 2. Table: ratings
-- - Keep public SELECT & INSERT: required by landing page (PublicRatings.tsx).
-- - NOTE: Admin deleting ratings in ManageRatings.tsx currently relies on the anon key.
--   Restricting DELETE exclusively to signed-in admins is deferred to the Supabase Auth step.

-- 3. Table: news
-- - Keep anon SELECT: required by public NewsTicker.tsx and /recent-news page.
-- - NOTE: Admin adding and deleting news in ManageNews.tsx currently relies on the anon key.
--   Removing anon INSERT and DELETE is deferred to the Supabase Auth step.

-- 4. Table: messages (staff chat)
-- - NOTE: Staff chat in StaffChat.tsx (used in /teacher/dashboard and /admin/dashboard)
--   currently connects via the client-side anon key because staff users have not yet
--   been migrated to Supabase Auth.
--   Removing public read/insert is deferred to the Supabase Auth step.
