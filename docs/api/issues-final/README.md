# Final issue drafts for the backend

Merged and verified set, 2026-12-14. Sources: the old drafts in `docs/api/issues/` (written 2026-11-16), the asks in `docs/api/ASKS.md`, and the verified gap list in `docs/api/GAPS.md` (checked 2026-12-13 against the live Swagger spec). Nothing here is filed. `docs/api/issues/` is left as it was.

Three kinds: Bug (the server does something wrong, with proving call numbers), Ask (something the app needs, no endpoints prescribed) and Question (a decision or answer the backend developer must give). Bugs and questions follow `.github/ISSUE_TEMPLATE/backend-report.md`. Asks follow the ASKS format.

Order: blocking first (KYC tier 1 first of all), then bugs, then high asks, then normal asks, then the remaining questions. The number in the first column is the draft number.

[00-index.md](00-index.md) is the index issue to pin.

## Issues

| # | kind | priority | side | area | title | sources |
|---|---|---|---|---|---|---|
| [01](01-kyc-tier-1-identity-check-with-the-face-verification.md) | Ask | blocking | personal | kyc | KYC tier 1: identity check with the face verification partner, result decided by the server | old drafts 15, 20, 42; asks A3; gaps F7, E19, T2, T3 |
| [02](02-staging-how-to-complete-dojah-approve-tier-1-and-fund-test.md) | Question | blocking | both | kyc | Staging: how to complete Dojah, approve tier 1 and fund test users | old drafts 15; asks A3, A5; gaps T1, T2, T3 |
| [03](03-transaction-pin-checked-by-the-server.md) | Ask | blocking | both | auth | Transaction PIN checked by the server | old drafts 37; asks A2; gaps S95, S70, S91, M2, M7, E6, E9 |
| [04](04-sign-in-with-a-code-from-an-authenticator-app.md) | Ask | blocking | both | auth | Sign in with a code from an authenticator app | asks A1; gaps S81, F3 |
| [05](05-personal-verification-questions.md) | Ask | blocking | personal | kyc | Personal verification questions | old drafts 20, 30; asks A4; gaps S8, S20, F8 |
| [06](06-deposits-that-land-and-show-up.md) | Ask | blocking | both | wallets | Deposits that land and show up | asks A5; gaps S102 |
| [07](07-withdraw-to-a-bank-account-start-to-finish.md) | Ask | blocking | both | wallets | Withdraw to a bank account, start to finish | old drafts 31; asks A6; gaps S11, S39 |
| [08](08-send-a-payment-start-to-finish.md) | Ask | blocking | both | send | Send a payment, start to finish | asks A7; gaps S17, S68, M3, F1 |
| [09](09-what-are-the-fields-of-post-transfer-quote-and-transfer.md) | Question | blocking | both | send | What are the fields of POST /transfer/quote and /transfer/recipients? | old drafts 12; asks A7, A31; gaps M3, S105 |
| [10](10-convert-between-any-two-wallets.md) | Ask | blocking | both | rates | Convert between any two wallets | old drafts 19; asks A8; gaps M1, E5 |
| [11](11-business-verification-kyb-start-to-finish.md) | Ask | blocking | business | business | Business verification (KYB), start to finish | old drafts 20, 29; asks A9; gaps BZ1, BZ3, B6, F2 |
| [12](12-transactions-list-500-on-filters.md) | Bug | high | both | wallets | GET /account/transactions returns 500 for some type and status values | old drafts 03; asks A23; gaps E3, M4 |
| [13](13-logout-empty-body-keeps-refresh-token.md) | Bug | high | both | auth | POST /auth/logout with an empty body leaves the refresh token working | old drafts 04; asks A14; gaps E7, S97 |
| [14](14-conversion-estimate-and-quote-rates-differ.md) | Bug | high | both | rates | Conversion estimate and quote give different rates for one request | old drafts 06; asks A8; gaps E5 |
| [15](15-dead-refresh-token-always-says-reuse-detected.md) | Bug | high | both | auth | Every dead refresh token answers "Token reuse detected" | old drafts 40; asks A14; gaps E11, S97 |
| [16](16-password-change-and-reset-leave-sessions-alive.md) | Bug | high | both | auth | Password change keeps every session alive, reset leaves the access token valid | old drafts 41; asks A14; gaps E12, S97 |
| [17](17-fx-quote-always-500.md) | Bug | high | both | rates | GET /transfer/fx-quote always returns 500 | old drafts 01; asks A32; gaps E1 |
| [18](18-kora-banks-500.md) | Bug | normal | both | wallets | GET /kora/banks returns 500 | old drafts 02; asks A26; gaps E2, S104 |
| [19](19-china-payout-sender-saves-empty-and-bad-values.md) | Bug | normal | personal | send | PUT /user/china-payout-sender saves empty and badly formatted values | old drafts 05; asks A57; gaps E4, E8 |
| [20](20-transfer-pin-length-check-mismatch.md) | Bug | normal | both | send | POST /transfer accepts a 4 character PIN, PINs are 6 digits | old drafts 07; asks A2; gaps E6 |
| [21](21-wrong-current-pin-returns-409.md) | Bug | normal | both | auth | Wrong current PIN returns 409, other wrong credentials return 400 or 401 | old drafts 39; asks A2; gaps E9 |
| [22](22-error-format-inconsistent.md) | Bug | normal | both | auth | Errors are not always JSON: HTML 404s, no errors array on some | old drafts 09; asks A15; gaps D4 |
| [23](23-broken-json-body-returns-500.md) | Bug | normal | both | auth | A cut-off JSON body returns 500 instead of 400 | old drafts 22; asks A15; gaps E17 |
| [24](24-profile-patch-ignores-fields.md) | Bug | normal | personal | account | PATCH /user/profile ignores dateOfBirth, businessName, country, email | old drafts 10; asks A33; gaps E13 |
| [25](25-kyc-phone-otp-success-for-unreachable-number.md) | Bug | normal | personal | kyc | POST /kyc/phone/otp succeeds for a number that cannot get texts | old drafts 11; asks A56; gaps E14 |
| [26](26-register-accepts-a-phone-number-already-in-use.md) | Bug | normal | both | auth | POST /auth/register accepts a phone number that another account already uses | old drafts 23; asks A56; gaps E15 |
| [27](27-login-reveals-whether-an-email-has-an-account.md) | Bug | normal | both | auth | Login tells anyone whether an email has an account | old drafts 24; asks A56; gaps E16 |
| [28](28-swagger-does-not-match-the-api.md) | Bug | normal | both | auth | Swagger does not match the API | old drafts 21, 38; gaps D1, D2, D3, D5, D6 |
| [29](29-sign-in-with-apple-and-google.md) | Ask | high | both | auth | Sign in with Apple and Google | asks A10; gaps S93 |
| [30](30-sign-up-and-first-questions-that-match-the-design.md) | Ask | high | both | auth | Sign up and first questions that match the design | old drafts 16, 17, 18; asks A12; gaps B1, B2, B3, B4, B5, BZ30 |
| [31](31-authenticator-app-two-factor-turn-on-and-off.md) | Ask | high | both | auth | Authenticator app two-factor: turn on and off | asks A13; gaps S21, S55 |
| [32](32-clear-reasons-for-every-error.md) | Ask | high | both | auth | Clear reasons for every error | old drafts 08; asks A15; gaps S94, E10, E17 |
| [33](33-what-the-user-is-allowed-to-do-with-the-reason.md) | Ask | high | both | account | What the user is allowed to do, with the reason | asks A16; gaps S99, S74 |
| [34](34-force-update-maintenance-and-switched-off-channels.md) | Ask | high | both | account | Force update, maintenance and switched-off channels | old drafts 44; asks A17; gaps S100 |
| [35](35-proof-of-address-and-review-results.md) | Ask | high | personal | kyc | Proof of address and review results | asks A18; gaps S18, S19 |
| [36](36-wallets-for-a-brand-new-user.md) | Ask | high | both | wallets | Wallets for a brand new user | old drafts 19, 47; asks A19; gaps S6, S66, F4 |
| [37](37-stablecoin-wallets-and-deposit-details.md) | Ask | high | both | wallets | Stablecoin wallets and deposit details | old drafts 19; asks A20; gaps S5, S35 |
| [38](38-gbp-and-eur-accounts-and-account-terms.md) | Ask | high | personal | wallets | GBP and EUR accounts and account terms | old drafts 32; asks A21; gaps S15, S36 |
| [39](39-total-portfolio-value.md) | Ask | high | both | wallets | Total portfolio value | asks A22; gaps S103 |
| [40](40-transaction-list-with-filters-and-paging.md) | Ask | high | both | wallets | Transaction list with filters and paging | old drafts 46; asks A23; gaps S38, S113, M4, E3 |
| [41](41-notifications-list-and-unread-count.md) | Ask | high | both | account | Notifications list and unread count | old drafts 13; asks A24; gaps S2, S40 |
| [42](42-push-notifications-that-open-the-right-screen.md) | Ask | high | both | account | Push notifications that open the right screen | old drafts 13; asks A25; gaps S16 |
| [43](43-saved-bank-accounts.md) | Ask | high | both | wallets | Saved bank accounts | asks A26; gaps S104, S91, E2 |
| [44](44-holder-name-check-before-saving-or-paying.md) | Ask | high | both | send | Holder name check before saving or paying | asks A27; gaps S23, S65, S106 |
| [45](45-balance-and-limit-checks-on-the-review-screen.md) | Ask | high | both | send | Balance and limit checks on the review screen | asks A28; gaps S67 |
| [46](46-safe-retries-for-send-and-convert.md) | Ask | high | both | send | Safe retries for send and convert | old drafts 25; asks A29; gaps S101, E18 |
| [47](47-find-another-zolan-user.md) | Ask | high | both | send | Find another Zolan user | old drafts 26; asks A30; gaps S7 |
| [48](48-saved-recipients.md) | Ask | high | both | send | Saved recipients | asks A31; gaps S105 |
| [49](49-rates-with-fees-and-open-corridors.md) | Ask | high | both | rates | Rates with fees and open corridors | old drafts 36; asks A32; gaps S60, S61, M6, E1 |
| [50](50-profile-photo-address-and-next-of-kin.md) | Ask | high | personal | account | Profile photo, address and next of kin | old drafts 34; asks A33; gaps S14, E13 |
| [51](51-delete-account.md) | Ask | high | both | account | Delete account | old drafts 13; asks A34; gaps S4 |
| [52](52-team-members-and-roles.md) | Ask | high | business | business | Team members and roles | old drafts 28; asks A35; gaps BZ4, BZ7 |
| [53](53-business-name-and-verification-status-on-home.md) | Ask | high | business | business | Business name and verification status on Home | asks A36; gaps BZ20 |
| [54](54-business-wallets-and-history-kept-separate.md) | Ask | high | business | business | Business wallets and history kept separate | asks A37; gaps BZ40 |
| [55](55-business-forms-option-lists-and-field-errors.md) | Ask | high | business | business | Business forms: option lists and field errors | asks A38; gaps BZ2, BZ50, S75 |
| [56](56-telling-the-phone-when-verification-finishes.md) | Ask | high | business | business | Telling the phone when verification finishes | asks A39; gaps BZ5, BZ10 |
| [57](57-countries-timings-and-upload-rules.md) | Ask | normal | both | account | Countries, timings and upload rules | asks A40; gaps S71, S72 |
| [58](58-password-and-pin-rules-code-length.md) | Ask | normal | both | auth | Password and PIN rules, code length | asks A41; gaps S73, BZ31 |
| [59](59-device-safety-signals.md) | Ask | normal | both | auth | Device safety signals | asks A42; gaps S98 |
| [60](60-first-deposit-free-offer.md) | Ask | normal | personal | wallets | First deposit free offer | asks A43; gaps S37 |
| [61](61-home-promo-banners.md) | Ask | normal | both | account | Home promo banners | asks A44; gaps S110 |
| [62](62-report-a-transaction.md) | Ask | normal | both | wallets | Report a transaction | asks A45; gaps S111 |
| [63](63-receipt-or-proof-of-payment.md) | Ask | normal | both | wallets | Receipt or proof of payment | asks A46; gaps S112 |
| [64](64-statement-export.md) | Ask | normal | both | account | Statement export | old drafts 13; asks A47; gaps S3 |
| [65](65-alipay-and-wechat-qr-code-reading.md) | Ask | normal | personal | send | Alipay and WeChat QR code reading | asks A48; gaps S30 |
| [66](66-corridor-waitlist.md) | Ask | normal | personal | rates | Corridor waitlist | old drafts 45; asks A49; gaps S62 |
| [67](67-notification-channels.md) | Ask | normal | personal | account | Notification channels | asks A50; gaps S22 |
| [68](68-rewards-and-referrals.md) | Ask | normal | personal | account | Rewards and referrals | old drafts 33; asks A51; gaps S12, S40 |
| [69](69-trusted-devices.md) | Ask | normal | both | auth | Trusted devices | old drafts 13; asks A52; gaps S1 |
| [70](70-changing-the-address-after-verification.md) | Ask | normal | personal | account | Changing the address after verification | asks A53; gaps S80 |
| [71](71-changing-one-business-detail-after-verification.md) | Ask | normal | business | business | Changing one business detail after verification | asks A54; gaps BZ35 |
| [72](72-second-person-approves-a-payout.md) | Ask | normal | business | business | Second person approves a payout | old drafts 28; asks A55; gaps S10 |
| [73](73-personal-vs-business-account-how-does-the-app-tell-them.md) | Question | high | both | business | Personal vs Business account: how does the app tell them apart? | old drafts 27; asks A9, A12, A35; gaps B5, F10 |
| [74](74-can-the-user-sign-in-with-a-phone-number.md) | Question | high | both | auth | Can the user sign in with a phone number? | asks A11; gaps S107 |
| [75](75-sessions-and-login-token-lifetimes-emailed-code-pin-unlock.md) | Question | normal | both | auth | Sessions and login: token lifetimes, emailed code, PIN unlock | old drafts 14; asks A1; gaps S96, F6, S97 |

