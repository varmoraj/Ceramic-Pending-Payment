-- CTW LIVE PORTAL MIGRATION
-- Run in Supabase SQL Editor on the CTW project AFTER backing up.
-- Enables shared logged-in exporter view of buyer/payment reports.
-- Pending exporters may view shared directory/demo records; only approved exporters may submit.
-- Admin review remains required for exporter accounts, NOT for case visibility.
-- All submitted cases show as UNVERIFIED until Admin review; not fraud determinations.

alter table public.payment_cases
  add column if not exists terms_accepted boolean not null default false,
  add column if not exists terms_version text,
  add column if not exists terms_accepted_at timestamptz;

-- Server-side timestamp is authoritative and cannot be supplied by browser.
alter table public.payment_cases alter column created_at set default now();

alter table public.buyers enable row level security;
alter table public.payment_cases enable row level security;
alter table public.exporter_profiles enable row level security;

drop policy if exists ctw_auth_view_buyers on public.buyers;
create policy ctw_auth_view_buyers on public.buyers
  for select to authenticated using (true);

drop policy if exists ctw_approved_add_buyer on public.buyers;
create policy ctw_approved_add_buyer on public.buyers
  for insert to authenticated
  with check (created_by = auth.uid() and exists (
    select 1 from public.exporter_profiles p
    where p.id = auth.uid() and p.member_status = 'approved'
  ));

drop policy if exists ctw_auth_view_payment_cases on public.payment_cases;
create policy ctw_auth_view_payment_cases on public.payment_cases
  for select to authenticated using (true);

drop policy if exists ctw_approved_submit_payment_case on public.payment_cases;
create policy ctw_approved_submit_payment_case on public.payment_cases
  for insert to authenticated
  with check (
    exporter_id = auth.uid()
    and terms_accepted = true
    and terms_version = 'CTW-REPORT-TERMS-2026-12-20'
    and terms_accepted_at is not null
    and exists (select 1 from public.exporter_profiles p
      where p.id = auth.uid() and p.member_status = 'approved')
  );

drop policy if exists ctw_admin_update_payment_cases on public.payment_cases;
create policy ctw_admin_update_payment_cases on public.payment_cases
  for update to authenticated
  using (public.is_current_user_admin())
  with check (public.is_current_user_admin());

drop policy if exists ctw_member_view_own_profile on public.exporter_profiles;
create policy ctw_member_view_own_profile on public.exporter_profiles
  for select to authenticated using (id = auth.uid() or public.is_current_user_admin());

drop policy if exists ctw_member_insert_own_pending_profile on public.exporter_profiles;
create policy ctw_member_insert_own_pending_profile on public.exporter_profiles
  for insert to authenticated with check (id = auth.uid() and member_status = 'pending');

drop policy if exists ctw_member_update_own_profile on public.exporter_profiles;
create policy ctw_member_update_own_profile on public.exporter_profiles
  for update to authenticated using (id = auth.uid())
  with check (id = auth.uid() and member_status = 'pending');

-- NOTE: Admin role/status updates must be handled by the protected Admin workflow/RPC.
-- Test signup, approval, viewing, submission, and Admin review with two accounts before announcing publicly.
