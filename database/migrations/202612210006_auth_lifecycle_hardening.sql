-- LearnSphere auth lifecycle hardening.
-- Preserve all existing school rows and roles.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_role text;
BEGIN
  v_role := CASE
    WHEN NEW.raw_user_meta_data->>'want' = 'student' THEN 'student'
    ELSE 'teacher'
  END;

  INSERT INTO public.profiles
    (id, full_name, role, approved, active, email)
  VALUES
    (
      NEW.id,
      COALESCE(NULLIF(NEW.raw_user_meta_data->>'full_name', ''), NEW.email),
      v_role,
      false,
      (v_role = 'student'),
      NEW.email
    )
  ON CONFLICT (id) DO UPDATE
    SET email = EXCLUDED.email;

  RETURN NEW;
END;
$$;

-- Trigger-only functions do not need to be callable through the public Data API.
REVOKE EXECUTE ON FUNCTION public.guard_profile_update() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.guard_student_move() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.sync_auth_email_to_profile() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION public.validate_attendance_record() FROM PUBLIC, anon, authenticated;

-- Pin the helper trigger function's search_path.
ALTER FUNCTION public.touch_updated_at() SET search_path = pg_catalog, public;
