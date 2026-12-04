# Amar Hisab Android app setup

## Apps

- Customer app: Flutter Android app with email/password and optional phone OTP login, cloud ledgers, income/expense entries, PDF/Excel/CSV export, and manual subscription payment requests.
- Admin app: Flutter Android app with role-gated login, payment request review, and subscription activation through a server-side database function.
- APK builds are produced by GitHub Actions workflow `Build Amar Hisab APKs`.

## GitHub Actions secrets

In repository Settings -> Secrets and variables -> Actions, create:

- `SUPABASE_URL`: the Supabase project URL.
- `SUPABASE_PUBLISHABLE_KEY`: the Supabase publishable/anon client key.

Never add a Supabase service-role key to a mobile app or build workflow. The publishable key is intended for client use and must be protected by RLS.

## Supabase database setup

For a brand-new Supabase project:

1. Open Supabase Dashboard -> SQL Editor.
2. Run the complete `supabase/schema.sql` file.
3. Create the owner user in Authentication -> Users.
4. Set the owner role using the SQL below, then confirm exactly one row was updated:

   ```sql
   update public.profiles
   set role = 'admin'
   where id = (
     select id from auth.users
     where email = 'mdshimul6039@gmail.com'
   );
   ```

5. Run the migrations in this exact order:
   - `supabase/migrations/20261204_subscription_entitlements.sql`
   - `supabase/migrations/20261205_customer_categories.sql`

If the initial schema has already been installed, do not rerun it blindly; run only the two migrations that have not yet been applied. The category migration is safe to run more than once. Keep a record of which SQL files have been applied.

## Authentication configuration

- Enable Email provider in Supabase Authentication.
- For email confirmation and password reset, configure the project's Site URL and allowed Redirect URLs to match the app's implemented redirect flow; verify delivery using a real test email.
- Phone signup/login requires Phone provider enabled and a working SMS provider configured in Supabase. Do not advertise phone OTP as available until a real OTP is received and verified on a test device.
- Password reset currently uses email only.

## Payment and subscription

- Monthly plan currently costs ৳30 for 30 days.
- The first approved payment grants 60 days; subsequent approvals extend by 30 days.
- Payment requests for bKash, Nagad, Rocket, and Upay are manual. The Admin must independently verify each transaction in the provider account before approving it.
- No automatic gateway callback, payment reconciliation, or automated refund is integrated.

## Build and download

Push changes to `main` or open Actions -> Build Amar Hisab APKs -> Run workflow. Wait for both matrix jobs to complete, then open the successful run and download:

- `amar-hisab-customer-apk`
- `amar-hisab-admin-apk`

The workflow's successful APK build proves compilation only. It does not prove the live Supabase project or third-party providers are configured correctly.

## Production release requirements

These APKs are test builds. Before public distribution:

- Complete the checks in `docs/GO-LIVE-CHECKLIST.md`.
- Complete Android device QA on supported Android versions.
- Configure a private Android release signing key outside source control.
- Publish a privacy policy and verify Google Play data-safety and account-deletion requirements.
- Test backup/export and support/contact procedures.
- Consider a security review before storing customer financial records at scale.

Never expose a service-role key, database password, signing key, or SMS provider secret in Flutter source, APK build arguments, or public Git history.