## Merged

- Issue 01: ask A3 with old drafts 15 (the Dojah part), 20 (identity shape) and 42 (who confirms tier 1).
- Issue 05: ask A4 with old drafts 20 (phone code) and 30 (personal questionnaire).
- Issue 07: ask A6 with old draft 31.
- Issue 10: ask A8 with old draft 19 (conversion pairs).
- Issue 11: ask A9 with old drafts 20 (business form) and 29 (KYB route and fields).
- Issue 30: ask A12 with old drafts 16, 17 and 18.
- Issue 32: ask A15 with old draft 08 (error codes).
- Issue 34: ask A17 with old draft 44.
- Issue 36: ask A19 with old draft 47 and the CNY wallet row F4.
- Issue 38: ask A21 with old draft 32.
- Issue 40: ask A23 with old draft 46.
- Issue 46: ask A29 with old draft 25 (idempotency key).
- Issue 47: ask A30 with old draft 26 (user search).
- Issue 49: ask A32 with old draft 36 (region tabs).
- Issue 50: ask A33 with old draft 34.
- Issue 52: ask A35 with old draft 28 (teams and roles), and 72 takes the approval part.
- Issue 66: ask A49 with old draft 45 (Kenya waitlist).
- Issue 68: ask A51 with old draft 33 (rewards and referrals).
- Issue 03: ask A2 with old draft 37 (PIN on China execute and convert).
- Issue 28: old drafts 21 and 38 (Swagger problems).
- Issues 13, 15, 16 carry ask A14. Issues 25, 26, 27 carry ask A56. Issue 19 carries ask A57.

