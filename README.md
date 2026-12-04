# Amar Hisab

Bangla-first personal হিসাব management system with separate Customer and Admin Android apps.

## Project structure
- `supabase/schema.sql`: database schema, row-level security, subscription and payment tables.
- `apps/customer`: customer app (planned).
- `apps/admin`: admin app (planned).
- `docs/SETUP.md`: setup instructions.

## Important
Never commit Supabase service-role keys, passwords, signing keys, or production secrets. The client app must use only the Supabase publishable/anon key.

## Current status
Initial project scaffold. Supabase project credentials and Android build configuration still need to be connected and verified.
