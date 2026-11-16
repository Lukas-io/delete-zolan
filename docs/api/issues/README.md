# Issue drafts for the backend

Findings from the API walk, written as GitHub issues for the backend developer. Nothing is filed until the product owner approves it.

## How it works

1. A finding is written here as a draft, one file per issue, using the repo's **Backend report** template (`.github/ISSUE_TEMPLATE/backend-report.md`).
2. The product owner reads the drafts and says which to file, change or drop.
3. Approved drafts are filed on `ZolanHq/zolan-mobile` with the `backend` label. The issue number is written back into the table below and into GAPS.md.
4. When the backend answers or fixes it, we re-run the proving calls, log them, and close the issue with the new call numbers.

## Drafts

| Draft | Kind | Title | Status |
|---|---|---|---|
| [01](01-fx-quote-always-500.md) | Bug | GET /transfer/fx-quote always returns 500 | draft |
| [02](02-kora-banks-500.md) | Bug | GET /kora/banks returns 500 | draft |
| [03](03-transactions-list-500-on-filters.md) | Bug | GET /account/transactions returns 500 for some type and status values | draft |
| [04](04-logout-empty-body-keeps-refresh-token.md) | Bug | POST /auth/logout with an empty body leaves the refresh token working | draft |
| [05](05-china-payout-sender-saves-empty-and-bad-values.md) | Bug | PUT /user/china-payout-sender saves empty and badly formatted values | draft |
| [06](06-conversion-estimate-and-quote-rates-differ.md) | Bug | Conversion estimate and quote give different rates for one request | draft |
| [07](07-transfer-pin-length-check-mismatch.md) | Bug | POST /transfer accepts a 4 character PIN, PINs are 6 digits | draft |
| [08](08-most-errors-have-no-machine-readable-code.md) | Bug | Most errors carry no machine-readable code | draft |
| [09](09-error-format-inconsistent.md) | Bug | Errors are not always JSON: HTML 404s, no errors array on some | draft |
| [10](10-profile-patch-ignores-fields.md) | Bug | PATCH /user/profile ignores dateOfBirth, businessName, country, email | draft |
| [11](11-kyc-phone-otp-success-for-unreachable-number.md) | Bug | POST /kyc/phone/otp succeeds for a number that cannot get texts | draft |
| [12](12-transfer-quote-and-recipients-fields.md) | Question | What are the fields of POST /transfer/quote and /transfer/recipients? | draft |
| [13](13-missing-endpoints-devices-notifications-export-delete.md) | Question | Missing endpoints? Devices, notifications, statements, delete, push | draft |
| [14](14-sessions-and-login-questions.md) | Question | Sessions and login: token lifetimes, emailed code, PIN unlock | draft |
| [15](15-testing-on-staging-dojah-and-funding.md) | Question | Staging: how to complete Dojah, approve tier 1 and fund test users | draft |
| [16](16-onboarding-country-and-referral-source-format.md) | Question | Onboarding: format of country, and a fixed list for referralSource? | draft |
| [17](17-register-needs-business-name-and-all-fields-first.md) | Gap | Register needs businessName and every field before the email code | draft |
| [18](18-onboarding-requires-fields-the-app-does-not-collect.md) | Gap | Onboarding needs referralSource and primaryInterests, app has none | draft |
| [19](19-currencies-and-conversion-do-not-match-the-app.md) | Gap | Currencies: API has NGN, USD, CNY only, app has USDT and USDC | draft |
| [20](20-identity-verification-shape-differs-from-the-app.md) | Gap | Identity checks: Dojah widget, phone code and business form | draft |
| [21](21-swagger-does-not-match-the-api.md) | Docs | Swagger: empty responses, wrong auth marks, no login, wrong errors | draft |
| [22](22-broken-json-body-returns-500.md) | Bug | A cut-off JSON body returns 500 instead of 400 | draft |
| [23](23-register-accepts-a-phone-number-already-in-use.md) | Bug | POST /auth/register accepts a phone number that another account already uses | draft |
| [24](24-login-reveals-whether-an-email-has-an-account.md) | Bug | Login tells anyone whether an email has an account | draft |
| [25](25-is-the-idempotency-key-header-supported.md) | Question | Is the Idempotency-Key header supported? | draft |
| [26](26-what-does-user-search-search.md) | Question | What does GET /user/search search? | draft |