## Dropped or rewritten

- Old draft 35 (M5, convert rate lock 60 seconds or 30 minutes): design v3 (2026-12-01) removed the timer, so the server expiry stands. Whether an expired quote has a code is kept in issue 46.
- Old draft 43 (F9, naira account BVN): design v3 removed the "Enter your BVN" step, so the design now matches the server (consent only).
- Old draft 13 (missing endpoints: devices, notifications, statements, delete, push): no longer one question. Split into asks 69 (devices), 41 (notifications), 64 (statements), 51 (delete account) and 42 (push).
- Old draft 02, question about which bank list to use: `GET /paystack/banks` serves 280 banks (#0091). Only the 500 on `GET /kora/banks` stays, as issue 18.
- Old draft 12, question about which bank list to use: dropped for the same reason. The recipient and quote field list stays as issue 09. List, add and delete of recipients exist.
- Old draft 14, questions about the emailed code rule and about a password change ending sessions: the email code is known (login always answers that a code is needed, F3) and the session problems are bugs 15 and 16. Kept as issue 75 with token lifetimes and PIN unlock only.
- Old draft 19, PIN on convert and wallet questions: split across issues 10, 36, 37 and 03.
- Ask A14 (staying signed in and signing out safely): refresh, rotate, logout and logout-all exist. What remains is bugs 13, 15, 16 and the error codes in issue 32. Not a separate ask.
- Ask A56 (answers that do not leak): same need as bugs 25, 26 and 27. Kept as those bugs.
- Ask A57 (checks on China sender details): same need as bug 19. Kept as that bug.
- Ask A11 (sign in with a phone number): not a build ask, a decision. Rewritten as question 74.
- Ask A1, email code path: the email code works on the server and building the screen is app work (F3). Issue 04 now asks only for the authenticator app path.
- Ask A3, opening the Dojah widget: app work (F7). Issue 01 asks only for the server side result.
- Ask A27, bank name lookup: it exists for Nigerian bank accounts. Issue 44 asks for the rest (other route types, a match answer).
- Ask A26 and A31, saved bank accounts and saved recipients: list, add and delete of recipients exist, and `GET /paystack/banks` works. Both asks are reworded to what is still missing.
- Ask A13, email two-factor: it exists (`PATCH /user/security/two-factor`). Issue 31 asks only for the authenticator app.
- Support screen part of old draft 33 (S13) and GAPS S92: "Not backend", support links are app config.
- GAPS S90 (banner autoplay interval), S69 (Rates defaults), S114 (profile edit with no screen), S108 and S109 (hosting `apple-app-site-association` and `assetlinks.json`, infrastructure with an undecided domain): "Not backend" or not a request to the API, no issue.
- GAPS S96 (PIN login and biometric unlock on the phone): "Not backend", a product decision. The confirmation we need from the server is kept in issue 75.
- GAPS F1 (China payment steps with no screen), F2 (tier 2 and invite screens), F3 (email code screen), F5 (username and alias on the profile) and F6: app or design work, no backend ask.
