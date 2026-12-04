# Amar Hisab APK delivery setup

## What is included
- Separate Capacitor Android projects generated at build time for Customer and Admin.
- Supabase email/password authentication.
- Customer-side local ledger UI and signed-in ledger entry submission.
- Admin console gated by `profiles.role = 'admin'`.
- Manual payment request queue (৳30) for admin review.
- GitHub Actions workflow builds two debug APK artifacts.

## Required GitHub Actions secrets
In repository Settings -> Secrets and variables -> Actions, add:
- `SUPABASE_URL`: the Supabase project URL.
- `SUPABASE_PUBLISHABLE_KEY`: the Supabase publishable/anon client key.

Do not add a service-role key to these secrets for mobile builds. Never commit keys to source control.

## Build
Push to `main` or open Actions -> Build Amar Hisab Android APKs -> Run workflow.
The workflow creates two artifacts:
- `amar-hisab-customer-debug-apk`
- `amar-hisab-admin-debug-apk`

These are debug/test APKs, not Play Store signed release APKs.

## Supabase checks required before production
1. Run the repository's `supabase/schema.sql` in Supabase SQL Editor.
2. Enable email/password authentication.
3. Create the admin user using the email configured by the owner, then set that user's `profiles.role` to `admin` using the SQL Editor.
4. Verify RLS policies protect all user data and only admins can read/update payment requests.
5. Configure a trusted server-side payment verification process before marking any payment as paid or activating subscriptions. The app only creates pending manual requests; it does not verify bKash/Nagad/Rocket/Upay transactions automatically.
6. Validate the schema column names against the current SQL before enabling cloud ledger sync. Local ledger data remains on-device until sync is implemented.

## Current limitations
This is an initial functional app scaffold. It is not yet a production accounting product: ledger sync/ledger creation, secure payment gateway integration, subscription enforcement, password reset, signed release builds, QA and store compliance still require implementation and testing.
