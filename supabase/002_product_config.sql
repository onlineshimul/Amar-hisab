-- Amar Hisab product configuration and admin review policies
-- Run after schema.sql in Supabase SQL Editor.

create table if not exists public.app_settings (
  setting_key text primary key,
  setting_value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.app_settings enable row level security;

drop policy if exists "settings readable by signed in users" on public.app_settings;
create policy "settings readable by signed in users"
on public.app_settings for select
to authenticated
using (true);

drop policy if exists "settings admin manage" on public.app_settings;
create policy "settings admin manage"
on public.app_settings for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.app_settings(setting_key, setting_value)
values (
  'subscription',
  '{"monthly_fee":30,"currency":"BDT","duration_days":30,"manual_verification":true}'::jsonb
)
on conflict (setting_key) do update
set setting_value = excluded.setting_value, updated_at = now();

insert into public.app_settings(setting_key, setting_value)
values (
  'payment_methods',
  '{"methods":["bkash","nagad","rocket","upay"],"receiver_number":"01934567019","receiver_number_confirmation_required":true}'::jsonb
)
on conflict (setting_key) do update
set setting_value = excluded.setting_value, updated_at = now();

drop policy if exists "subscription admin insert" on public.subscriptions;
create policy "subscription admin insert"
on public.subscriptions for insert
to authenticated
with check (public.is_admin());

drop policy if exists "subscription admin update" on public.subscriptions;
create policy "subscription admin update"
on public.subscriptions for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "payment admin update" on public.payment_requests;
create policy "payment admin update"
on public.payment_requests for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

-- NOTE: For production, enforce server-side checks for payment approvals and
-- subscription expiry/activation. Do not put a service-role key in either APK.
