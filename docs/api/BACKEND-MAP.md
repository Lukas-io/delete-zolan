# Backend map

The app runs on mocks. Each repository method below is what gets swapped for a real call when the go-ahead comes.
Status as of 2026-11-30. Real calls were proven on staging on 2026-11-16 and after (call numbers like #0157 are in FLOW.md and ENDPOINTS.md).
All paths are under `/api/v1`. Gap ids (B1, S7, E19) are in GAPS.md. "dNN" is a draft in issues/README.md.

Status words: ready (proven by a call, shapes known, no blocker), proven-with-gaps (works, but something is missing or wrong, named in the last two columns), listed (in the spec, never called), blocked (needs KYC tier 1 or another unmet precondition), none (no endpoint).

Local-only members are not counted: `SessionRepository.hasSession`, `SessionRepository.discardLocalSession`, `WalletRepository.changes`, `PermissionsRepository.invalidations`.

## 1. Repositories

### SessionRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `isOnboarded` | `GET /user/me` | token | `hasOnboarded` | ready | |
| `markOnboarded` | `POST /auth/complete-onboarding` | `country`, `referralSource`, `primaryInterests[]` (one or more of seven fixed values) | none (`data: null`) | proven-with-gaps (#0035, #0037, #0038) | B3, B4, d16, d18. Personal design collects none of the three. |
| `login` | `POST /auth/verify` | `email`, `password` | `requiresTwoFactor`, `challengeId`, `resendAvailableIn`. With 2FA off: `user`, `accessToken`, `refreshToken` | proven-with-gaps (#0156, #0202) | F3 (emailed code has no screen), E16 (reveals whether an email exists), d24, d14 |
| `verifyLoginCode` | `POST /auth/verify-otp` | `email`, `challengeId`, `code` | `user {id, email, businessName}`, `accessToken`, `refreshToken` | ready (#0157, #0180, #0181) | |
| `signUp` | `POST /auth/register`, then `POST /auth/verify-email` | `email`, `firstName`, `lastName`, `businessName`, `phoneNumber` (+234...), `password` (8+) all at once; then `challengeId`, `email`, `code` | `challengeId`, `resendAvailableIn`; then `user`, tokens | proven-with-gaps (#0013 to #0018) | B1, B2 (all fields before the code, app collects them after), B5 (no account type field), E15, d17, d23, d27 |
| `requestOtp` | `POST /auth/resend-otp` | `email`, `challengeId` | `challengeId`, `resendAvailableIn: 60` | ready (#0009, #0179, #0213) | The 429 wait is in the message text only (no field). Spec also lists `POST /auth/verify-email/resend`, never called. |
| `verifyOtp` | `POST /auth/verify-email` | `challengeId`, `email`, `code` | `user`, `accessToken`, `refreshToken` | ready (#0018) | |
| `setPin` | `POST /user/transaction-pin` | `pin` (exactly 6 digits) | none; `GET /user/transaction-pin/status` gives `isSet` | ready (#0036, #0039, #0040) | |
| `verifyPin` | none | | | none | No PIN check endpoint. Only `POST /transfer` checks a PIN. Unlock must stay local. F6, d14 |
| `logout` | `POST /auth/logout` | `refreshToken` in the body | none | proven-with-gaps (#0234 to #0240) | E7 (empty body leaves refresh token alive; app must send it), d04 |
| `logoutEverywhere` | `POST /auth/logout-all` | `{}` | none | ready (#0243 to #0245) | |
| `requestPasswordReset` | `POST /auth/password-reset/request` | `email` | none (same answer for any email) | ready (#0206) | |
| `resetPassword` | `POST /auth/password-reset/verify`, then `/complete` | `email`, `code` (6 digits); then `resetToken`, `newPassword`, `confirmPassword` | `resetToken` | proven-with-gaps (#0207, #0208) | E12 (old access token keeps working), no draft yet |
| `changePassword` | `PATCH /auth/password` | `currentPassword`, `newPassword` (8+) | none | proven-with-gaps (#0196 to #0199) | E12 (all sessions survive), no draft yet |
| `changePin` | `PATCH /user/transaction-pin` | `currentPin`, `newPin` (6 digits each, different) | none | proven-with-gaps (#0192 to #0194) | E9 (wrong PIN is 409), no draft yet |
| `deleteAccount` | none | | | none | S4, d13 |
| `restoreSession` | `POST /auth/refresh`, then `GET /user/me` | `refreshToken` | new `accessToken` and `refreshToken` (replaced every time), user | proven-with-gaps (#0158, #0163) | E11 (any dead refresh token reads as "reuse detected"), no draft yet |

### UserRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `getProfile` | `GET /user/me` | token | `id`, `email`, `firstName`, `middleName`, `lastName`, `username`, `emailAlias`, `phoneNumber`, `country`, `hasOnboarded`, `emailTwoFactorEnabled`, `kycTier`, `kycStatus` | proven-with-gaps (#0019, #0183) | B5 (no account type; `accountType` has no source), S14 (no photo, no address), `kycStatus` reads `NOT_SUBMITTED` here and `PENDING` on `/kyc/draft`. d27, d34 |
| `updateProfile` | `PATCH /user/profile` | any of `firstName`, `middleName`, `lastName`, `username`, `phoneNumber` | none; re-read `/user/me` | proven-with-gaps (#0150, #0151, #0182 to #0191) | E13 (other fields silently dropped), S14, d10, d34 |
| `getKyc` | `GET /kyc/tier-1` (plus `GET /kyc/limits`) | token | `tier`, `canStart`, `canRetry`, `verification.status`, `referenceId` | ready (#0024, #0253, #0255, #0306) | |
| `startKyc` | `POST /kyc/tier-1/sessions` | `nin`, `consentGranted: true` | `referenceId`, `provider: DOJAH`, `status`, `widget {appId, publicKey, widgetId}` | blocked (#0173, #0254) | F7, T2, T3 (Dojah widget needs a camera), d15, d20 |
| `completeKyc` | `POST /kyc/tier-1/sessions/{referenceId}/completed` | path `referenceId` | `status: PROCESSING`; tier stays `NONE` until the provider confirms | blocked (#0305, #0306) | E19, T3, KYC tier 1 approval, d15 |
| `getNotificationPrefs` | none | | | none | S2, d13 (only `emailTwoFactorEnabled` exists) |
| `updateNotificationPrefs` | none (2FA toggle is `PATCH /user/security/two-factor` `{enabled, password}`, #0200) | | | none | S2, d13 |
| `getBeneficiaries` | `GET /china-payments/beneficiaries`; `GET /transfer/recipients` | none | China: `id`, `recipientType`, `firstName`, `lastName`, `accountIdType`, `recipientRelationship`. Transfer recipients: shape unproven (empty list only) | proven-with-gaps (#0088, #0223, #0078) | M3, d12. Only China beneficiaries are mapped. |
| `addBeneficiary` | `POST /china-payments/beneficiaries`; `POST /transfer/recipients` | China: `recipientType` (`ALIPAY`, `WECHATPAY`, `BANK_ACCOUNT`), `firstName`, `lastName`, plus `accountIdentifier` or bank fields. Transfer: body unknown | `id`, `recipientType` only (re-read the list) | proven-with-gaps (#0123, #0126 to #0131, #0222) | M3, d12, E18 (Idempotency-Key ignored, double create), d25 |
| `updateBeneficiary` | `PATCH /china-payments/beneficiaries/{id}` | full create body (full replace) | `id` | proven-with-gaps (#0224) | Full replace only, China only. M3. |
| `deleteBeneficiary` | `DELETE /china-payments/beneficiaries/{id}`; `DELETE /transfer/recipients/{recipientId}` | path id | `{ok: true}` | proven-with-gaps (#0227; transfer one is listed) | M3 for non-China recipients |

### WalletRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `getWallets` | `GET /account` (or `GET /account/dashboard-summary`) | token | Account item shape unproven (always empty so far) | blocked (#0021, #0022, #0027) | S6 (new user has no wallets), KYC tier 1, S5, S15, F4, d19, d32 |
| `getWallet` | `GET /account/balances`, `GET /account/{id}/balance-history` | `id` | unproven | blocked | KYC tier 1, d19 |
| `getTotalBalanceUsd` | `GET /account/portfolio-balance` | `currency` (`NGN`, `USD`, `CNY`) | `totalBalance` (string, 8 decimals) | proven-with-gaps (#0043 to #0045) | Server totals one currency at a time. Only zeros seen. |
| `requestAccount` | `POST /account/provision`; `POST /paystack/virtual-account` | `currency` (`NGN`, `USD`); naira account: `consent: true` | account details unproven | blocked (#0164 to #0169) | KYC tier 1 (`KYC_TIER_REQUIRED`), F9 (design asks for a BVN, server does not), S5 (no crypto, no network), S15 (no GBP or EUR), d19, d32, d15 |
| `checkForDeposit` | `GET /account/transactions` (poll); webhooks are server side | `currency`, `limit` | transaction item shape unproven | blocked | KYC tier 1, funded test account (T2) |
| `getQuote` | `GET /conversions/quote` | `from`, `to`, `amount` (>0) | `quoteId`, `toAmount`, `rate`, `feeAmount`, `totalAmount`, `expiresAt` | proven-with-gaps (#0071, #0073) | M1 (NGN to CNY and back only), M5 (30 min lock, design says 60 s), E5 (estimate and quote rates differ), d19, d35, d06 |
| `preview` | `POST /transfer/quote`; `POST /china-payments/quote` | Transfer: body unknown. China: `sourceAccountId`, `recipientAmountCny` | `quoteId`, fees, rate | blocked (#0104 to #0107, #0122, #0232) | M3, d12, KYC tier 1 (China quote needs a real account), E1 (`/transfer/fx-quote` always 500, d01) |
| `send` | `POST /transfer`; `POST /china-payments/execute` | Transfer: `quoteId`, `transactionPin`. China: `sourceAccountId`, `paymentPurpose`, `recipientAmountCny`, `recipientType` + type fields + 5 proof document fields | success shape unproven | blocked (#0116, #0124, #0132 to #0134) | KYC tier 1, M3, M7 (China execute has no PIN field), E6 (4 char PIN check), d12, d37, d07 |
| `transferByKey` | none (`GET /transfer/{transferId}` needs the server id) | | | none | E18, d25 (no proven idempotency key) |
| `convert` | `POST /conversions` | `quoteId`, `fromAccountId`, `toAccountId` (no PIN field) | success shape unproven | blocked (#0117 to #0119) | KYC tier 1, M1, M2 (app asks a PIN, server takes none), d19, d37 |
| `getRates` | `GET /transfer/rates`; `GET /conversions/rate`; `GET /china-payments/rate` | none (rate: `from`, `to`) | `from_currency`, `rate` (string), `timestamp`; 132 fiat pairs, all against USD | proven-with-gaps (#0031, #0066, #0089) | M6 (no region field, some rates six weeks old), d36. Slow (about 2 s). |

### TransactionRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `getTransactions` | `GET /account/transactions` | optional `cursor`, `limit`, `type`, `status`, `currency` | `{transactions[], nextCursor}`. Item shape unproven | proven-with-gaps (#0029, #0051 to #0061) | M4, E3 (500 on `TRANSFER`, `DEPOSIT`, unknown values), d03. App pages by offset, server by cursor. No date filter name. |
| `getRecent` | `GET /account/dashboard-summary` (`recentTransactions`) | none | `recentTransactions[]` | proven-with-gaps (#0027) | Item shape unproven (empty so far) |
| `getTransaction` | `GET /transfer/{transferId}`, `GET /conversions/{id}`, `GET /china-payments/{id}` | `id` | unproven | listed | No single transaction endpoint, so the app must know the kind. Detail frame in the design is unfinished. |
| `getNotifications` | none | | | none | S2, d13 |
| `markNotificationsRead` | none | | | none | S2, d13 |
| `unreadNotificationCount` | none | | | none | S2, d13 |
| `exportStatement` | none | | | none | S3, d13 |

### PayeeRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `resolve` | `POST /kora/banks/resolve` | `bank`, `account`, `currency: "NG"` (not `NGN`) | holder name (success shape unproven) | proven-with-gaps (#0135, #0136) | Nigeria only. E2 (`GET /kora/banks` 500, d02, so use `GET /transfer/institutions?country_iso_code=NG`). No lookup for Zolan users: S7, d26. |

### DeviceRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `list` | none | | | none | S1, d13 |
| `revoke` | none | | | none | S1, d13 |
| `revokeOthers` | none (`POST /auth/logout-all` ends every session, including this one) | | | none | S1, d13 |

### PermissionsRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `load` | none for the whole object. Build it on the phone from `GET /kyc/limits` and `GET /kyc/tier-1` | token | `tier`, `transactionsEnabled`, monthly and weekly limits | proven-with-gaps (#0023, #0095) | `disabledChannels` and per-action reasons have no source. E10 (only `KYC_TIER_REQUIRED` has a `code`), d08 |
| `reportSignals` | none | | | none | No device signal or risk report endpoint. Not in the Swagger paths. d13 |

### ConfigRepository

| Method | Real endpoint | Request fields the server wants | Response fields the app uses | Status | Blocked by |
|---|---|---|---|---|---|
| `load` | none (`GET /health` is outside `/api/v1` and has no config) | | `minSupportedVersion`, `disabledChannels`, `isConvertDisabled`, `isMaintenance`, `notice`, `updateUrl` | none | No draft yet. Needs a decision: a backend config endpoint or a remote config service. |

## 2. Endpoints the new design needs but the app has no repository method for

| Need (screen) | Real endpoint | Request fields the server wants | Response fields the app would use | Status | Blocked by |
|---|---|---|---|---|---|
| Account type picker (Onboarding) | none | | | none | B5, F10, d27 |
| Personal KYC questionnaire (Home KYC, 8 pages) | `POST /kyc/draft` (free `data` object, `currentStep`), `GET /kyc/draft` | `data`, `currentStep` | `draft`, `currentStep`, `kycStatus`, `rejectionReason` | proven-with-gaps (#0094, #0174) | S8, d30. No endpoint names the form fields. No submit call for the personal form. |
| KYC phone code | `POST /kyc/phone/otp`, `POST /kyc/phone/verify` | `phone` | `success` | proven-with-gaps (#0170, #0171) | E14, F8, d11 |
| BVN entry (NGN account request) | none | | | none | F9, d19 |
| Withdraw to bank (Withdraw, Add bank account, Select bank) | `POST /transfer/quote`, `POST /transfer` are the nearest. Bank list: `GET /transfer/institutions?country_iso_code=NG`, `GET /paystack/banks` | quote body unknown; `quoteId`, `transactionPin` | unproven | blocked | S11, M3, KYC tier 1, d31, d12 |
| Saved bank accounts (Account, Bank account) | none (maybe `/transfer/recipients`) | | | none | S11, M3, d31 |
| Stablecoin networks and balance choice | `GET /transfer/supported-currencies` lists crypto codes only | | | none | S5, d19 |
| GBP and EUR accounts | none | | | none | S15, d32 |
| Rewards and referrals | none | | | none | S12, d33 |
| Support (third party chat) | none | | | none | S13, d33. The design opens an outside Intercom page, so this may need no backend. |
| Kenya payout waitlist (Rates) | none | | | none | No gap id and no draft yet. Raise with d36 or d33. |
| Rates region tabs (Global, Africa, Asia) | `GET /transfer/rates`, `GET /transfer/supported-countries` | | | proven-with-gaps (#0031, #0034) | M6, d36 |
| Profile photo ("Choose Photo") | `POST /uploads/signature` (Cloudinary signature, folder `zolan/kyc`) | `{}` | `uploadUrl`, `fields` | proven-with-gaps (#0145) | S14, d34. Nothing stores a photo on the profile. |
| Residential address | `GET /locations/countries`, `GET /locations/countries/{iso}/states`, `GET /transfer/supported-countries-for-address` for pickers. Nothing to save it. | | countries, states | proven-with-gaps (#0079, #0102) | S14, d34 |
| Nationality and phone country pickers | `GET /locations/countries`, `GET /transfer/supported-countries` | | `iso_code`, `name`, `currency_code` | proven-with-gaps (#0034) | B4 (format of `country` unknown), d16 |
| Account verification list (tiers) | `GET /kyc/limits`, `GET /kyc/tier-1`, `GET /kyc/tier-2` | | tier, limits | ready (#0023, #0095) | |
| KYC tier 2 (address, proof of address) | `PUT /kyc/tier-2/draft`, `POST /kyc/tier-2/submit` | an address or proof of address (field names unproven) | | blocked (#0176, #0177) | F2, KYC tier 1 |
| KYB (Business details, owners, documents) | `/kyc/tier-3/*` or `POST /kyc/submit`, `GET /kyc/cac/lookup` | `/kyc/submit` wants about 25 fields (see ENDPOINTS.md) | | proven-with-gaps (#0097, #0175) | B6, F2, d29. No annual turnover or payouts per month field. |
| Invite a business owner to verify | `POST /kyc/tier-3/people/{personId}/invitations`, `GET /verification/tier-3/{token}` | | | listed | F2, d29 |
| Business team, roles, permissions | none | | | none | S9, d28 |
| Approve transfers (second person) | none | | | none | S10, d28 |
| China payment steps (details, recipient, invoice, review, submit, receipt) | `POST /china-payments`, `PATCH /china-payments/{id}/details`, `/recipient`, `POST /{id}/invoice`, `/review`, `/submit`, `GET /{id}/receipt` | unproven | | listed | F1, KYC tier 1 |
| China sender details | `GET`, `PUT /user/china-payout-sender` | `firstName`, `lastName`, `birthDate`, `nationality`, `idType` (`ID_CARD`, `PASSPORT`), `idNumber`... | the saved record | proven-with-gaps (#0099, #0144, #0217 to #0221) | E4, E8, d05. Server checks only `idType`. |
| Proof document upload (China execute) | `POST /uploads/signature`, then upload to the returned URL | | `url`, `publicId`, `originalFilename` | proven-with-gaps (#0145) | Upload itself not walked. |
| Find a Zolan user to pay | `GET /user/search?q=` | `q` | always `[]` | proven-with-gaps (#0100 to #0103, #0275 to #0278) | S7, d26 |
| Transaction receipt and detail | `GET /transfer/{id}`, `GET /china-payments/{id}/receipt` | | unproven | listed | Detail frame unfinished in the design. |
| Quick PIN or Face ID unlock | none (local, refresh token on the phone) | | | none | F6, d14 |
| Merchant API (74 paths) | `/merchant/*` | | | listed | F10, d27. Not used by any screen. |

## 3. Open backend issues

Note: KYC tier 1 (Dojah face check) blocks every money flow on staging and needs the backend developer. Options: approve the test user through `POST /internal/kyc/{id}/approve`, whitelist a test domain for the Dojah widget, or give us a staging admin account. (T2, T3, E19, F7, d15, d20)

Ordered by how many screens each one blocks.

| # | Problem | Gap id | Draft # | Screens blocked | Kind |
|---|---|---|---|---|---|
| 1 | Tier 1 cannot be completed without a camera and the Dojah widget. No tier means no wallets, no accounts, no money. | F7, T2, T3, E19, S6 | 15, 20 | Add money, every wallet, Convert, Withdraw, Payout (all corridors), Rates calculator send, transactions with data, Home balance | question |
| 2 | Bodies of `POST /transfer/quote` and `POST /transfer/recipients` are hidden behind "Invalid input" | M3 | 12 | Payout (all corridors except China), Withdraw, Beneficiaries, Who are you sending to | question |
| 3 | No withdraw to bank endpoint | S11 | 31 | Withdraw (9 steps), Bank account (Account) | missing endpoint |
| 4 | Wallets for USD, USDT, USDC, GBP, EUR do not exist. Server names only NGN, USD, CNY, and only NGN to CNY converts. | S5, S15, F4, M1 | 19, 32 | Wallet screens for 5 currencies, Convert, stablecoin Payout and Network pickers, Onboarding slide 5 | missing endpoint |
| 5 | Account type (Individual or Business) has no field. Merchant API unclear. | B5, F10 | 27 | Onboarding picker, Create Account (both), Home (Business), Account (Business), Login | question |
| 6 | Register wants every field, `businessName`, `referralSource`, `primaryInterests` and `country` before or around the email code. Personal design collects none of the extras. | B1, B2, B3, B4 | 16, 17, 18 | Create Account (Personal), Nationality step, Personal details | question |
| 7 | Login always emails a code, the design has no code screen. No PIN login on the server. | F3, F6 | 14 | Login, Welcome back passcode, Face ID | question |
| 8 | Personal KYC questionnaire has no named fields and no submit | S8 | 30 | Personal KYC (8 pages, 12 sheets) | missing endpoint |
| 9 | PIN is asked on Convert and China payout, but the server takes none there. `POST /transfer` checks 4 characters, PINs are 6. | M2, M7, E6 | 37, 07 | Convert PIN, Payout PIN, Withdraw | question |
| 10 | KYB: tier 3 or `/kyc/submit`, and fields with no home | B6, F2, F8 | 29 | Business details, owners, documents (Home Business) | question |
| 11 | Business team, roles, permissions and transfer approval | S9, S10 | 28 | Team, member, role, Approve transfers (Account Business) | missing endpoint |
| 12 | No endpoint for notifications list, unread count, preferences, trusted devices, statement export, delete account | S1, S2, S3, S4 | 13 | Notifications, Notification settings, Trusted devices, Account statement, Delete account | missing endpoint |
| 13 | Profile photo and residential address are not on the profile and cannot be saved | S14, E13 | 34, 10 | Personal details, Choose Photo | missing endpoint |
| 14 | Convert lock: design says 60 seconds, server gives 30 minutes. Estimate and quote rates differ by 3.4 percent. | M5, E5 | 35, 06 | Convert (crypto), Rates calculator | question |
| 15 | Rewards, referrals, support | S12, S13 | 33 | Rewards chip, Referral (3 frames), Support | missing endpoint |
| 16 | Transaction list: 500 on `type=TRANSFER`, `DEPOSIT` and unknown values, no date filter name, offset vs cursor, item shape unproven | M4, E3 | 03 | Transactions list, Filters sheet, Home recent, wallet lists | bug |
| 17 | Region tabs (Global, Africa, Asia) not in the API, rates up to six weeks old | M6 | 36 | Rates, Select their currency | question |
| 18 | `GET /user/search` always empty | S7 | 26 | Send to a Zolan user | question |
| 19 | `GET /transfer/fx-quote` always 500 | E1 | 01 | Payout amount step (fee preview) | bug |
| 20 | `GET /kora/banks` 500 | E2 | 02 | Bank pickers (workaround: `/transfer/institutions`) | bug |
| 21 | Most errors have no `code`. Errors are not always JSON (HTML 404, broken JSON gives 500). | E10, E17, D4, D5 | 08, 09, 22 | Every screen that maps an error | bug |
| 22 | Logout with an empty body keeps the refresh token. Any dead refresh token says "reuse detected". Password change and reset leave sessions alive. | E7, E11, E12 | 04 (E11, E12: none yet) | Logout, Security, Change Password, session restore | bug |
| 23 | `Idempotency-Key` ignored on create | E18 | 25 | Send, Add beneficiary, Convert (retry safety) | question |
| 24 | `PUT /user/china-payout-sender` saves empty and any text | E4, E8 | 05 | China payout sender form | bug |
| 25 | Profile PATCH silently drops fields | E13 | 10 | Personal details edit | bug |
| 26 | Phone OTP succeeds for an unreachable number. Register accepts a used phone. Login reveals whether an email exists. | E14, E15, E16 | 11, 23, 24 | KYC phone, Create Account, Login | bug |
| 27 | Wrong PIN gives 409, other wrong credentials 400 or 401 | E9 | none yet | Change PIN | bug |
| 28 | Request bodies and responses are wrong or empty in Swagger | D1, D2, D3, D6 | 21, 38 | All (integration speed) | docs |
| 29 | BVN: design asks for it, server does not take it on account request | F9 | none yet | Enter your BVN (NGN wallet) | question |
| 30 | App config (maintenance, minimum version, disabled channels) has no source | none | none yet | App start, Payout and Convert guards | missing endpoint |
| 31 | Kenya payout waitlist has no endpoint | none | none yet | Rates (Kenya screen) | missing endpoint |

Rows 27, 29, 30 and 31 and the E11, E12, E19 parts of rows 1 and 22 have no draft yet.

## 4. Integration readiness

Counts over the 53 repository methods (section 1):

| Status | Count |
|---|---|
| ready | 8 |
| proven-with-gaps | 21 |
| listed | 1 |
| blocked | 9 |
| none | 14 |

Section 2 adds 28 needs: 1 ready, 10 proven-with-gaps, 4 listed, 2 blocked, 11 none.

Order to wire repositories in when the go-ahead comes:

| Step | Wire | Blockers |
|---|---|---|
| 1 | Typed error mapping and the refresh-token rule (send `refreshToken` on logout) | E10, E7, E11 (match on wording until d08) |
| 2 | `SessionRepository`: login, code, refresh, logout, password reset, resend | F3 (add the code screen), E16 |
| 3 | `SessionRepository.signUp` and `markOnboarded` | B1, B2, B3, B4, B5. Needs the app to reorder steps or the backend to answer d17, d18, d16, d27. |
| 4 | `UserRepository.getProfile`, `updateProfile`, `setPin`, `changePin`, `changePassword` | E13, E12, S14 |
| 5 | `UserRepository.getKyc`, `startKyc`, `completeKyc` | Needs the dev for tier 1 (issue 1). Until then the app reads the tier and stops. |
| 6 | Reference data: rates, institutions, countries, states, banks | M6, E2 (use `/transfer/institutions`) |
| 7 | `WalletRepository` read side: wallets, balances, `requestAccount`, `PermissionsRepository` from `/kyc/limits` | Issue 1, issue 4, S6 |
| 8 | `TransactionRepository.getTransactions`, `getRecent` | Issue 1, M4, E3. Send only known filter values. |
| 9 | `WalletRepository.getQuote` and `convert` (NGN and CNY only) | Issue 1, M1, M2, M5, E5. Hide other pairs. |
| 10 | `PayeeRepository.resolve`, `preview`, `send`, beneficiaries | Issue 1, issue 2, M7, E18, E1 |
| 11 | Withdraw, notifications, devices, statement, delete account, config | Issues 3, 12, 30. Keep mocks. |

Steps 1 to 4 and 6 can start with no backend help. Steps 5 and 7 to 10 wait on issue 1. Step 11 waits on new endpoints.
