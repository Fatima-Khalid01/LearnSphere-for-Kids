-- LearnSphere frontend compatibility for the already-provisioned school database.
-- Additive only: does not drop existing tables or modify school records.

create table if not exists public.progress (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  subject text not null,
  subject_name text,
  chapter integer not null,
  score integer not null default 0 check (score >= 0),
  total integer not null default 0 check (total >= 0),
  updated_at timestamptz not null default now(),
  constraint progress_student_subject_chapter_key unique (student_id, subject, chapter)
);

create table if not exists public.attendance_log (
  id uuid primary key default gen_random_uuid(),
  class_no integer not null check (class_no between 1 and 5),
  student_name text not null,
  day date not null,
  status text not null check (status in ('present', 'absent')),
  marked_by uuid references public.profiles(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  constraint attendance_log_class_student_day_key unique (class_no, student_name, day)
);

alter table public.progress enable row level security;
alter table public.attendance_log enable row level security;

drop policy if exists "learnsphere_progress_read" on public.progress;
create policy "learnsphere_progress_read"
  on public.progress for select to authenticated
  using (student_id = auth.uid() or public.is_staff());

drop policy if exists "learnsphere_progress_insert" on public.progress;
create policy "learnsphere_progress_insert"
  on public.progress for insert to authenticated
  with check (student_id = auth.uid());

drop policy if exists "learnsphere_progress_update" on public.progress;
create policy "learnsphere_progress_update"
  on public.progress for update to authenticated
  using (student_id = auth.uid())
  with check (student_id = auth.uid());

drop policy if exists "learnsphere_attendance_staff" on public.attendance_log;
create policy "learnsphere_attendance_staff"
  on public.attendance_log for all to authenticated
  using (public.is_staff())
  with check (public.is_staff());

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
      and role in ('admin', 'principal')
      and (role <> 'principal' or active = true)
  );
$$;

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
      and (
        role = 'admin'
        or (role = 'principal' and active = true)
        or (role = 'teacher' and approved = true)
      )
  );
$$;

grant select, insert, update on public.progress to authenticated;
grant select, insert, update, delete on public.attendance_log to authenticated;
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.is_staff() to anon, authenticated;
