# Amar Hisab setup

## 1. Supabase project details

Open Supabase Dashboard -> Project -> Connect (or Project Settings -> API).

Collect:
- Project URL (format: https://PROJECT_REF.supabase.co)
- Publishable key (or legacy anon key)

Only the publishable/anon key belongs in the mobile app. Never use or share the service_role/secret key in Flutter or GitHub Actions build variables.

## 2. Database installation

For a new project, open SQL Editor and run these files in order:

1. `supabase/schema.sql`
2. `supabase/migrations/20261204_subscription_entitlements.sql`
3. `supabase/migrations/20261205_customer_categories.sql`

If the initial schema is already installed, do not rerun it blindly. Run only migrations that have not yet been applied. Keep a written record of completed migrations.

## 3. Admin account

Create the admin user through Supabase Authentication. Then set that user's profile role to `admin` using SQL Editor, substituting the actual Auth user UUID. For the configured owner email:

```sql
update public.profiles
set role = 'admin'
where id = (
  select id from auth.users
  where email = 'mdshimul6039@gmail.com'
);
```

Confirm exactly one row was updated. Never allow customers to change their own role.

## 4. Authentication providers

- Enable Email provider.
- Configure Site URL and allowed Redirect URLs for email confirmation and password reset.
- Verify email confirmation and password reset using a real inbox.
- Phone OTP is optional and requires enabling Phone provider plus configuring a supported SMS provider and testing a real SMS delivery.

## 5. Mobile app build

The Customer and Admin apps use the project URL and publishable key via GitHub Actions secrets:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Do not commit real credentials. Never place the service-role key in the app.

## 6. Production checks

Use `docs/GO-LIVE-CHECKLIST.md` to verify RLS isolation, subscription expiry, payment review, export, device behavior, privacy and release requirements. Payment verification is manual; the app does not integrate automatic bKash, Nagad, Rocket or Upay gateway verification.
