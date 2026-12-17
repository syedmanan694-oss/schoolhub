-- SchoolHub database schema. Run this entire file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  role text not null check (role in ('admin','teacher','student')),
  student_code text unique,
  phone text,
  class_id uuid,
  created_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  section text,
  room text,
  created_at timestamptz not null default now()
);

alter table public.profiles drop constraint if exists profiles_class_id_fkey;
alter table public.profiles add constraint profiles_class_id_fkey
  foreign key (class_id) references public.classes(id) on delete set null;

create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  attendance_date date not null,
  status text not null check (status in ('present','absent','late','excused')),
  marked_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  unique(student_id, attendance_date)
);

create table if not exists public.results (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  exam_name text not null,
  subject text not null,
  score numeric(7,2) not null check (score >= 0),
  max_score numeric(7,2) not null check (max_score > 0 and score <= max_score),
  entered_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now()
);

create index if not exists attendance_date_idx on public.attendance(attendance_date);
create index if not exists attendance_student_idx on public.attendance(student_id);
create index if not exists results_student_idx on public.results(student_id);

-- Security helper functions. SECURITY DEFINER avoids recursive profile RLS checks.
create or replace function public.current_user_role()
returns text language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() $$;

create or replace function public.is_school_staff()
returns boolean language sql stable security definer set search_path = public
as $$ select coalesce(public.current_user_role() in ('admin','teacher'), false) $$;

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.attendance enable row level security;
alter table public.results enable row level security;

drop policy if exists "profiles read own or staff" on public.profiles;
create policy "profiles read own or staff" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_school_staff());

drop policy if exists "admin insert profiles" on public.profiles;
create policy "admin insert profiles" on public.profiles for insert to authenticated
with check (public.current_user_role() = 'admin');

drop policy if exists "admin update profiles" on public.profiles;
create policy "admin update profiles" on public.profiles for update to authenticated
using (public.current_user_role() = 'admin') with check (public.current_user_role() = 'admin');

drop policy if exists "admin delete profiles" on public.profiles;
create policy "admin delete profiles" on public.profiles for delete to authenticated
using (public.current_user_role() = 'admin');

drop policy if exists "authenticated read classes" on public.classes;
create policy "authenticated read classes" on public.classes for select to authenticated using (true);
drop policy if exists "admin manage classes" on public.classes;
create policy "admin manage classes" on public.classes for all to authenticated
using (public.current_user_role() = 'admin') with check (public.current_user_role() = 'admin');

drop policy if exists "attendance read own or staff" on public.attendance;
create policy "attendance read own or staff" on public.attendance for select to authenticated
using (student_id = auth.uid() or public.is_school_staff());
drop policy if exists "staff insert attendance" on public.attendance;
create policy "staff insert attendance" on public.attendance for insert to authenticated
with check (public.is_school_staff() and marked_by = auth.uid());
drop policy if exists "staff update attendance" on public.attendance;
create policy "staff update attendance" on public.attendance for update to authenticated
using (public.is_school_staff()) with check (public.is_school_staff() and marked_by = auth.uid());
drop policy if exists "admin delete attendance" on public.attendance;
create policy "admin delete attendance" on public.attendance for delete to authenticated
using (public.current_user_role() = 'admin');

drop policy if exists "results read own or staff" on public.results;
create policy "results read own or staff" on public.results for select to authenticated
using (student_id = auth.uid() or public.is_school_staff());
drop policy if exists "staff insert results" on public.results;
create policy "staff insert results" on public.results for insert to authenticated
with check (public.is_school_staff() and entered_by = auth.uid());
drop policy if exists "staff update results" on public.results;
create policy "staff update results" on public.results for update to authenticated
using (public.is_school_staff()) with check (public.is_school_staff() and entered_by = auth.uid());
drop policy if exists "admin delete results" on public.results;
create policy "admin delete results" on public.results for delete to authenticated
using (public.current_user_role() = 'admin');

-- IMPORTANT: create the first admin profile manually after creating its Auth user.
-- Never put the Supabase service_role key in frontend code.
