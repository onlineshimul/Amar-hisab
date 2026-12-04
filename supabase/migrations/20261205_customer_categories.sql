-- Customer ledger category support. Safe to run more than once.
alter table public.ledger_entries
  add column if not exists category text not null default 'অন্যান্য';

create index if not exists ledger_entries_user_date_idx
  on public.ledger_entries (user_id, entry_date desc);

create index if not exists ledger_entries_ledger_date_idx
  on public.ledger_entries (ledger_id, entry_date desc);
