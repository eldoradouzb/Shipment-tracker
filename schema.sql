-- =============================================
-- UzAuto Shipment Tracker — Supabase Schema
-- Run this entire file in Supabase SQL Editor
-- =============================================

-- 1. USERS TABLE (managed by admin, not Supabase Auth)
create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  username text unique not null,
  password_hash text not null,
  role text not null default 'user' check (role in ('admin', 'manager', 'user')),
  created_at timestamptz default now()
);

-- 2. PARTS TABLE (BOM dataset, editable by admin)
create table if not exists parts (
  part_no text primary key,
  name text not null,
  sqe text,
  supplier text,
  updated_at timestamptz default now()
);

-- 3. SHIPMENT RECORDS TABLE
create table if not exists shipment_records (
  id uuid primary key default gen_random_uuid(),
  part_name text,
  part_no text,
  supplier text,
  qty integer,
  priority text,
  issue text,
  package_status text default 'Not started',
  request_status text default 'Not started',
  invoice_status text default 'Not started',
  start_date date,
  shipped_date date,
  track_no text,
  result text,
  owner_id uuid references users(id),
  owner_username text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- 4. AUDIT LOG TABLE
create table if not exists audit_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id),
  username text,
  action text,
  table_name text,
  record_id text,
  details text,
  created_at timestamptz default now()
);

-- 5. Disable RLS (we handle auth ourselves in the app)
alter table users disable row level security;
alter table parts disable row level security;
alter table shipment_records disable row level security;
alter table audit_log disable row level security;

-- 6. Insert admin user (password: elDor123!)
-- Password is hashed as SHA-256 in the app, stored here as plain for initial setup
-- The app will handle hashing — insert with placeholder, app will update on first login
insert into users (username, password_hash, role)
values ('eldorjon', 'elDor123!', 'admin')
on conflict (username) do nothing;
