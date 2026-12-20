-- LEARNING LAND SETUP. Run ONCE: Supabase > SQL Editor > New query > paste all > Run. Safe to run again.
create table if not exists public.profiles(id uuid primary key references auth.users(id) on delete cascade,full_name text,role text not null default 'teacher',approved boolean not null default false,created_at timestamptz default now());
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check check (role in ('admin','teacher','student'));
create table if not exists public.classes(id uuid primary key default gen_random_uuid(),name text not null,grade int,grade_level int not null default 1 check (grade_level between 1 and 5),created_by uuid default auth.uid(),created_at timestamptz default now());
create table if not exists public.subjects(id uuid primary key default gen_random_uuid(),class_id uuid references public.classes(id) on delete cascade,name text not null,slug text not null unique,teacher_id uuid references public.profiles(id) on delete set null,created_by uuid default auth.uid(),created_at timestamptz default now());
create table if not exists public.materials(id uuid primary key default gen_random_uuid(),subject_id uuid references public.subjects(id) on delete cascade,title text not null,kind text default 'note',body text,url text,created_by uuid default auth.uid(),created_at timestamptz default now());
create table if not exists public.progress(id uuid primary key default gen_random_uuid(),student_id uuid not null references public.profiles(id) on delete cascade,subject text not null,subject_name text,chapter int not null,score int not null default 0,total int not null default 0,updated_at timestamptz default now(),unique(student_id,subject,chapter));
create table if not exists public.attendance_log(id uuid primary key default gen_random_uuid(),class_no int not null,student_name text not null,day date not null,status text not null check (status in ('present','absent')),marked_by uuid default auth.uid(),created_at timestamptz default now(),unique(class_no,student_name,day));

create or replace function public.is_admin() returns boolean language sql security definer set search_path=public stable as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;
create or replace function public.is_staff() returns boolean language sql security definer set search_path=public stable as $$ select exists(select 1 from public.profiles where id=auth.uid() and (role='admin' or (role='teacher' and approved))) $$;
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,full_name,role) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',new.email),case when new.raw_user_meta_data->>'want'='student' then 'student' else 'teacher' end) on conflict do nothing; return new; end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.subjects enable row level security;
alter table public.materials enable row level security;
alter table public.progress enable row level security;
alter table public.attendance_log enable row level security;

drop policy if exists "profiles read" on public.profiles;
drop policy if exists "profiles admin update" on public.profiles;
drop policy if exists "profiles staff read students" on public.profiles;
create policy "profiles read" on public.profiles for select using (id=auth.uid() or public.is_admin());
create policy "profiles staff read students" on public.profiles for select using (public.is_staff() and role='student');
create policy "profiles admin update" on public.profiles for update using (public.is_admin()) with check (public.is_admin());

drop policy if exists "classes read" on public.classes;
drop policy if exists "classes admin write" on public.classes;
create policy "classes read" on public.classes for select using (true);
create policy "classes admin write" on public.classes for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists "subjects read" on public.subjects;
drop policy if exists "subjects add" on public.subjects;
drop policy if exists "subjects edit" on public.subjects;
drop policy if exists "subjects delete" on public.subjects;
create policy "subjects read" on public.subjects for select using (true);
create policy "subjects add" on public.subjects for insert with check (public.is_staff());
create policy "subjects edit" on public.subjects for update using (public.is_admin() or created_by=auth.uid());
create policy "subjects delete" on public.subjects for delete using (public.is_admin() or created_by=auth.uid());

drop policy if exists "materials read" on public.materials;
drop policy if exists "materials add" on public.materials;
drop policy if exists "materials edit" on public.materials;
drop policy if exists "materials delete" on public.materials;
create policy "materials read" on public.materials for select using (true);
create policy "materials add" on public.materials for insert with check (public.is_staff());
create policy "materials edit" on public.materials for update using (public.is_admin() or created_by=auth.uid());
create policy "materials delete" on public.materials for delete using (public.is_admin() or created_by=auth.uid());

drop policy if exists "progress read" on public.progress;
drop policy if exists "progress insert" on public.progress;
drop policy if exists "progress update" on public.progress;
create policy "progress read" on public.progress for select using (student_id=(select auth.uid()) or (select public.is_staff()));
create policy "progress insert" on public.progress for insert with check (student_id=(select auth.uid()));
create policy "progress update" on public.progress for update using (student_id=(select auth.uid())) with check (student_id=(select auth.uid()));

drop policy if exists "attendance staff" on public.attendance_log;
create policy "attendance staff" on public.attendance_log for all using ((select public.is_staff())) with check ((select public.is_staff()));

insert into storage.buckets(id,name,public) values('materials','materials',true) on conflict do nothing;
drop policy if exists "materials files read" on storage.objects;
drop policy if exists "materials files upload" on storage.objects;
create policy "materials files read" on storage.objects for select using (bucket_id='materials');
create policy "materials files upload" on storage.objects for insert to authenticated with check (bucket_id='materials' and public.is_staff());

-- Grant API roles the table privileges required by the client; RLS policies above still restrict rows/actions.
grant usage on schema public to anon, authenticated;
grant select on public.classes, public.subjects, public.materials to anon, authenticated;
grant insert, update, delete on public.classes, public.subjects, public.materials to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update on public.progress to authenticated;
grant select, insert, update, delete on public.attendance_log to authenticated;
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.is_staff() to anon, authenticated;

-- FIRST ADMIN: create the user in Authentication > Users > Add user (tick Auto Confirm), then run this with YOUR email:
-- insert into public.profiles(id,full_name,role,approved) select id,'Admin','admin',true from auth.users where email='YOUR_EMAIL_HERE' on conflict (id) do update set role='admin',approved=true;
