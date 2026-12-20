-- CTW LIVE DEMO SEED — 15 fictional buyer records ending in "Test"
-- Run ONLY after live-portal-migration.sql, in the CTW database.
-- All names, transaction values and scenarios are invented training/demo content.
-- Demo rows are tagged TEST in legal names and business_profile; remove using cleanup below.
-- Requires at least one Admin-approved exporter profile to attribute the sample cases.

do $$
declare demo_owner uuid;
begin
  select id into demo_owner from public.exporter_profiles
  where member_status='approved' order by created_at limit 1;
  if demo_owner is null then
    raise exception 'Approve your own exporter account first, then run this seed script.';
  end if;

  insert into public.buyers
    (legal_name,trading_name,country,company_registration_number,business_type,business_status,year_established,business_profile,created_by)
  values
    ('Northstar Importers Test','Northstar Demo','United Kingdom','CTW-TEST-UK-001','Tile Importer','active',2012,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Alpine Building GmbH Test','Alpine Demo','Germany','CTW-TEST-DE-002','Building Materials Distributor','active',2008,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Casa Meridian SL Test','Meridian Demo','Spain','CTW-TEST-ES-003','Ceramic Wholesaler','active',2015,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Blue Harbor Trading FZE Test','Blue Harbor Demo','United Arab Emirates','CTW-TEST-AE-004','Import and Distribution','active',2018,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Pacific Stone Co Test','Pacific Demo','Australia','CTW-TEST-AU-005','Tile Retailer','active',2006,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Sakura Materials KK Test','Sakura Demo','Japan','CTW-TEST-JP-006','Construction Materials','active',2011,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Maple Ridge Supply Inc Test','Maple Demo','Canada','CTW-TEST-CA-007','Building Products Importer','active',2014,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Nile Crescent Trading Test','Nile Crescent Demo','Egypt','CTW-TEST-EG-008','Ceramic Distributor','unknown',2020,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Baltic Home OÜ Test','Baltic Demo','Estonia','CTW-TEST-EE-009','Interior Products Importer','active',2017,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Andean Ceramica SAS Test','Andean Demo','Colombia','CTW-TEST-CO-010','Tile Importer','closed',2009,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Caspian Design Trading Test','Caspian Demo','Azerbaijan','CTW-TEST-AZ-011','Tile Distributor','active',2016,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Green Dune Building Supply Test','Green Dune Demo','Saudi Arabia','CTW-TEST-SA-012','Construction Materials','active',2010,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Orchid Ceramics Pte Ltd Test','Orchid Demo','Singapore','CTW-TEST-SG-013','Ceramic Importer','active',2019,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Danube Home Projects Test','Danube Demo','Romania','CTW-TEST-RO-014','Project Contractor','unknown',2013,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner),
    ('Sunset Tile Market Test','Sunset Demo','United States','CTW-TEST-US-015','Tile Wholesaler','active',2007,'FICTIONAL TEST DATA — not a real company or allegation.',demo_owner)
  on conflict do nothing;

  insert into public.payment_cases
    (buyer_id,exporter_id,shipment_value,currency,paid_amount,outstanding_amount,payment_terms,shipment_date,payment_due_date,case_description,status,risk_level,buyer_response,terms_accepted,terms_version,terms_accepted_at)
  select b.id,demo_owner,v.shipment,v.currency,v.paid,v.balance,v.terms,v.shipped,v.due,
    'FICTIONAL TEST CASE — sample portal workflow data only. Not a real debt, default or fraud claim.',
    'pending_review','pending_review','TEST DATA: sample buyer response placeholder; no real company involved.',
    true,'CTW-DEMO-SEED',now()
  from (values
    ('Northstar Importers Test',42000::numeric,'USD',30000::numeric,12000::numeric,'60 days',date '2026-08-01',date '2026-09-30'),
    ('Alpine Building GmbH Test',56000::numeric,'EUR',56000::numeric,0::numeric,'30 days',date '2026-08-10',date '2026-09-09'),
    ('Casa Meridian SL Test',28000::numeric,'EUR',8000::numeric,20000::numeric,'45 days',date '2026-09-01',date '2026-10-16'),
    ('Blue Harbor Trading FZE Test',69000::numeric,'USD',25000::numeric,44000::numeric,'Advance + 30 days',date '2026-09-05',date '2026-10-05'),
    ('Pacific Stone Co Test',31000::numeric,'AUD',18000::numeric,13000::numeric,'30 days',date '2026-09-12',date '2026-10-12'),
    ('Sakura Materials KK Test',37000::numeric,'USD',37000::numeric,0::numeric,'60 days',date '2026-09-20',date '2026-11-19'),
    ('Maple Ridge Supply Inc Test',51000::numeric,'CAD',15000::numeric,36000::numeric,'45 days',date '2026-10-01',date '2026-11-15'),
    ('Nile Crescent Trading Test',24000::numeric,'USD',10000::numeric,14000::numeric,'30 days',date '2026-10-10',date '2026-11-09')
  ) v(name,shipment,currency,paid,balance,terms,shipped,due)
  join public.buyers b on b.legal_name=v.name
  where not exists (select 1 from public.payment_cases c where c.buyer_id=b.id and c.case_description like 'FICTIONAL TEST CASE%');
end $$;

-- Remove demo cases first, then demo buyers (TEST only):
-- delete from public.payment_cases where case_description like 'FICTIONAL TEST CASE%';
-- delete from public.buyers where legal_name like '% Test' and company_registration_number like 'CTW-TEST-%';
