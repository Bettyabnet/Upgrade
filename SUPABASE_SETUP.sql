-- Boss Management: secure cross-device employee report sync
-- Run this in the Supabase SQL Editor AFTER creating the project.
-- Replace AUTH_USER_UUID with the owner's auth.users id after the owner signs up.

create table if not exists public.boss_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','employee')),
  display_name text,
  created_at timestamptz not null default now()
);

create table if not exists public.boss_employee_reports (
  id uuid primary key default gen_random_uuid(),
  employee_id uuid not null references auth.users(id) on delete restrict,
  report_date date not null,
  report_type text not null check (report_type in ('daily','weekly')),
  report_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (employee_id, report_date, report_type)
);

create or replace function public.boss_current_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.boss_profiles where user_id = auth.uid() limit 1;
$$;

alter table public.boss_profiles enable row level security;
alter table public.boss_employee_reports enable row level security;

drop policy if exists "Read own profile or owner profiles" on public.boss_profiles;
create policy "Read own profile or owner profiles"
on public.boss_profiles for select to authenticated
using (user_id = auth.uid() or public.boss_current_role() = 'owner');

drop policy if exists "Owner can create profiles" on public.boss_profiles;
create policy "Owner can create profiles"
on public.boss_profiles for insert to authenticated
with check (public.boss_current_role() = 'owner' or (user_id = auth.uid() and role = 'owner'));

drop policy if exists "Owner can update profiles" on public.boss_profiles;
create policy "Owner can update profiles"
on public.boss_profiles for update to authenticated
using (public.boss_current_role() = 'owner')
with check (public.boss_current_role() = 'owner');

drop policy if exists "Owner and report owner can read reports" on public.boss_employee_reports;
create policy "Owner and report owner can read reports"
on public.boss_employee_reports for select to authenticated
using (employee_id = auth.uid() or public.boss_current_role() = 'owner');

drop policy if exists "Employee submits own reports" on public.boss_employee_reports;
create policy "Employee submits own reports"
on public.boss_employee_reports for insert to authenticated
with check (employee_id = auth.uid() and public.boss_current_role() in ('employee','owner'));

drop policy if exists "Employee updates own reports or owner updates any" on public.boss_employee_reports;
create policy "Employee updates own reports or owner updates any"
on public.boss_employee_reports for update to authenticated
using (employee_id = auth.uid() or public.boss_current_role() = 'owner')
with check (employee_id = auth.uid() or public.boss_current_role() = 'owner');

drop policy if exists "Only owner deletes reports" on public.boss_employee_reports;
create policy "Only owner deletes reports"
on public.boss_employee_reports for delete to authenticated
using (public.boss_current_role() = 'owner');

create index if not exists boss_employee_reports_date_idx
on public.boss_employee_reports (report_date desc);
