# Confirmed product configuration

- Customer app name: Amar Hisab
- Admin app name: Amar Hisab Admin
- Monthly subscription: BDT 30 for 30 days
- Payment verification: manual by an administrator
- Payment methods: bKash, Nagad, Rocket, Upay
- Receiver number supplied: 01934567019
- Languages: Bangla and English
- Theme: Green and White
- Reports: PDF and Excel export

## Payment number note
Only one receiver number was supplied. Confirm that 01934567019 is the correct receiving number for all four payment methods before publishing payment instructions. The app should display the selected method and this number, then collect sender number and transaction ID. Never mark a payment as successful based only on user input; an admin must verify it.

## Build prerequisites still required
- Supabase project API URL in the form https://<project-ref>.supabase.co
- Supabase publishable key (or legacy anon key)
- Confirmed Android application IDs / package names (defaults can be selected during build)
- Android signing/release credentials should be generated securely at release time; never commit keystores or passwords.
