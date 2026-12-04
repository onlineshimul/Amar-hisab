# Amar Hisab Android app setup

## Apps
- Customer app: Flutter Android app with Supabase email/password login, cloud ledgers, income/expense entries, PDF and Excel export, and manual subscription payment requests.
- Admin app: Flutter Android app with role-gated login, payment request review, and subscription activation through a server-side database function.
- APK builds are produced by the GitHub Actions workflow `Build Amar Hisab APKs`.

## GitHub Actions secrets
In repository Settings -> Secrets and variables -> Actions, create:
- `SUPABASE_URL`: the Supabase project URL.
- `SUPABASE_PUBLISHABLE_KEY`: the Supabase publishable/anon client key.

Never add a Supabase service-role key to a mobile app or build workflow. The publishable key is intended for client use and must be protected by RLS.

## Build and download
Push changes to `main` or open Actions -> Build Amar Hisab APKs -> Run workflow. Wait for both matrix jobs to complete, then open the successful run and download:
- `amar-hisab-customer-apk`
- `amar-hisab-admin-apk`

These are test APKs. A Play Store release still needs a private Android signing key, release signing configuration, device QA, and store compliance checks.

## Supabase setup required
1. Open the Supabase project SQL Editor and run the complete `supabase/schema.sql` file.
2. In Supabase Authentication, enable Email provider.
3. Create an Auth user with the owner admin email, then run this SQL after that user exists:
   ```sql
   update public.profiles
   set role = 'admin'
   where id = (select id from auth.users where email = 'mdshimul6039@gmail.com');
   ```
   Confirm exactly one row was updated. Never allow customers to change their own role.
4. Confirm the `profiles`, `ledgers`, `ledger_entries`, `subscription_plans`, `subscriptions`, and `payment_requests` tables and RLS policies exist.
5. The Admin app calls the `admin_review_payment` database function. After running the initial schema, run `supabase/migrations/20261204_subscription_entitlements.sql` in the SQL Editor. It enforces subscription access at the database policy level and grants 60 days on the first approved payment (paid month + following free month), then 30 days on later approvals. Existing users' already-created subscriptions are not retroactively changed.
6. Payment review is manual. The app does not verify bKash, Nagad, Rocket, or Upay transactions automatically. Admin must verify each transaction in the relevant provider account before approving it.

## Important limitations before public launch
- The apps are an initial working build, not a fully audited production accounting service.
- The app now displays subscription status and blocks ledger/entry writes when expired; the matching RLS migration must also be run in Supabase for server-side enforcement.
- Automatic bKash/Nagad/Rocket/Upay gateway verification is not integrated; payment requests remain manual and require configured receiving-account instructions plus admin verification. Password reset UI is present but email delivery/redirect must be tested. Automated tests, device QA, signed Play Store release and privacy/store policy review remain outstanding.
- Local browser prototype files under `apps/*/src` are separate from the Flutter APK apps; the APK workflow builds the Flutter apps under `apps/*/lib`.
