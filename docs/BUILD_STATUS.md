# Build status

Last repository audit: 2026-12-29

## Confirmed from GitHub

- Repository: `onlineshimul/Amar-hisab`, default branch `main`.
- Latest commit currently on `main`: `e3336a5` (2026-12-05), fixing customer subscription start-time checks.
- GitHub Actions run #65 completed successfully on 2026-12-05.
- Both build jobs succeeded: customer APK and admin APK.
- Two downloadable build artifacts exist:
  - `amar-hisab-customer-apk`
  - `amar-hisab-admin-apk`
- The repository contains separate Flutter source folders for customer and admin apps, Supabase schema/migrations, and a build workflow.
- Product configuration documented in the repository: BDT 30 per 30 days, manual payment verification, bKash/Nagad/Rocket/Upay, Bangla + English, and PDF/Excel/CSV export.

## Not yet verified

- Whether GitHub Actions secrets `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` were populated correctly at build time.
- Whether the deployed Vercel website currently loads and can reach the intended Supabase project.
- Whether email signup/login, password reset, ledger CRUD, reports, subscription enforcement, and admin payment approval work against the live database.
- Whether both APKs have been installed and tested on physical Android devices.
- Whether a private release signing key and Play Store release configuration are ready.

## Next required work

1. Verify the live Vercel deployment and Supabase URL/key configuration without exposing credentials.
2. Check Supabase schema and migrations on the intended project, including RLS and admin permissions.
3. Run customer and admin end-to-end tests using test accounts and test payment records.
4. Download and install both existing APK artifacts, then test on Android devices.
5. Fix any discovered issues, rebuild both APKs, and complete the go-live checklist.

A successful CI build proves that APK compilation completed. It does not prove live backend connectivity, correct secrets, payment processing, or production readiness.
