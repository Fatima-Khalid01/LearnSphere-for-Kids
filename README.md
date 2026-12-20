# LearnSphere for Kids

A playful classroom learning website for children, with classes, English/Urdu/Math lessons, stories, quizzes, attendance, and teacher/admin areas.

## Open or deploy

- Open `index.html` in a browser, or deploy the repository root using a static host such as Cloudflare Pages, Netlify, or Vercel.
- `database/setup.sql` contains the Supabase database setup and Row Level Security policies.
- The original `learning-land.zip` is kept as an untouched backup of the supplied project archive.
- The same updated app and SQL are also available under `learning-land/` for hosts configured to use that folder as the site root.

## Connect Supabase

1. Open the existing Supabase project used by this app. The configured URL is in `index.html` under `LEARNSPHERE_CONFIG`.
2. In Supabase, open **SQL Editor → New query**.
3. Paste the complete contents of `database/setup.sql` and press **Run**.
4. In **Authentication → Providers → Email**, turn off email confirmation if you want admin-created teacher accounts to sign in immediately.
5. In **Authentication → Users**, create your admin user and enable Auto Confirm.
6. At the bottom of `database/setup.sql`, copy the commented first-admin statement, replace `YOUR_EMAIL_HERE` with the admin user's email, remove the leading SQL comment marker, and run that statement once.
7. Open the website. The connection indicator should say **Connected**. If it shows an error, tap it for a diagnosis.

The browser uses a Supabase **publishable** key. It is designed to be public; the database must be protected by the included Row Level Security policies. Never place a `sb_secret_...` or legacy `service_role` key in browser code.

## Tables created

`profiles`, `classes`, `subjects`, `materials`, `progress`, and `attendance_log`, plus the public `materials` Storage bucket, auth profile trigger, `is_admin()` / `is_staff()` functions, and RLS policies.

## Supabase SDK

The page uses the current Supabase JS v2 CDN build so the `sb_publishable_...` key format is handled correctly.
