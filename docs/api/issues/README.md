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
| [27](27-personal-vs-business-account-how-does-the-app-tell-them-apart.md) | Question | Personal vs Business account: how does the app tell them apart? | draft |
| [28](28-business-teams-roles-and-transfer-approvals.md) | Question | Business teams, roles and transfer approvals: planned? what shape? | draft |
| [29](29-kyb-tier-3-or-kyc-submit-and-fields-with-no-home.md) | Question | KYB: tier 3 or /kyc/submit, and design fields with no home | draft |
| [30](30-personal-kyc-questionnaire-has-no-endpoint.md) | Question | The personal KYC questionnaire in the new design has no endpoint | draft |
| [31](31-withdraw-to-bank-account.md) | Question | Withdraw to a bank account: which endpoints? | draft |
| [32](32-gbp-and-eur-accounts.md) | Question | GBP and EUR accounts: are they coming? | draft |
| [33](33-rewards-referrals-and-support.md) | Question | Rewards, referrals and support: planned? what shape? | draft |
| [34](34-profile-photo-and-residential-address.md) | Question | Profile photo and residential address: where do they live? | draft |
| [35](35-convert-rate-lock-60-seconds-or-30-minutes.md) | Question | Convert rate lock: 60 seconds in the design, 30 minutes from the server | withdrawn: design v3 removed the timer |
| [36](36-region-tabs-global-africa-asia-server-or-client.md) | Question | Region tabs (Global, Africa, Asia): server or client? | draft |
| [37](37-does-china-payments-execute-need-the-transaction-pin.md) | Question | Does POST /china-payments/execute need the transaction PIN? | draft |
| [38](38-swagger-request-examples-contradict-real-bodies.md) | Docs | Swagger request examples contradict the real request bodies | draft |
| [39](wrong-current-pin-returns-409.md) | Bug | Wrong current PIN returns 409, other wrong credentials return 400 or 401 | draft |
| [40](dead-refresh-token-always-says-reuse-detected.md) | Bug | Every dead refresh token answers "Token reuse detected" | draft |
| [41](password-change-and-reset-leave-sessions-alive.md) | Bug | Password change keeps every session alive, reset leaves the access token valid | draft |
| [42](tier-1-completed-endpoint-and-the-confirmation-path.md) | Question | Tier 1 completed call: who confirms the result, and does test mode ever confirm? | draft |
| [43](43-naira-account-bvn-the-design-asks-server-takes-consent-only.md) | Question | Naira account: the design asks for a BVN, the server takes consent only | withdrawn: design v3 removed the BVN step |
| [44](app-config-maintenance-minimum-version-disabled-channels.md) | Question | App config: is there a source for maintenance mode, minimum version and disabled channels? | draft |
| [45](kenya-payout-waitlist.md) | Question | Kenya payouts: how does a user join the waitlist? | draft |
| [46](transaction-item-shape-and-single-transaction-endpoint.md) | Question | Transactions: what does an item look like, and is there one detail endpoint? | draft |
| [47](wallet-and-account-item-shape.md) | Question | Wallets: what does an account item look like? | draft |
