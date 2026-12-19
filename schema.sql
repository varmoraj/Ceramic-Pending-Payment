-- Morbi Ceramic Trade Watch: starting Supabase/Postgres schema
-- Run only in a private test Supabase project after reviewing it.
-- Authentication passwords belong to Supabase Auth, never in these tables.

create extension if not exists pgcrypto;

create type public.member_status as enum ('pending','approved','rejected','suspended');
create type public.case_status as enum ('pending_review','verified','disputed','resolved','rejected');
create type public.business_status as enum ('unknown','active','closed','liquidation');
create type public.risk_level as enum ('pending_review','low','medium','high');

create table public.exporter_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  legal_company_name text not null,
  gst_number text,
  iec_number text,
  contact_person text,
  business_email text,
  phone text,
  username text unique,
  member_status public.member_status not null default 'pending',
  admin_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.buyers (
  id uuid primary key default gen_random_uuid(),
  legal_name text not null,
  trading_name text,
  country text not null,
  company_registration_number text,
  foreign_tax_id text,
  importer_code text,
  website text,
  business_email text,
  business_phone text,
  business_type text,
  registered_address text,
  warehouse_address text,
  year_established integer,
  business_status public.business_status not null default 'unknown',
  parent_company text,
  business_profile text,
  created_by uuid references public.exporter_profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index buyers_name_search on public.buyers using gin (to_tsvector('simple', legal_name || ' ' || coalesce(trading_name,'')));
create index buyers_country on public.buyers(country);
create index buyers_registration on public.buyers(company_registration_number);
create index buyers_tax_id on public.buyers(foreign_tax_id);

create table public.buyer_contacts (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.buyers(id) on delete cascade,
  contact_name text,
  designation text,
  department text,
  business_email text,
  business_phone text,
  linkedin_url text,
  contact_source text,
  is_verified boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.payment_cases (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.buyers(id),
  exporter_id uuid not null references public.exporter_profiles(id),
  shipment_value numeric(18,2) not null check (shipment_value >= 0),
  currency char(3) not null,
  paid_amount numeric(18,2) not null default 0 check (paid_amount >= 0),
  outstanding_amount numeric(18,2) not null check (outstanding_amount >= 0),
  payment_terms text,
  payment_method text,
  shipment_date date,
  payment_due_date date,
  last_payment_date date,
  last_payment_amount numeric(18,2),
  promised_payment_date date,
  payment_promise_broken boolean,
  buyer_stated_reason text,
  case_description text not null,
  evidence_summary text,
  status public.case_status not null default 'pending_review',
  risk_level public.risk_level not null default 'pending_review',
  buyer_response text,
  admin_review_notes text,
  verified_by uuid references public.admin_users(user_id),
  verified_at timestamptz,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index payment_cases_buyer on public.payment_cases(buyer_id);
create index payment_cases_exporter on public.payment_cases(exporter_id);
create index payment_cases_status on public.payment_cases(status);

create table public.case_documents (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.payment_cases(id) on delete cascade,
  uploaded_by uuid not null references public.exporter_profiles(id),
  storage_path text not null,
  document_type text,
  description text,
  admin_visible boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.case_status_history (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.payment_cases(id) on delete cascade,
  changed_by uuid references auth.users(id),
  old_status public.case_status,
  new_status public.case_status not null,
  reason text,
  created_at timestamptz not null default now()
);

create table public.buyer_disputes (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.buyers(id),
  payment_case_id uuid references public.payment_cases(id),
  submitted_by uuid references auth.users(id),
  response_text text not null,
  supporting_document_path text,
  status text not null default 'pending_review',
  created_at timestamptz not null default now()
);

-- IMPORTANT: RLS policies are intentionally not added yet.
-- Do not expose these tables to client access until carefully designed and tested.
-- Recommended policy goals:
-- * approved exporters can read appropriately reviewed buyer/case summaries
-- * exporters can insert and view their own cases only
-- * exporters cannot change verification/risk/admin fields
-- * only admin_users can verify, reject, resolve, or change risk status
-- * private case documents are available only to uploader and authorized admins
-- * buyer response/dispute and correction workflows are auditable
