
-- KRISHNA RAM TRUST — Supabase schema and Row Level Security
-- Run in Supabase SQL Editor only after creating a new Supabase project.
-- Bootstrap: create the first Auth user in Supabase Dashboard, then replace
-- OWNER_AUTH_USER_UUID below with that user's auth.users UUID and run the
-- final INSERT statement separately.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role text not null check (role in ('owner','admin')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.volunteer_applications (
  id uuid primary key default gen_random_uuid(),
  application_no text not null unique default ('KRT-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,10))),
  full_name text not null check (char_length(full_name) between 2 and 100),
  email text,
  phone text,
  city text,
  state text,
  interest text,
  message text,
  status text not null default 'New' check (status in ('New','Contacted','Approved','On hold','Declined')),
  submitted_at timestamptz not null default now(),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz
);

create table if not exists public.working_areas (
  id uuid primary key default gen_random_uuid(),
  state_name text not null,
  city_name text not null,
  is_active boolean not null default true,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique (state_name, city_name)
);

create table if not exists public.gallery_reviews (
  id uuid primary key default gen_random_uuid(),
  asset_path text not null unique,
  event_verified boolean not null default false,
  adult_consent boolean not null default false,
  guardian_consent boolean not null default false,
  publish_status text not null default 'Pending' check (publish_status in ('Pending','Approved','Do not publish')),
  notes text,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.team_members (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  role_title text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.assigned_tasks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  details text,
  assigned_to uuid references public.profiles(id),
  status text not null default 'Open' check (status in ('Open','In progress','Done','Cancelled')),
  due_date date,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.activity_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id),
  action text not null,
  entity_type text,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.current_trust_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles
  where id = auth.uid() and is_active = true
  limit 1;
$$;

create or replace function public.is_trust_staff()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and is_active = true and role in ('owner','admin')
  );
$$;

alter table public.profiles enable row level security;
alter table public.volunteer_applications enable row level security;
alter table public.working_areas enable row level security;
alter table public.gallery_reviews enable row level security;
alter table public.team_members enable row level security;
alter table public.assigned_tasks enable row level security;
alter table public.activity_logs enable row level security;

-- Profiles: staff may view profiles; only Owner may create/change/deactivate staff.
create policy "staff read profiles" on public.profiles
for select to authenticated using (public.is_trust_staff());

create policy "owner insert profiles" on public.profiles
for insert to authenticated with check (public.current_trust_role() = 'owner');

create policy "owner update profiles" on public.profiles
for update to authenticated using (public.current_trust_role() = 'owner')
with check (public.current_trust_role() = 'owner');

-- Public visitors may submit an application, but cannot read applications.
create policy "public submit volunteer application" on public.volunteer_applications
for insert to anon, authenticated
with check (
  char_length(full_name) between 2 and 100
  and status = 'New'
  and reviewed_by is null
  and reviewed_at is null
);

create policy "staff read volunteer applications" on public.volunteer_applications
for select to authenticated using (public.is_trust_staff());

create policy "staff update volunteer applications" on public.volunteer_applications
for update to authenticated using (public.is_trust_staff())
with check (public.is_trust_staff());

create policy "owner delete volunteer applications" on public.volunteer_applications
for delete to authenticated using (public.current_trust_role() = 'owner');

-- Working area list is public-readable; staff manage; Owner deletes.
create policy "public read active working areas" on public.working_areas
for select to anon, authenticated using (is_active = true or public.is_trust_staff());

create policy "staff add working areas" on public.working_areas
for insert to authenticated with check (public.is_trust_staff());

create policy "staff update working areas" on public.working_areas
for update to authenticated using (public.is_trust_staff())
with check (public.is_trust_staff());

create policy "owner delete working areas" on public.working_areas
for delete to authenticated using (public.current_trust_role() = 'owner');

-- Public website may display approved gallery metadata only; staff review.
create policy "public read approved gallery" on public.gallery_reviews
for select to anon, authenticated
using (publish_status = 'Approved' or public.is_trust_staff());

create policy "staff manage gallery reviews" on public.gallery_reviews
for all to authenticated
using (public.is_trust_staff())
with check (public.is_trust_staff());

create policy "public read active team" on public.team_members
for select to anon, authenticated
using (is_active = true or public.is_trust_staff());

create policy "staff manage team" on public.team_members
for all to authenticated
using (public.is_trust_staff())
with check (public.is_trust_staff());

create policy "staff read assigned tasks" on public.assigned_tasks
for select to authenticated
using (public.current_trust_role() = 'owner' or assigned_to = auth.uid());

create policy "owner manage tasks" on public.assigned_tasks
for all to authenticated
using (public.current_trust_role() = 'owner')
with check (public.current_trust_role() = 'owner');

create policy "staff create activity logs" on public.activity_logs
for insert to authenticated
with check (actor_id = auth.uid() and public.is_trust_staff());

create policy "owner read activity logs" on public.activity_logs
for select to authenticated
using (public.current_trust_role() = 'owner');

-- Do not add public SELECT/UPDATE/DELETE policies to volunteer_applications.
-- Never place the Supabase service_role key in browser files.

-- Tighten team directory writes to Owner only (Admins cannot alter staff listings).
drop policy if exists "staff manage team" on public.team_members;
create policy "owner manage team" on public.team_members
for all to authenticated
using (public.current_trust_role() = 'owner')
with check (public.current_trust_role() = 'owner');
