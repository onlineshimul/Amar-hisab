# Amar Hisab go-live checklist

Do not mark the app production-ready until each applicable check is completed against the actual Supabase project and physical Android devices.

## Supabase and access control

- [ ] Initial schema is installed on the intended project.
- [ ] Both subscription and category migrations are applied in order.
- [ ] The owner Auth account exists and exactly one profile has `role = 'admin'`.
- [ ] A normal customer cannot read or change another customer's profile, ledgers, entries, subscriptions, or payment requests.
- [ ] A normal customer cannot change their own role or approve a payment.
- [ ] Admin review function rejects non-admin callers.
- [ ] Expired subscription can read existing data but cannot create, update, or delete ledgers/entries.
- [ ] Active subscription permits the intended ledger and entry operations.

## Customer app

- [ ] Email signup, email confirmation, login, logout, and password reset work.
- [ ] Phone signup/login/OTP work only if Phone provider and SMS delivery are configured.
- [ ] New ledger, opening balance, description, income, expense, category, edit and delete work.
- [ ] Dashboard totals match a hand-calculated test ledger.
- [ ] PDF, Excel and CSV files open and contain the expected data.
- [ ] Subscription status and expiry date match the database.
- [ ] Payment request rejects empty details and duplicate transaction IDs.
- [ ] App handles offline/network errors without losing already-saved records.
- [ ] Bangla and English mode are checked; note that current translation coverage is partial.

## Admin app and payments

- [ ] Correct admin can log in; customer account is denied and signed out.
- [ ] Pending payment requests appear with correct amount, method, sender and transaction ID.
- [ ] Approve and reject actions work exactly once.
- [ ] Admin verifies transaction in the relevant provider account before approval.
- [ ] First approved subscription receives the configured first-purchase entitlement; later approvals extend from the current expiry.
- [ ] Customer sees updated subscription state after refresh/re-login.

## Device and release

- [ ] Install both APKs on physical Android devices.
- [ ] Test small and large screens, app restart, session persistence, and Android back navigation.
- [ ] Confirm no secrets other than the public Supabase publishable key are embedded.
- [ ] Configure private release signing outside source control.
- [ ] Publish privacy policy and review Google Play account deletion/data-safety requirements.
- [ ] Complete security review, customer support contact, backup/export and incident-response process.

## Known product limitations

- Payment collection and verification are manual; no automatic bKash, Nagad, Rocket or Upay gateway integration exists.
- Phone OTP requires a configured Supabase SMS provider.
- Password reset uses email only and must be verified with the project's redirect configuration.
- Admin app currently focuses on payment review; it is not a full customer analytics or account-management console.
- Successful CI build/analyzer checks do not replace live backend integration tests or physical-device QA.
