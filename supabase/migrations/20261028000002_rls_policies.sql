-- supabase/migrations/20261028000002_rls_policies.sql
-- Row Level Security policies to lock down anon role

revoke all on schema public from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;

-- Example policies (adjust per table as needed)
create policy "teachers_select" on teachers for select using (auth.role() = 'authenticated');
create policy "teachers_update" on teachers for update using (auth.role() = 'admin');
create policy "accountant_select" on accountant_credentials for select using (auth.role() = 'authenticated');
create policy "accountant_update" on accountant_credentials for update using (auth.role() = 'admin');
-- Add similar policies for other tables (students, vouchers, etc.)
