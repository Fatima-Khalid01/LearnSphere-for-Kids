# LearnSphere for Kids

A playful classroom learning website for children, with classes, English/Urdu/Math lessons, stories, quizzes, attendance, and teacher/admin areas.

## Current Supabase connection

The app is configured for the existing Supabase project:

- Project ref: `xfochuexydpnxxcrmxft`
- Project URL: `https://xfochuexydpnxxcrmxft.supabase.co`
- Current status at the time this update was made: **ACTIVE_HEALTHY**
- The browser uses the project's publishable key from `LEARNSPHERE_CONFIG` in `index.html`.

The existing school data was preserved. The database already contained five classes, fourteen students, and four subjects. The compatibility migrations under `database/migrations/` add the missing tables used by this frontend and align the existing `principal` profile role with the Admin App.

**Do not rerun `database/setup.sql` on this existing project.** It is a one-time bootstrap script for a brand-new, empty Supabase project. The existing project has a larger school schema and existing data.

## Open or deploy

- Open `index.html` in a browser, or deploy the repository root using a static host such as Cloudflare Pages, Netlify, or Vercel.
- If a host is configured to use `learning-land/` as its site root, the updated copy is available there too.
- The original `learning-land.zip` remains untouched as a backup.

## Accounts and access

The application has separate **Student Login**, **Teacher Login**, and **Admin Login** pages, plus a **My Dashboard** route for signed-in users.

- **Students** can register from Student Login. Supabase Auth creates the login, and the database trigger creates the linked `profiles` row with the `student` role and active status. Quiz progress is stored against that authenticated profile ID.
- **Teachers** do not receive access just by registering. A teacher account is created from the Admin Portal and must be both approved and active before the Teacher Portal opens.
- **Admins** use the Admin Login page. The existing active `principal` account is recognized as an administrator; an `admin` role is also supported.
- **Student roster linking** is managed from Admin Portal → Complete school records → Student logins. Link a student's login to the matching record in the school roster so progress reports show the correct student name.

## Saving and retrieving school records

The Admin Portal retrieves the live records from Supabase and provides refreshable sections for the student register, student login links, teachers, attendance history, quiz/progress records, and academic records. The Attendance page saves marks against permanent student IDs and class/date attendance sessions. Student quiz completion saves scores in `progress`.

All school tables have Row Level Security enabled. Existing school data is preserved; do not run the one-time bootstrap script on this project.

## Fresh Supabase setup only

For a completely new, empty Supabase project:

1. Open **SQL Editor → New query**.
2. Paste the contents of `database/setup.sql` and press **Run**.
3. In **Authentication → Users**, create the admin user and enable Auto Confirm.
4. At the bottom of `database/setup.sql`, copy the commented first-admin statement, replace `YOUR_EMAIL_HERE` with the admin user's email, remove the leading SQL comment marker, and run that statement once.
5. Add the new project's Project URL and publishable key to `LEARNSPHERE_CONFIG` in `index.html`.

The browser key is a publishable key and is intended to be public. Never place a `sb_secret_...` or legacy `service_role` key in browser code. Keep RLS enabled and use the least privileges required.

## Database structure

The frontend uses these tables:

- `profiles`, `classes`, `subjects`, `materials`
- `progress`, `attendance_log`

The existing school schema may contain additional tables for students, teacher assignments, lesson content, and attendance sessions. The compatibility migrations are additive and do not drop those tables.

## Compatibility updates

- Recognize the existing active `principal` account as the Admin App administrator.
- Align class creation with the existing `grade_level` column.
- Supply the required `slug` when creating subjects.
- Add the `progress` and `attendance_log` tables with RLS policies.
- Ensure student sign-up creates a `student` profile, while teacher sign-up retains the `teacher` role.
- Surface database errors instead of silently treating failed queries as empty data.

