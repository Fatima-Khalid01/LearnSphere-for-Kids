-- Student registrations use user_metadata.want = 'student'.
-- Teacher registrations omit that field and retain the default teacher role.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.email),
    case
      when new.raw_user_meta_data->>'want' = 'student' then 'student'
      else 'teacher'
    end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;
