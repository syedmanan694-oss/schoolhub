# SchoolHub — Full-stack school management starter

SchoolHub is a React + Vite application connected to Supabase. It includes role-aware dashboards, student/teacher/class records, attendance and exam results. It is a real database-backed starter, not a static mockup.

## Included
- Supabase email/password authentication
- Admin, teacher and student role-based navigation
- Admin: manage student/teacher profiles and classes
- Staff: view students/classes, record attendance and enter results
- Students: view their own attendance and results
- PostgreSQL schema, constraints, indexes and Row Level Security policies
- Responsive layout for desktop and mobile

## 1. Create the Supabase backend
1. Create a project at https://supabase.com.
2. Open **SQL Editor** in the Supabase dashboard.
3. Paste all of `supabase/schema.sql` and run it.
4. Open **Project Settings → API** and copy the Project URL and `anon`/publishable key.

## 2. Configure the app
```bash
npm install
cp .env.example .env
```
Open `.env` and set:
```env
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY
```
Do not use a `service_role` key in the browser or commit `.env` to GitHub.

## 3. Create the first admin
1. In Supabase open **Authentication → Users → Add user** and create the school admin email/password.
2. Copy that user's UUID.
3. In **SQL Editor**, run this query after replacing the values:
```sql
insert into public.profiles (id, full_name, email, role)
values ('AUTH_USER_UUID', 'School Administrator', 'admin@school.com', 'admin');
```
Use the exact email used for the Auth user. Sign in through the app.

## 4. Add teacher and student accounts
For each teacher/student:
1. Create an Auth user in Supabase **Authentication → Users → Add user**.
2. Copy its UUID.
3. Sign in as admin and use the Add Student / Add Teacher form. Enter the Auth user's UUID in the **Auth user UUID** field, and enter the matching name and email. The UUID links the profile to the login account. Alternatively, insert the profile using SQL:
```sql
insert into public.profiles (id, full_name, email, role, student_code)
values ('AUTH_USER_UUID', 'Student Name', 'student@school.com', 'student', 'STU-001');
```
For a teacher, use role `teacher` and omit `student_code`. Give the user their temporary password securely and ask them to change it.
The in-app forms create the database profile for an Auth user that already exists; they do not create login accounts. Supabase Auth user creation requires a trusted server-side Admin API; never expose the service-role key in the browser. For production, implement a Supabase Edge Function protected by admin authorization for account provisioning.

## 5. Run locally
```bash
npm run dev
```
Open the local URL printed by Vite (usually http://localhost:5173).

## 6. Build and deploy with GitHub + Vercel
1. Create a GitHub repository and upload the project files (do not upload `.env` or `node_modules`).
2. Import the repository into https://vercel.com.
3. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Vercel → Project Settings → Environment Variables.
4. Deploy. Redeploy after changing environment variables.

## Notes before real school-wide use
- This is a functional starter, not a certified school information system.
- Have a developer review policies, backups, privacy requirements and account provisioning before using real student data.
- The current forms for adding student/teacher records are basic profile inserts and need the corresponding Auth user to exist first. Use the SQL workflow above for account creation.
- Add school-specific features such as fees, timetable, parent accounts, notifications, audit logs and bulk import as needed.
