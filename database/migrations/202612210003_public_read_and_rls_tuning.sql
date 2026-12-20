-- Public classroom content is intentionally visible before login.
-- Private profiles, progress and attendance data remain authenticated-only.

grant select on public.classes, public.subjects, public.materials to anon, authenticated;
revoke insert, update, delete on public.materials from anon;

drop policy if exists "learnsphere_progress_read" on public.progress;
create policy "learnsphere_progress_read"
  on public.progress for select to authenticated
  using (student_id = (select auth.uid()) or (select public.is_staff()));

drop policy if exists "learnsphere_progress_insert" on public.progress;
create policy "learnsphere_progress_insert"
  on public.progress for insert to authenticated
  with check (student_id = (select auth.uid()));

drop policy if exists "learnsphere_progress_update" on public.progress;
create policy "learnsphere_progress_update"
  on public.progress for update to authenticated
  using (student_id = (select auth.uid()))
  with check (student_id = (select auth.uid()));

drop policy if exists "learnsphere_attendance_staff" on public.attendance_log;
create policy "learnsphere_attendance_staff"
  on public.attendance_log for all to authenticated
  using ((select public.is_staff()))
  with check ((select public.is_staff()));
