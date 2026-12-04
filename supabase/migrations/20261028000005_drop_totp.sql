-- supabase/migrations/20261028000005_drop_totp.sql
-- Remove TOTP secret column from admin_credentials

alter table public.admin_credentials drop column if exists totp_secret;
alter table public.admin_credentials drop column if exists totp_enabled;
