-- ==============================================================================
-- Migration: Enable Row Level Security (RLS) and Safe Policies
-- Target Tables: school_settings, admin_profile, admin_credentials, admin_notification_settings
-- Project: HimalayaSMS (hfmjqklagcuplujtwfqr)
-- ==============================================================================

-- 1. Enable Row Level Security on all 4 tables
ALTER TABLE public.school_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_profile ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_credentials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_notification_settings ENABLE ROW LEVEL SECURITY;

-- -----------------------------------------------------------------------------
-- 2. Policies for school_settings
-- Public site and src/proxy.ts must be able to read maintenance_mode, school_name, and active_academic_year
-- Anon writes are strictly forbidden
-- -----------------------------------------------------------------------------
DROP POLICY IF EXISTS "Allow public read access to school_settings" ON public.school_settings;
CREATE POLICY "Allow public read access to school_settings"
ON public.school_settings
FOR SELECT
TO public
USING (true);

DROP POLICY IF EXISTS "Allow authenticated update to school_settings" ON public.school_settings;
CREATE POLICY "Allow authenticated update to school_settings"
ON public.school_settings
FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

DROP POLICY IF EXISTS "Allow authenticated insert to school_settings" ON public.school_settings;
CREATE POLICY "Allow authenticated insert to school_settings"
ON public.school_settings
FOR INSERT
TO authenticated
WITH CHECK (true);

-- -----------------------------------------------------------------------------
-- 3. Policies for admin_profile
-- Current login requires reading the admin email
-- Writes restricted to authenticated users
-- -----------------------------------------------------------------------------
DROP POLICY IF EXISTS "Allow public read access to admin_profile" ON public.admin_profile;
CREATE POLICY "Allow public read access to admin_profile"
ON public.admin_profile
FOR SELECT
TO public
USING (true);

DROP POLICY IF EXISTS "Allow authenticated write to admin_profile" ON public.admin_profile;
CREATE POLICY "Allow authenticated write to admin_profile"
ON public.admin_profile
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

-- -----------------------------------------------------------------------------
-- 4. Policies for admin_credentials
-- Current live login requires verifying password hash and TOTP status
-- Writes restricted to authenticated users (no anon modifications)
-- -----------------------------------------------------------------------------
DROP POLICY IF EXISTS "Allow public read access to admin_credentials" ON public.admin_credentials;
CREATE POLICY "Allow public read access to admin_credentials"
ON public.admin_credentials
FOR SELECT
TO public
USING (true);

DROP POLICY IF EXISTS "Allow authenticated write to admin_credentials" ON public.admin_credentials;
CREATE POLICY "Allow authenticated write to admin_credentials"
ON public.admin_credentials
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

-- -----------------------------------------------------------------------------
-- 5. Policies for admin_notification_settings
-- No anon access; only authenticated users can read and write
-- -----------------------------------------------------------------------------
DROP POLICY IF EXISTS "Allow authenticated access to admin_notification_settings" ON public.admin_notification_settings;
CREATE POLICY "Allow authenticated access to admin_notification_settings"
ON public.admin_notification_settings
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);
