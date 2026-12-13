-- 02: Core tables. Intentionally NO wallet/balance tables.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('customer','admin')),
  created_at timestamptz not null default now(),
  unique(user_id, role)
);
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id),
  reference text not null unique,
  service_type text not null check (service_type in ('airtime','data','electricity','cable-tv','nin','bvn','airtime-swap','agent','vendor')),
  amount numeric(12,2) not null check (amount >= 0),
  currency text not null default 'NGN',
  status text not null default 'pending' check (status in ('pending','awaiting_payment','paid','processing','successful','failed','refunded','reversal_pending')),
  customer_input jsonb not null default '{}'::jsonb,
  provider_reference text,
  failure_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists transactions_user_created_idx on public.transactions(user_id, created_at desc);
create index if not exists transactions_status_created_idx on public.transactions(status, created_at desc);
create table if not exists public.payment_records (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id) on delete restrict,
  provider text not null check (provider in ('paystack','monnify')),
  provider_reference text not null unique,
  amount numeric(12,2) not null check (amount >= 0),
  currency text not null default 'NGN',
  status text not null default 'initiated' check (status in ('initiated','pending','verified','failed','refunded')),
  verified_at timestamptz,
  raw_response jsonb,
  created_at timestamptz not null default now()
);
create index if not exists payment_records_transaction_idx on public.payment_records(transaction_id);
create table if not exists public.airtime_transactions (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  network text not null,
  phone text not null
);
create table if not exists public.data_transactions (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  network text not null,
  phone text not null,
  plan_code text
);
create table if not exists public.electricity_transactions (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  disco text not null,
  meter_type text not null,
  meter_number text not null
);
create table if not exists public.cable_transactions (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  provider text not null,
  smartcard_number text not null,
  package_code text
);
create table if not exists public.nin_requests (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  provider_request_id text,
  fulfilment_status text not null default 'not_started'
);
create table if not exists public.bvn_requests (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  provider_request_id text,
  fulfilment_status text not null default 'not_started'
);
create table if not exists public.airtime_swap_requests (
  transaction_id uuid primary key references public.transactions(id) on delete cascade,
  network text not null,
  phone text not null,
  payout_details jsonb,
  review_status text not null default 'pending_review'
);
create table if not exists public.agent_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  application_data jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check(status in ('pending','approved','rejected','suspended')),
  created_at timestamptz not null default now()
);
create table if not exists public.vendor_accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  business_data jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check(status in ('pending','approved','rejected','suspended')),
  created_at timestamptz not null default now()
);
create table if not exists public.transaction_receipts (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null unique references public.transactions(id) on delete cascade,
  receipt_number text not null unique,
  issued_at timestamptz not null default now(),
  receipt_data jsonb not null default '{}'::jsonb
);
create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  message text not null,
  status text not null default 'open' check(status in ('open','in_progress','resolved','closed')),
  created_at timestamptz not null default now()
);
create table if not exists public.website_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);
