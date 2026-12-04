-- Amar Hisab initial database schema
-- Run in Supabase SQL Editor. Safe to run once on a new project.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ledgers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  opening_balance numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ledger_entries (
  id uuid primary key default gen_random_uuid(),
  ledger_id uuid not null references public.ledgers(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  entry_type text not null check (entry_type in ('income','expense')),
  amount numeric(14,2) not null check (amount > 0),
  category text not null default 'অন্যান্য',
  note text,
  entry_date date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists ledger_entries_user_date_idx on public.ledger_entries (user_id, entry_date desc);
create index if not exists ledger_entries_ledger_date_idx on public.ledger_entries (ledger_id, entry_date desc);

create table if not exists public.subscription_plans (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(10,2) not null default 30,
  duration_days integer not null default 30,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id uuid references public.subscription_plans(id),
  starts_at timestamptz not null default now(),
  ends_at timestamptz not null,
  status text not null default 'pending' check (status in ('pending','active','expired','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.payment_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  method text not null check (method in ('bkash','nagad','rocket','upay')),
  amount numeric(10,2) not null default 30 check (amount > 0),
  sender_number text not null,
  transaction_id text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique(method, transaction_id)
);

insert into public.subscription_plans (name, price, duration_days)
select 'Monthly', 30, 30
where not exists (select 1 from public.subscription_plans where name = 'Monthly');

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, phone)
  values (new.id, new.raw_user_meta_data ->> 'full_name', new.phone)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.ledgers enable row level security;
alter table public.ledger_entries enable row level security;
alter table public.subscription_plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.payment_requests enable row level security;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles for select
using (id = (select auth.uid()) or public.is_admin());
drop policy if exists "profile update own" on public.profiles;
create policy "profile update own" on public.profiles for update
using (id = (select auth.uid())) with check (id = (select auth.uid()) and role = 'customer');

drop policy if exists "ledger owner or admin read" on public.ledgers;
create policy "ledger owner or admin read" on public.ledgers for select
using (user_id = (select auth.uid()) or public.is_admin());
drop policy if exists "ledger owner insert" on public.ledgers;
create policy "ledger owner insert" on public.ledgers for insert
with check (user_id = (select auth.uid()));
drop policy if exists "ledger owner update" on public.ledgers;
create policy "ledger owner update" on public.ledgers for update
using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
drop policy if exists "ledger owner delete" on public.ledgers;
create policy "ledger owner delete" on public.ledgers for delete
using (user_id = (select auth.uid()));

drop policy if exists "entry owner or admin read" on public.ledger_entries;
create policy "entry owner or admin read" on public.ledger_entries for select
using (user_id = (select auth.uid()) or public.is_admin());
drop policy if exists "entry owner insert" on public.ledger_entries;
create policy "entry owner insert" on public.ledger_entries for insert
with check (user_id = (select auth.uid()) and exists (
  select 1 from public.ledgers l where l.id = ledger_id and l.user_id = (select auth.uid())
));
drop policy if exists "entry owner update" on public.ledger_entries;
create policy "entry owner update" on public.ledger_entries for update
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.ledgers l
    where l.id = ledger_id and l.user_id = (select auth.uid())
  )
);
drop policy if exists "entry owner delete" on public.ledger_entries;
create policy "entry owner delete" on public.ledger_entries for delete
using (user_id = (select auth.uid()));

drop policy if exists "plans visible to signed in" on public.subscription_plans;
create policy "plans visible to signed in" on public.subscription_plans for select
using (active = true or public.is_admin());

drop policy if exists "subscription owner or admin read" on public.subscriptions;
create policy "subscription owner or admin read" on public.subscriptions for select
using (user_id = (select auth.uid()) or public.is_admin());

drop policy if exists "payment owner read" on public.payment_requests;
create policy "payment owner read" on public.payment_requests for select
using (user_id = (select auth.uid()) or public.is_admin());
drop policy if exists "payment owner submit" on public.payment_requests;
create policy "payment owner submit" on public.payment_requests for insert
with check (user_id = (select auth.uid()) and status = 'pending' and reviewed_by is null);

-- Payment approvals and subscription activation must be performed by a trusted
-- server-side admin workflow; do not expose service-role credentials in either app.

-- Secure, atomic admin payment review. The client cannot directly update payment rows.
create or replace function public.admin_review_payment(p_request_id uuid, p_approve boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
  v_plan_id uuid;
  v_duration integer;
begin
  if not public.is_admin() then
    raise exception 'admin permission required';
  end if;

  select pr.user_id into v_user_id
  from public.payment_requests pr
  where pr.id = p_request_id and pr.status = 'pending'
  for update;

  if v_user_id is null then
    raise exception 'pending payment request not found';
  end if;

  update public.payment_requests
  set status = case when p_approve then 'approved' else 'rejected' end,
      reviewed_by = (select auth.uid()),
      reviewed_at = now()
  where id = p_request_id;

  if p_approve then
    select sp.id, sp.duration_days into v_plan_id, v_duration
    from public.subscription_plans sp
    where sp.active = true and sp.name = 'Monthly'
    order by sp.created_at asc
    limit 1;

    if v_plan_id is null then
      raise exception 'active Monthly plan not found';
    end if;

    insert into public.subscriptions (user_id, plan_id, starts_at, ends_at, status)
    values (v_user_id, v_plan_id, now(), now() + make_interval(days => v_duration), 'active');
  end if;
end;
$$;

revoke all on function public.admin_review_payment(uuid, boolean) from public;
grant execute on function public.admin_review_payment(uuid, boolean) to authenticated;
