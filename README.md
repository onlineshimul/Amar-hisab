# Amar Hisab

Bangla-first personal income and expense management system with separate Customer and Admin Android apps.

## Applications

- **Customer app** (`apps/customer`): Supabase email/password authentication, personal ledgers, income/expense entries, subscription status, manual payment requests, PDF and Excel exports.
- **Admin app** (`apps/admin`): role-gated admin login and manual payment request review with subscription activation through a protected database function.

## Project structure

- `apps/customer/lib`: Customer Flutter application.
- `apps/admin/lib`: Admin Flutter application.
- `supabase/schema.sql`: Initial database schema, triggers, row-level security, and payment-review function.
- `supabase/migrations/20261204_subscription_entitlements.sql`: Subscription enforcement and first-approved-payment 60-day entitlement.
- `docs/SETUP.md`: Supabase project setup.
- `docs/DELIVERY-SETUP.md`: Android build, release, and operational setup.

## Build

GitHub Actions workflow: [Build Amar Hisab APKs](https://github.com/onlineshimul/Amar-hisab/actions/workflows/build-apks.yml).

Required repository Actions secrets:
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Only the Supabase publishable/anon key may be included in mobile clients. Never commit a service-role key, database password, signing key, or other private secret.

## Required before production launch

1. Run `supabase/schema.sql` in the Supabase SQL Editor.
2. Create the owner Auth user and set `profiles.role = 'admin'` for that account.
3. Run `supabase/migrations/20261204_subscription_entitlements.sql` after the schema.
4. Verify email authentication, password reset delivery, RLS policies, and payment review in the actual Supabase project.
5. Manually verify bKash, Nagad, Rocket, and Upay transactions before approving payment requests. Automatic payment-gateway verification is not integrated.
6. Complete physical-device QA, private Android release signing, privacy-policy review, and Play Store compliance before public distribution.

APK Build success confirms compilation only; it does not by itself prove that the production Supabase project, payment accounts, or every user flow has been tested.
