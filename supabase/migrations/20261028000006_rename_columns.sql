-- supabase/migrations/20261028000006_rename_columns.sql
-- Rename class_applied ↔ applied_class for consistency (example on ledger table)

-- Adjust table name as needed; replace `ledger_entries` with the actual table.
alter table public.ledger_entries rename column class_applied to applied_class_temp;
alter table public.ledger_entries rename column applied_class to class_applied;
alter table public.ledger_entries rename column applied_class_temp to applied_class;
