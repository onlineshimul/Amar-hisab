# Build status

## Confirmed
- Monthly fee: BDT 30 / 30 days
- Manual payment verification
- Payment channels: bKash, Nagad, Rocket, Upay
- Receiver number provided: 01934567019 (must be confirmed for each channel)
- Bangla + English
- Green + White theme
- PDF and Excel report export

## Remaining before an installable APK can be configured
1. Obtain the actual Supabase Project URL and publishable/anon key.
2. Apply `supabase/002_product_config.sql` after the initial schema.
3. Implement and connect the Android customer/admin applications.
4. Configure a secure Android build/signing pipeline.
5. Build, install, and test both APKs on real Android devices.

The repository currently contains the database scaffold and setup documentation. It is not yet a completed Android application, and no APK has been generated.
