-- Tepe Muhasebe — Supabase PostgreSQL Schema
-- Run this script inside the Supabase SQL Editor to enable cloud sync.

create table if not exists public.accounts (
  id text primary key,
  name text not null,
  account_type text not null check (account_type in ('Customer', 'Supplier', 'Bank', 'CreditCard')),
  balance double precision not null default 0,
  phone text default '',
  tax_no text default '',
  notes text default '',
  updated_at timestamptz not null default now()
);

create table if not exists public.projects (
  id text primary key,
  title text not null,
  client_name text not null,
  category text not null default 'Shutter',
  width_cm double precision not null default 0,
  height_cm double precision not null default 0,
  area_sqm double precision not null default 0,
  budget double precision not null default 0,
  paid_amount double precision not null default 0,
  status text not null check (status in ('Planned', 'InProgress', 'Completed')),
  updated_at timestamptz not null default now()
);

create table if not exists public.expenses (
  id text primary key,
  title text not null,
  category text not null,
  amount double precision not null default 0,
  due_date timestamptz not null,
  is_paid boolean not null default false,
  payment_method text not null default 'Bank Transfer',
  updated_at timestamptz not null default now()
);

create table if not exists public.quotes (
  id text primary key,
  quote_number text not null,
  client_name text not null,
  item_summary text not null,
  total_area_sqm double precision not null default 0,
  unit_price_per_sqm double precision not null default 0,
  vat_rate double precision not null default 0.20,
  grand_total double precision not null default 0,
  status text not null check (status in ('Draft', 'Sent', 'Approved', 'Rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Enable Row Level Security (configure policies for production auth)
alter table public.accounts enable row level security;
alter table public.projects enable row level security;
alter table public.expenses enable row level security;
alter table public.quotes enable row level security;

-- Development policy for MTM4681 academic demo
create policy "Allow anon full access accounts" on public.accounts for all using (true) with check (true);
create policy "Allow anon full access projects" on public.projects for all using (true) with check (true);
create policy "Allow anon full access expenses" on public.expenses for all using (true) with check (true);
create policy "Allow anon full access quotes" on public.quotes for all using (true) with check (true);
