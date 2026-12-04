# Amar Hisab

Bangla-first personal income and expense management system with separate Customer and Admin Android apps.

## Applications

- **Customer app** (`apps/customer`): Supabase email/password and optional phone OTP authentication, personal ledgers, income/expense entries, subscription status, manual payment requests, PDF, Excel and CSV exports.
- **Admin app** (`apps/admin`): role-gated admin login and manual payment request review with subscription activation through a protected database function.

## Project structure

- `apps/customer/lib`: Customer Flutter application.
- `apps/admin/lib`: Admin Flutter application.
- `supabase/schema.sql`: Initial database schema, triggers, row-level security, and payment-review function.
- `supabase/migrations/20261204_subscription_entitlements.sql`: Subscription enforcement and first-approved-payment 60-day entitlement.
- `supabase/migrations/20261205_customer_categories.sql`: Ledger entry categories and query indexes.
- `docs/SETUP.md`: Supabase project setup.
- `docs/DELIVERY-SETUP.md`: Android build, release, and operational setup.
- `docs/GO-LIVE-CHECKLIST.md`: Required pre-launch verification steps.

## Build

GitHub Actions workflow: [Build Amar Hisab APKs](https://github.com/onlineshimul/Amar-hisab/actions/workflows/build-apks.yml).

Required repository Actions secrets:
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Only the Supabase publishable/anon key may be included in mobile clients. Never commit a service-role key, database password, signing key, or other private secret.

## Required before production launch

1. Run `supabase/schema.sql` in the Supabase SQL Editor on a new project.
2. Create the owner Auth user and set `profiles.role = 'admin'` for that account.
3. Run both migrations in order: `20261204_subscription_entitlements.sql`, then `20261205_customer_categories.sql`.
4. Configure and verify email authentication, password-reset redirect URLs, and (if phone login is offered) an SMS provider and phone OTP settings.
5. Verify RLS isolation, subscription expiry, payment review, and all customer flows in the actual Supabase project.
6. Manually verify bKash, Nagad, Rocket, and Upay transactions before approving payment requests. Automatic payment-gateway verification is not integrated.
7. Complete physical-device QA, private Android release signing, privacy-policy review, and Play Store compliance before public distribution.

APK Build success confirms compilation only; it does not by itself prove that the production Supabase project, payment accounts, or every user flow has been tested.
