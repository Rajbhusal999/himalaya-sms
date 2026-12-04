-- supabase/migrations/20261028000003_drop_password_columns.sql
-- Remove plaintext password columns from teachers and accountant_credentials

alter table public.teachers drop column if exists password;
alter table public.accountant_credentials drop column if exists password;
