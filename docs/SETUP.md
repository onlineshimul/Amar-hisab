# Amar Hisab setup

## 1. Supabase project details
Open Supabase Dashboard > Project > Connect (or Project Settings > API).

Collect:
- Project URL (format: https://PROJECT_REF.supabase.co)
- Publishable key (or legacy anon key)

Do not share or put the service_role/secret key in a mobile app.

## 2. Database
Open SQL Editor, paste and run `supabase/schema.sql`.

## 3. Admin account
Create the admin user through Supabase Authentication. Then set that user's profile role to `admin` using the SQL Editor, substituting the actual Auth user UUID.

## 4. Mobile app
The customer and admin apps will use the project URL and publishable key via local environment variables. Do not commit real credentials.
