-- Amar Hisab subscription enforcement and first-purchase bonus
-- Run once in Supabase SQL Editor after the initial schema.
-- First approved payment grants 60 days (paid month + following free month).
-- Later approved payments grant 30 days and extend from the current expiry.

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
  v_has_prior_subscription boolean;
  v_starts_at timestamptz;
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

    select exists (
      select 1 from public.subscriptions s where s.user_id = v_user_id
    ) into v_has_prior_subscription;

    select greatest(now(), coalesce(max(s.ends_at), now()))
      into v_starts_at
    from public.subscriptions s
    where s.user_id = v_user_id and s.status = 'active';

    insert into public.subscriptions (user_id, plan_id, starts_at, ends_at, status)
    values (
      v_user_id,
      v_plan_id,
      v_starts_at,
      v_starts_at + make_interval(days => case when v_has_prior_subscription then v_duration else v_duration * 2 end),
      'active'
    );
  end if;
end;
$$;

revoke all on function public.admin_review_payment(uuid, boolean) from public;
grant execute on function public.admin_review_payment(uuid, boolean) to authenticated;

-- Expired users retain read access to their records but cannot create, edit or delete.
drop policy if exists "ledger owner insert" on public.ledgers;
create policy "ledger owner insert" on public.ledgers for insert
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
);

drop policy if exists "ledger owner update" on public.ledgers;
create policy "ledger owner update" on public.ledgers for update
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
)
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
);

drop policy if exists "ledger owner delete" on public.ledgers;
create policy "ledger owner delete" on public.ledgers for delete
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
);

drop policy if exists "entry owner insert" on public.ledger_entries;
create policy "entry owner insert" on public.ledger_entries for insert
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
  and exists (
    select 1 from public.ledgers l
    where l.id = ledger_id and l.user_id = (select auth.uid())
  )
);

drop policy if exists "entry owner update" on public.ledger_entries;
create policy "entry owner update" on public.ledger_entries for update
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
)
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
  and exists (
    select 1 from public.ledgers l
    where l.id = ledger_id and l.user_id = (select auth.uid())
  )
);

drop policy if exists "entry owner delete" on public.ledger_entries;
create policy "entry owner delete" on public.ledger_entries for delete
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.subscriptions s
    where s.user_id = (select auth.uid())
      and s.status = 'active'
      and s.starts_at <= now()
      and s.ends_at > now()
  )
);
