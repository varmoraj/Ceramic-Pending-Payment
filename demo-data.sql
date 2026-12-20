-- CTW DEMO SEED DATA — fictional examples only
-- SAFETY: Run ONLY in a separate/private TEST Supabase project, never production.
-- Requires one approved test exporter profile already present in exporter_profiles.
-- This creates 10 fictional buyer directory entries and 5 sample payment cases.
-- These are training/demo records, not allegations about real companies.

do $$
declare
  test_exporter uuid;
  buyer_ids uuid[];
begin
  select id into test_exporter
  from public.exporter_profiles
  where member_status = 'approved'
  order by created_at
  limit 1;

  if test_exporter is null then
    raise exception 'No approved test exporter profile found. Create and approve a test account first.';
  end if;

  insert into public.buyers
    (legal_name, trading_name, country, company_registration_number, business_type,
     business_status, year_established, business_profile, created_by)
  values
    ('DEMO Northstar Imports Ltd', 'Northstar Demo', 'United Kingdom', 'DEMO-UK-001', 'Tile importer', 'active', 2012, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Alpine Build GmbH', 'Alpine Demo', 'Germany', 'DEMO-DE-002', 'Building materials distributor', 'active', 2008, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Casa Meridian SL', 'Meridian Demo', 'Spain', 'DEMO-ES-003', 'Ceramic wholesaler', 'active', 2015, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Blue Harbor Trading FZE', 'Blue Harbor Demo', 'United Arab Emirates', 'DEMO-AE-004', 'Import and distribution', 'active', 2018, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Pacific Stone Co', 'Pacific Demo', 'Australia', 'DEMO-AU-005', 'Tile retailer', 'active', 2006, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Sakura Materials KK', 'Sakura Demo', 'Japan', 'DEMO-JP-006', 'Construction materials', 'active', 2011, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Maple Ridge Supply Inc', 'Maple Demo', 'Canada', 'DEMO-CA-007', 'Building products importer', 'active', 2014, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Nile Crescent Trading', 'Nile Crescent Demo', 'Egypt', 'DEMO-EG-008', 'Ceramic distributor', 'unknown', 2020, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Baltic Home OÜ', 'Baltic Demo', 'Estonia', 'DEMO-EE-009', 'Interior products importer', 'active', 2017, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter),
    ('DEMO Andean Ceramica SAS', 'Andean Demo', 'Colombia', 'DEMO-CO-010', 'Tile importer', 'closed', 2009, 'FICTIONAL DEMO RECORD — sample buyer profile for testing only.', test_exporter)
  returning id into buyer_ids;

  -- Cases are attached to the approved test exporter; all details are fictional.
  insert into public.payment_cases
    (buyer_id, exporter_id, shipment_value, currency, paid_amount, outstanding_amount,
     payment_terms, shipment_date, payment_due_date, case_description, status, risk_level, buyer_response)
  select b.id, test_exporter, v.shipment, v.currency, v.paid, v.balance,
         v.terms, v.shipped, v.due, v.description, v.status::public.case_status, v.risk::public.risk_level, v.response
  from (values
    ('DEMO Northstar Imports Ltd', 48000::numeric, 'USD', 36000::numeric, 12000::numeric, '60 days from BL', date '2026-09-15', date '2026-11-14', 'FICTIONAL DEMO: sample partial payment and balance follow-up.', 'pending_review', 'pending_review', 'Demo buyer response: payment reconciliation in progress.'),
    ('DEMO Alpine Build GmbH', 62500::numeric, 'EUR', 62500::numeric, 0::numeric, '30 days', date '2026-08-20', date '2026-09-19', 'FICTIONAL DEMO: sample fully paid case for resolved workflow testing.', 'resolved', 'low', 'Demo buyer response: balance paid; sample record only.'),
    ('DEMO Casa Meridian SL', 35000::numeric, 'EUR', 10000::numeric, 25000::numeric, '45 days', date '2026-10-01', date '2026-11-15', 'FICTIONAL DEMO: sample disputed balance and buyer response workflow.', 'disputed', 'medium', 'Demo buyer response: quality claim under review; fictional example.'),
    ('DEMO Blue Harbor Trading FZE', 72000::numeric, 'USD', 20000::numeric, 52000::numeric, 'Advance plus 30 days', date '2026-09-05', date '2026-10-05', 'FICTIONAL DEMO: sample overdue balance record for review queue.', 'pending_review', 'pending_review', 'Demo buyer response: requests revised payment schedule; fictional example.'),
    ('DEMO Pacific Stone Co', 28500::numeric, 'AUD', 15000::numeric, 13500::numeric, '30 days from delivery', date '2026-10-12', date '2026-11-11', 'FICTIONAL DEMO: sample case to test verification and status tracking.', 'verified', 'low', 'Demo buyer response: confirms remaining balance; fictional example.')
  ) as v(name, shipment, currency, paid, balance, terms, shipped, due, description, status, risk, response)
  join public.buyers b on b.legal_name = v.name;
end $$;

-- Cleanup in the test project only:
-- delete from public.payment_cases where case_description like 'FICTIONAL DEMO:%';
-- delete from public.buyers where legal_name like 'DEMO %';
