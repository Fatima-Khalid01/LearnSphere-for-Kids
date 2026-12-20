-- Additive migration for durable school records in LearnSphere.
-- Adds an optional link from a student login profile to the canonical school roster.
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS student_record_id uuid
  REFERENCES public.students(id) ON DELETE SET NULL;

CREATE UNIQUE INDEX IF NOT EXISTS profiles_student_record_id_unique
  ON public.profiles(student_record_id)
  WHERE student_record_id IS NOT NULL;

-- Allow school admins/principals to manage the normalized attendance register.
DROP POLICY IF EXISTS "attendance_sessions: admin manages" ON public.attendance_sessions;
CREATE POLICY "attendance_sessions: admin manages"
  ON public.attendance_sessions
  FOR ALL TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "attendance_records: admin manages" ON public.attendance_records;
CREATE POLICY "attendance_records: admin manages"
  ON public.attendance_records
  FOR ALL TO authenticated
  USING (public.is_admin())
  WITH CHECK (public.is_admin());

GRANT SELECT, INSERT, UPDATE ON public.students TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.attendance_sessions TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.attendance_records TO authenticated;
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
