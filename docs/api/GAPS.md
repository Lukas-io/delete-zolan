# Backend gaps

This is the list of things the app needs from the backend that do not exist yet, plus what the walk of the live API found. It is written for the backend developer. The designer has a matching list in [../design/NEEDED.md](../design/NEEDED.md).

The app already runs on a mock that behaves the way the finished backend should. Every row in parts 1 and 2 describes a call, a field or a rule the mock stands in for. Wiring the real backend in later is a swap of the repositories named in the last column, not a rewrite of the screens.

How to read the ids:

- `S` rows are Personal (and shared) needs, `BZ` rows are Business needs. Both use the five columns below. Numbers are not consecutive and are never reused or renumbered, because the code points at them (`TODO(api): GAPS S66`). Find every reference with `grep -rn "TODO(api)" lib`.
- `B`, `F`, `M`, `E`, `T` and `D` rows (part 3) are findings from walking the API by hand: a mismatch with a screen (`B`), a backend feature with no screen (`F`), a screen that promises more than the server does (`M`), a server error (`E`), a test setup problem (`T`) or a docs problem (`D`). The "Proof" column holds the call number in `docs/api/log/`.
- "Documentation only" in the last column means no code comment names the row. It is still a real need.
- Rows with a "(merged with ...)" note absorbed a duplicate row.

## 1. Personal

### Auth and security

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S21 | Auth and security | Authenticator app two-factor. The app asks to start setup (secret and otpauth URI), verify a six digit code, and turn it off. No endpoint exists; the mock `UserRepository` stands in. The password and PIN policy (minimum length and rules) is served by the mock `SessionRepository` and should come from the server. | open, Figma: Account 2FA | Mock or app code: mock_session_repository, mock_user_repository |
| S55 | Auth and security | Turning authenticator two-factor off (Deactivate 2FA on the Two-factor screen). Only setup and confirm are known; the app asks the mock to disable it. | Account, 2FA | Mock or app code: mock_user_repository |
| S81 | Auth and security | Login with authenticator two-factor on: the login response telling the app a code is needed, and the call that checks the code and opens the session. Only the emailed code is known (F3). The mock returns a challenge from `SessionRepository.login` and checks the code in `verifyLoginCode`. | Login, two-factor code | Mock or app code: mock_session_repository |
| S73 | Auth and security | The PIN policy (length, rejected patterns) is served by the mock `SessionRepository.getPinPolicy` and the OTP code length with the OTP request response. The server serves neither. | Sign up, Change PIN, Forgot password | Mock or app code: mock_session_repository |
| S71 | Auth and security | Countries (name, dial code, flag, phone length and grouping) and the default country are served by the mock `ConfigRepository.getCountries`. They should come from the server. | Sign up, Business details, Team | Mock or app code: mock_config_repository |
| S72 | Auth and security | App timings (resend countdown, lock timeout, external link pause, verification poll interval) and upload rules (accepted file types, image width and quality) are served by the mock `ConfigRepository.load`. They should come from the server config. | Sign up, Lock, KYC, KYB | Mock or app code: mock_config |
| S93 | Auth and security | Sign in with Apple and sign in with Google. The sign in sheet has both buttons. No endpoint takes an Apple or Google identity token, says what happens to an email that already has a password account, or how a new social user gets a phone number, PIN and account type. | Sign in sheet, Sign up | Mock or app code: account_entry_sheet (buttons only, no mock behind them) |
| S94 | Auth and security | Machine readable error codes for every case the app branches on: session expired, session revoked, account suspended, PIN wrong, PIN locked, step up needed, rate limited (with retry after seconds), limit exceeded, new recipient and new device cooling off, device unverified or restricted, channel disabled, app update required, maintenance, quote expired, idempotency conflict, payee not found, account has balance, account has pending payments. Today only two errors carry a code (E10). The app also shows the server message text, so messages should be safe to show. | All flows | Mock or app code: mock_latency, mock_messages, zl_api_exception |
| S95 | Auth and security | Transaction PIN calls: set the PIN, verify a PIN, change the PIN (current and new). Wrong attempts should be counted on the server, and after the limit the server answers `PIN_LOCKED` and ends the session. The app counts attempts itself in the mock (limit 5). Policy is in S73. | Sign up, Change PIN, every PIN sheet, Lock screen | Mock or app code: mock_session_repository, mock_switches |
| S96 | Auth and security | Quick unlock choice (PIN login or password login) and biometric unlock are stored on the phone only (`ZlPinLogin`, `ZlBiometrics`). The app unlocks a stored session with the PIN and does not call the server (F6). The server needs to confirm this is acceptable: the refresh token on the phone is then protected by the PIN and biometrics only. If the choice should follow the user across devices, it needs a profile field. | Login, Account security, Lock screen | Mock or app code: zl_pin_login, zl_biometrics, zl_app_lock, zl_secure_store |
| S97 | Auth and security | Session life: restore a session from the stored refresh token and return the profile, rotate the refresh token, sign out this device and sign out everywhere. The mock answers expired, revoked and suspended on demand. See E7, E11 and E12 for what the server does today. | App start, Lock screen, Account security | Mock or app code: mock_session_repository, mock_latency, mock_switches, zl_session_hub |
| S98 | Auth and security | Device integrity report. The app sends a signal report (rooted or jailbroken, debugger, tampered app, emulator) after sign in. The server needs an endpoint that takes it, says what it does with it, and may answer by restricting money actions (`DEVICE_RESTRICTED`) or ending the session. A new device should be marked unverified for a cooling off period, which the preview notices carry. | Sign in, Send, Convert, Withdraw | Mock or app code: mock_permissions_repository, mock_switches, zl_device_signals |
| S99 | Auth and security | Money permissions per action (send, convert, add money, create account, withdraw, add beneficiary, add bank account, export statement, withdraw crypto): allowed or denied, the reason (`KYC_TIER_REQUIRED`, `CHANNEL_DISABLED`, `DEVICE_RESTRICTED`, `UPGRADE_REQUIRED`) and when the answer expires. The mock decides this from the KYC tier and switches; the server only refuses at call time with 403 `KYC_TIER_REQUIRED`. The PIN rule per action is S70. | Home, Send, Convert, Withdraw, Add money | Mock or app code: mock_permissions_repository |
| S100 | Auth and security | Remote app config: minimum supported app version and store link (force update), maintenance flag, a notice banner, convert switched off, and payment channels switched off (bank, Alipay, WeChat, crypto). The app reads it at start and every five minutes. Timings and upload rules are S72, support links S92, countries S71. | App start, Home, Convert, Send | Mock or app code: mock_config_repository, mock_config, mock_switches, zl_remote_config |
| S107 | Auth and security | Login by phone number. The login screen accepts a phone number as well as an email, but the server login takes an email only. Either the server takes a phone number here or the screen should drop the option. | Login | Mock or app code: mock_session_repository |

### KYC

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S8 | KYC | Personal KYC form: Employment Status, Monthly Income, Source of Funds and Documents, Source of Wealth, Years Earning, Intended Use, Expected Monthly Volume, Average Amount, Frequency, Who Are You Transacting For, Usual Recipients, Primary Transfer Purpose. No endpoint names any of these fields. `POST /kyc/draft` takes a free `data` object and could hold them. | question (#0174, #0175), Figma: Home 3793 to 3799 (draft 30) | Mock or app code: mock_kyc_forms |
| S18 | KYC | Level 2 Proof of Address (country, house number, street, city, state, postal code, proof type and a PDF, JPEG or PNG upload). No endpoint takes the address or the file. | question, Figma: Home KYC Level 2 | Mock or app code: mock_kyc |
| S19 | KYC | KYC levels 2 and 3 and the review result. Only tier 1 has sessions. Nothing says how a level moves to in review, approved or rejected, whether a rejection carries a reason, or how a rejected level is retried. | question, Figma: Home KYC Level 1 to 3 | Mock or app code: mock_kyc |
| S20 | KYC | KYC forms are served by the app today (page order, fields, option lists, which pages depend on the document type). They should come from the server so levels and options can change without an app release. | question | Mock or app code: mock_kyc_forms |
| S74 | KYC | KYC capability flags (can move money, verification complete, show the verify card) come with the mock KYC state and the signed in user. The server only returns the tier and status. | Home, Account verification | Mock or app code: mock_kyc |

### Wallets and Home

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S5 | Wallets and Home | USDT and USDC wallets. The server only names NGN, USD and CNY. The new design adds more: a "Stablecoin" group in "Select their currency", a "Network" and "Select Network" step, a "Select balance" choice of Cash or Stablecoin on Payout, and "Send and receive Stablecoins" on Onboarding. `GET /transfer/supported-currencies` lists crypto codes (#0033) but no network, balance or stablecoin payout call exists. | question (#0028, #0032, #0033), Figma: Payout 3833 | Mock or app code: mock_currencies, mock_crypto_networks |
| S6 | Wallets and Home | Wallets for a brand new user. The app shows wallets straight away; the server gives a new user none. | open (#0021, #0022) | Mock or app code: wallet |
| S35 | Wallets and Home | Stablecoin deposit info (Home, wallets, 2026-12-08). The Add USDT and Add USDC screen needs the supported networks (Solana, Polygon, Ethereum, Base, Sui, BNB Smart Chain), the deposit address of the chosen network, the minimum deposit, the fee, the rate and the expected duration. No endpoint serves any of it. The app asks `getDepositInfo(currency, network)` and the mock answers. | open, Figma: Home 3942 | Mock or app code: mock_wallet_repository, mock_crypto_networks, mock_wallet_policy |
| S36 | Wallets and Home | Account request terms. The request sheet needs the account types per currency (USD: ACH, Wire transfer), the maintenance fee, the transaction fee range, and whether a currency is available or "Coming soon". The app asks `getAccountTerms()`. | open, Figma: Home 3942 | Mock or app code: mock_wallet_repository, mock_wallet_policy |
| S37 | Wallets and Home | First deposit free. The Home sheet "The first deposit is free" needs the server to say whether the user still has the offer. The app asks `isFirstDepositFree()`. | open, Figma: Home 3995 | Mock or app code: mock_wallet_repository |
| S66 | Wallets and Home | Served wallet currency list: code, names, symbol, decimals, stablecoin flag, default convert target and funding currency. The app reads `WalletRepository.getCurrencies` at start. | open, Wallets | Mock or app code: mock_wallet_repository |
| S15 | Wallets and Home | GBP and EUR account requests (Request for GBP account, Request for EUR account, account details). Every currency list in the API names NGN, USD and CNY only. | question (#0042, #0063), Figma: Home 3600, 3597 (draft 32) | Mock or app code: mock_account_details_builder |
| S90 | Wallets and Home | The promo banner autoplay interval is served by the mock config timings (`bannerAutoplay`). The server serves no such setting. | Home banner | Mock or app code: mock_config |
| S38 | Wallets and Home | Transaction filter options (currencies and types the filter sheet offers). The app asks `getFilterOptions()`. | open, Figma: Home 3478 | Mock or app code: mock_transaction_repository |
| S11 | Wallets and Home | Withdraw to a bank account (Withdraw, Select bank account, Add your bank account, "Transfer successful! You have withdrawn"). No endpoint named withdraw. The nearest are `POST /transfer/quote` and `POST /transfer`, whose bodies are unknown (see M3). | question, Figma: Home 3752, 3753 (draft 31) | Mock or app code: mock_wallet_repository |
| S39 | Wallets and Home | Withdraw terms: arrival time and fee for a withdrawal to a bank account (the amount screen draws "Arrives In 1-2 business days"). The app asks `getWithdrawTerms(currency)`. | open, Figma: Home 3753 | Mock or app code: mock_wallet_repository |
| S65 | Wallets and Home | Saved bank accounts must carry the profile holder name ("any other account will be flagged"). Nothing says how a mismatch is reported, refused or flagged, so the app shows the looked up name and does not compare it. | question, Figma: Withdraw Add your bank account | Mock or app code: mock_payee_repository, mock_bank_account_repository |
| S23 | Wallets and Home | Account name lookup for a bank account (number and bank to holder name) before saving. No endpoint serves either; the mock serves the reasons and the name lookup (`BankAccountRepository.resolveName`). | question, Figma: Account Bank account | Mock or app code: mock_bank_account_repository |
| S91 | Wallets and Home | Adding a bank account asks for the transaction PIN when the permissions response says `requiresPin` for a new `addBankAccount` action, and the save call carries the PIN. No endpoint saves a bank account or checks a PIN for it. | Add bank account | Mock or app code: mock_bank_account_repository |
| S67 | Wallets and Home | Money checks on the server: a conversion quote and a payment preview carry `isSufficient`, the withdraw terms answer it for an amount, and a preview carries the proof methods and the decimals of the payout currency. | open, Convert, Withdraw, Send | Mock or app code: mock_wallet_repository |
| S70 | Wallets and Home | Per action rule whether a PIN is needed (`requiresPin` on each guarded action of the permissions response). | open, Convert, Withdraw, Send | Mock or app code: mock_permissions_repository |
| S101 | Wallets and Home | Safe send and convert. Both take an idempotency key. If the call times out after the server committed, the app asks for the result by key (a lookup by idempotency key must exist). The same key with a different body answers `IDEMPOTENCY_CONFLICT`. E18 shows the key is ignored today. A preview and a quote must carry an expiry, and a preview carries notices (first payment to this person, new recipient cooling off, new device cooling off). | Send, Convert | Mock or app code: mock_wallet_repository, mock_wallet_journal |
| S102 | Wallets and Home | Deposits arrive by webhook from the bank or chain, and the app only reads the result. It needs the new transaction and the new balance after a deposit, and ideally a push (S16) when it lands. The app polls for a deposit after the user taps "I have paid". The mock credits a wallet after a delay; the Debug screen can trigger one. | Add money, Home | Mock or app code: mock_wallet_repository, mock_ledger, debug_controller |
| S103 | Wallets and Home | Dollar value per wallet and the total portfolio value on Home. The server sends no dollar value, so the app asks `getTotalBalanceUsd()` and the mock converts with its own rate table. | Home | Mock or app code: mock_wallet_repository, mock_rates |
| S104 | Wallets and Home | Saved bank accounts for withdrawals: list, add, delete, and the list of supported banks per country. `GET /transfer/recipients` is the nearest list, `GET /kora/banks` answers 500 (E2) and `GET /transfer/institutions` serves the banks. See S23 for the name lookup and S91 for the PIN on add. | Withdraw, Account bank accounts | Mock or app code: mock_bank_account_repository |

### Send

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S17 | Send | Send corridor catalog (added 2026-12-08). The app asks for the payment types, the currency groups, the required recipient fields per corridor and recipient type, bank, account type, network, country and state lists, fees and limits. No endpoint names them; the mock `PaymentCatalogRepository` stands in. | open, Figma: Send 3833:112604 | Mock or app code: mock_payment_catalog_repository, mock_payment_catalog |
| S30 | Send | Alipay and WeChat QR code decoding. Upload QR Code on the recipient form needs an endpoint (or the app decodes locally) that returns the account id and holder name. The mock returns a sample. | open, Figma: Send 3833:113561 | Mock or app code: mock_payee_repository |
| S68 | Send | Served payment corridor rules: account number length and pattern per payout currency, wallet id pattern, crypto network list with label and address pattern. The mock serves them from the payment catalog. | open, Send recipient details | Mock or app code: mock_payment_catalog_repository |
| S7 | Send | `GET /user/search` always returns an empty list: by exact username, by email, by the `@zolan.com` alias, and by first name. Which field it matches, and which users it can find, is unknown. Needed to send to another Zolan user. | question (#0275 to #0278) | Mock or app code: none (the app has no Zolan user search) |
| S105 | Send | Saved recipients (beneficiaries): list by channel, add, edit, delete, with the fields each channel needs. No endpoint saves a recipient for later; `POST /china-payments/beneficiaries` is the nearest and covers China only (E18). | Send, Recipients | Mock or app code: mock_user_repository, mock_payees |
| S106 | Send | Recipient name check before paying. For a bank account, wallet id, Alipay or WeChat id the app asks the server for the registered holder name and whether it matches the name the user typed (`resolve`). If the name cannot be found the answer is `PAYEE_UNRESOLVED`. S23 covers saved bank accounts only. | Send recipient details, Review | Mock or app code: mock_payee_repository, mock_payees |

### Convert and rates

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S60 | Convert and rates | Rates quote: fee schedule per pay currency (percent and flat) and a live flag per corridor, so the app knows which payouts are open. `/transfer/rates` has neither. The mock serves both from `RatesRepository`. | open, Figma: Rates 3430:6095 | Mock or app code: mock_rates, mock_rates_repository |
| S61 | Convert and rates | Payout methods a currency can receive in the Rates calculator (Bank transfer, Alipay, WeChat Pay). The app asks `getPayoutOptions(currency)`. | open, Figma: Rates 3430:6095 | Mock or app code: mock_rates |
| S62 | Convert and rates | Corridor waitlist: join with "Notify me when it's live", read whether the user already joined, and optionally what they would send (the copy asks, no field is drawn). No endpoint. | open, Figma: Rates 3430:6095 | Mock or app code: mock_rates_repository |
| S69 | Convert and rates | Rates quote with fee, net amount and converted amount for either side, and the Rates defaults (default pay currency, recent currencies and their limit). The mock rate table (`MockRates`) stands in for the rates the server sends with every quote and preview. | open, Rates calculator | Mock or app code: mock_rates_repository, mock_rates |

### Account

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S14 | Account | Profile photo ("Choose Photo") and residential address on the profile. `/user/me` has neither, and `PATCH /user/profile` only edits names, username and phone. | question (#0183, #0184 to #0188), Figma: Account (draft 34) | Mock or app code: mock_user_repository, photo_sheet |
| S80 | Account | Changing the residential address after proof of address (KYC level 2) is verified: whether the server sends level 2 back to in review, and how it returns the new KYC state with the address response. The mock decides in `MockKyc.reopenAddressReview` and returns the state with the saved address. | Account, Personal details, Account verification | Mock or app code: mock_user_repository |
| S22 | Account | Notification channels (Email, Both SMS and Email with monthly charge, SMS) with masked contact details and an on/off toggle each. No endpoint lists or changes them. | open, Figma: Account Notification | Mock or app code: mock_user_repository |
| S4 | Account | Delete account. The new design now has the screen (Account(Personal) and Account(Business): "Delete account?"). Still no endpoint. The delete account reason list is not served either. The server may refuse with `ACCOUNT_HAS_BALANCE` or `ACCOUNT_HAS_PENDING` when money or payments are open, and the delete call carries the transaction PIN. | question | Mock or app code: mock_session_repository |
| S1 | Account | Trusted devices (list, revoke) | question | Mock or app code: none (moved to the off-design/trusted-devices branch) |
| S3 | Account | Statement export The app asks `exportStatement(from, to)` and expects a PDF file back for a date range (the mock writes a stub PDF). | question | Mock or app code: mock_transaction_repository, mock_permissions_repository |
| S12 | Account | Rewards and referrals ("Rewards", "REFERRED SIGNUPS", "Invite your friends"). No referral code, link or list in the spec. | open, Figma: Home (draft 33) | Mock or app code: mock_referral_repository, mock_referrals |
| S13 | Account | Support screen. Nothing in the spec. | open, Figma: Home 3657 (draft 33) | Mock or app code: zl_support |
| S92 | Account | Support contact links (phone, email, WhatsApp, Facebook, Instagram, X) are served by the mock `ConfigRepository.load` in `AppConfig.support`. They are business config and should come from the server config. | Account, Support | Mock or app code: mock_config |
| S108 | Account | Universal links and app links. The app has no incoming link handling today. Referral links are built as `https://usezolan.com/invite/<code>` and only shared out (S12). If the link should open the app, or carry the code through install, the backend domain needs the iOS `apple-app-site-association` file (`applinks`) and the Android `assetlinks.json` (`delegate_permission/common.handle_all_urls`), and the app needs the matching Associated Domains and intent filters. Emails and texts carry codes, not links, so nothing else needs one. | Rewards, Invite | Mock or app code: mock_referrals, mock_referral_repository |
| S109 | Account | Password saving and autofill. iOS only offers to save and fill a password for the app when the backend domain lists the app: serve `https://<domain>/.well-known/apple-app-site-association` with a `webcredentials` entry for `<team id>.com.zolan` (and `com.zolan.staging`), and the app adds the Associated Domains entitlement `webcredentials:<domain>`. Android needs `https://<domain>/.well-known/assetlinks.json` with the relation `delegate_permission/common.get_login_creds` for package `com.zolan` (and `com.zolan.staging`) and the release signing SHA-256. The domain is not decided: `usezolan.com` is used for links and terms, `zolan.com` for support email. The app already marks its fields with autofill hints. | Login, Sign up, Change password, Forgot password | Mock or app code: none (platform setup; entitlements in ios/Runner/Runner.entitlements and ios/Runner/RunnerRelease.entitlements hold only push today) |

### Notifications

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| S2 | Notifications | Notifications list and unread count The app reads the list, marks all as read, and shows the unread count on Home. | question | Mock or app code: mock_transaction_repository |
| S16 | Notifications | Push notifications (added 2026-12-08). The app registers with Firebase Cloud Messaging after sign in and unregisters on sign out. The server needs: an endpoint to save and remove the Firebase installation id (FID) per user and device, sending by FID with the FCM HTTP v1 API, and a payload field that says which screen a tap opens (a transaction id, KYC, and so on). Until then a tap opens the notifications list. | question | Mock or app code: zl_push |
| S40 | Notifications | Notification tabs (For you, General) and referral rewards (maximum reward in the hero title, referral history with the reward per signup). S2 and S12 cover the lists, neither says which tab a notification belongs to. | open, Figma: Home 3964, 3818 | Mock or app code: mock_transaction_repository, mock_referral_repository |

## 2. Business

### KYB

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| BZ1 | KYB | No endpoints for the business profile, business address, owners and directors, or the KYB status and submit. The mock serves them from `BusinessRepository`. | Business onboarding, Business information | Mock or app code: mock_business_repository |
| BZ2 | KYB | No endpoint serves the option lists (company type, industry, annual turnover, primary source of income, monthly transaction volume, payouts per month, proof of address type, ID document type, gender, document slots). The mock serves them from `BusinessRepository.getOptions`. | Business onboarding sheets | Mock or app code: mock_business_repository |
| BZ3 | KYB | No upload endpoint for business documents (CAC, Memorandum and Articles, Operating License, Board Resolution, proof of address, owner ID). | Upload business document | Mock or app code: mock_business_repository |
| BZ5 | KYB | Nothing tells the app when KYB is verified and the NGN bank account is created (push or status). The mock flips the state after a delay. | Verification completed | Mock or app code: zl_verification_watcher, mock_kyb_verifier |
| BZ10 | KYB | KYB review: no endpoint returns the review outcome (rejection reason, which step to fix) or the estimated time. The mock only goes from in review to verified. | Account verification | Mock or app code: mock_kyb_verifier, mock_business_repository |
| BZ35 | KYB | Changing a single business field from Account (Industry on Business details) without resubmitting the whole profile, and editing the business address after KYB is verified. The mock only allows it while KYB is open. | Account, Business details | Mock or app code: mock_business_repository |
| BZ50 | KYB | No documented field error shape or rules for the Business forms (registration number, phone, website, postal code, owner ownership percent, team member name, phone and email). The mock returns `errors: [{field, message}]` from `MockBusinessRules` and the app shows each message under its field. | Business information, Business address, Team, Add team member | Mock or app code: mock_business_rules |
| S75 | KYB | Business owner rules (minimum and maximum age, ownership bounds) are served by the mock `BusinessOptions.ownerRules`. They should come from the server. | Business KYB owners | Mock or app code: mock_business_catalog |

### Team

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| BZ4 | Team | No team endpoints: list, add, edit, block, unblock, remove, and the role list with what each role may do. The mock serves them from `TeamRepository`. The member list, add, edit and role "Admin" are drawn, with permissions View account balance, View transactions, Initiate transfers, Approve transfers, Add recipients, Manage team members and Assign roles. `/kyc/tier-3/people` is for KYB owners, not app users. | Account (Business) Team (merged with S9) | Mock or app code: mock_team_repository |
| BZ7 | Team | Role permissions are not enforced or exposed on the signed in user, so the app cannot hide actions a role may not do. | Team roles | Mock or app code: mock_business_catalog, mock_team_repository |
| S10 | Team | "Approve transfers": a second person approves a payout. `POST /transfer` and `POST /china-payments/execute` have no approval step. | open, Figma: Account(Business) (draft 28) | Mock or app code: none (the app has no approval step) |

### Business account

| Id | Area | What the app needs | Why (screen or flow it blocks) | Current mock behaviour |
|---|---|---|---|---|
| BZ20 | Business account | The Home greeting needs the business name and the verify card needs the KYB status on the signed in user; today Home reads the name from the business profile and the status from the KYC tier the mock sets on approval. | Business Home | Mock or app code: home_controller |
| BZ40 | Business account | Business wallets and Send use the Personal endpoints and the app cannot tell a Business wallet list or transaction history from a Personal one (no account scope on the requests, see BZ20). The mock seeds the Business persona with empty fiat balances and no history. | Business wallets, Transactions | Mock or app code: mock_account_store, mock_ledger_seed, mock_ledger |
| BZ30 | Business account | No endpoint serves the Business sign up option lists ("What do you want to do on Zolan?", "How did you hear about Zolan?") and the Business details step (business name, middle name, interest, referral source) has no register field except `businessName` and `referralSource` (B1, B3). The mock serves the lists from `SessionRepository.getBusinessSignupOptions` and saves the details into the business profile. | Create Account (Business) Business details | Mock or app code: mock_session_repository |
| BZ31 | Business account | Password rules differ by account type in the design (Business: 8 characters, a number, a letter, a symbol; Personal: 8 characters, uppercase, lowercase, number, special). The server serves no rules (S21) and does not know the account type at register (B5). | Create Account (Business) Create password | Mock or app code: mock_session_repository, zl_password_policy |

## 3. Findings from walking the API

Reference material for the backend developer. These were found by calling the staging API as a persona; each carries the call number as proof.

### Registration, onboarding and KYB (app asks for something the backend does not collect)

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| B1 | Sign up | Register requires a non-empty `businessName`. The new design's Create Account (Business) now has a "Business details" step, so Business is covered. Create Account (Personal) still has no business name field. | #0013, #0014, Figma: Create Account(Business) | open (Individual only) |
| B2 | Sign up | Register takes everything in one call (email, names, phone, password) and only then emails a code. The app asks for the email, checks the code, then collects details and password. The step order in the app has to change, or the server needs an email-only first step. | #0017, #0018 | open |
| B3 | Onboarding | Onboarding requires `referralSource` (free text) and at least one `primaryInterests` value from a fixed list of seven. The new design's Create Account (Business) has both ("What do you want to do on Zolan?", "How did you hear about Zolan?"). Create Account (Personal) still has neither. The design's option labels are not in the export, so the match with the seven values is unchecked. | #0035, #0037, Figma: Create Account(Business) | open (Individual only) |
| B4 | Onboarding | Onboarding requires `country`. The app has a nationality step, but the server accepts any text here (both `"Nigeria"` and `"NG"` passed validation, and it stores the value as sent), so the expected format is unknown. | #0037, #0038, #0041 | question |
| B5 | Sign up | The new design asks for the account type first (Onboarding: "Individual" or "Business Account"). Register and onboarding have no account type field, and `/user/me` shows only `roles: ["USER"]`. How the server tells Individual from Business is unknown. The same email cannot register twice, so one email cannot be both. The Business sign up now collects the business name, but the profile still has no account type field. | #0013, #0183, #0262, Figma: Onboarding | question (draft 27) |
| B6 | KYB | KYB: the design collects Company Type, Industry, Annual Turnover, Primary Source of Income, monthly volume, expected payouts per month, address and one document. `POST /kyc/submit` asks for more (trading name, RC number, TIN, business description, business email, three document files, PEP and terms declarations, phone verified) and has no annual turnover or payouts per month field. Whether KYB uses `/kyc/submit` or `/kyc/tier-3/*` is also unknown. | #0175, Figma: Home(Business) | question (draft 29) |

### Backend features with no screen

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| F1 | Send | China payments (quote, review, invoice upload, receipt): the app has a send flow, but not these steps. The rebuilt Payout design has Review and PIN screens only. The spec's China flow also has create, details, recipient, invoice, submit and receipt calls with no screen. | none | open |
| F2 | KYC | KYC tiers 2 and 3 (business documents, directors, invitations). The design now has KYB (business information, address, document, "Who owns or controls this business?"), which maps closest to `/kyc/tier-3/*`. Still no screen for tier 2 (address and proof of address) or for inviting an owner to verify (`/kyc/tier-3/people/{personId}/invitations`, `/verification/tier-3/{token}`). See B6. | none | open (Figma: Home(Business)) |
| F3 | Login | Email code on login. Login always answers `requiresTwoFactor: true` and emails a sign-in code; only the code step signs the user in. The app goes from password straight in, with no code screen. The new design's Login section still has none. | none | open (#0156, #0157, Figma: Login) |
| F4 | Wallets | CNY as a third wallet currency | none | open (#0027) |
| F5 | Profile | A server made username and `@zolan.com` email alias on every profile | none | open (#0019) |
| F6 | Login | The server has no login by PIN. The app's quick PIN login would have to unlock a session stored on the phone (using the refresh token), not log in with the PIN. The new design adds more "Welcome Back" passcode screens with Face ID. | none | open (#0006, #0158, Figma: Login) |
| F7 | KYC | Identity verification runs through Dojah (the design now has the screen "Takes the user to the third party KYC"). Starting tier 1 needs the user's NIN and a consent tick, and returns a Dojah `appId`, `widgetId`, `publicKey` and a `referenceId`. The phone must open Dojah's widget with those, then call a "completed" endpoint. The app has a verification entry point but no NIN field, no consent step and no Dojah widget. | none | open (#0173, #0254, #0255) |
| F8 | KYC | KYC also has a phone code step (`POST /kyc/phone/otp`, `/kyc/phone/verify`) and a long business form (`POST /kyc/submit`: registered name, trading name, RC number, TIN and more). No screens for either. | none | open (#0170, #0171, #0175) |
| F9 | Wallets | Requesting a naira account needs `consent: true` and tier 1. The app asks for a BVN on that screen; the server does not take one there. Design v3 (2026-12-01) removed "Enter your BVN", so the design now matches the server. | none | resolved in design v3 (#0166, #0168, Figma: Home) (draft 43 withdrawn) |
| F10 | Business | The `/merchant/*` API (74 paths: merchant sign-in, dashboard, API keys, embeddable widget with its own customers) has no screen in the design. It looks like a separate B2B product, not the Business account (see DESIGN-MAP.md). Whether registering as Business creates a merchant is unknown. | none | question (draft 27) |

### Screens that promise more than the backend does

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| M1 | Convert | Convert: the app converts between any wallets. The server only converts NGN to CNY and CNY to NGN; every USD pair is refused. | #0064 to #0069 | open |
| M2 | Convert | Convert asks for the transaction PIN in the app. The server's convert call takes no PIN. | #0117 to #0119 | question (draft 37) |
| M3 | Send | Send: the server's transfer quote and recipient bodies could not be worked out from its errors (it only says "Invalid input"). The send flow cannot be mapped without the backend's field list. The rebuilt Payout design adds a full recipient form (Recipient country, Recipient type, Payment type, Bank name, Account Type Savings or Checking) with no matching known field. | #0105 to #0115, Figma: Payout 3833 | question |
| M4 | Transactions | The transaction list filter fails on the server for some types: `type=TRANSFER` and `type=DEPOSIT` return a 500 error. The design's "Filters" sheet has Currency, Type and Date: a junk currency is ignored and no date parameter name is known (`dateFrom` and `startDate` were ignored). | #0052, #0059, #0061, #0056, Figma: Home 3478 | question |
| M5 | Convert | Convert shows a "60 second timer" on the rate. `GET /conversions/quote` gives an `expiresAt` 30 minutes out (call at 07:27:40Z, expires 07:57:40Z). The app would count 60 seconds itself and fetch a new quote, or the server needs a shorter life. Design v3 (2026-12-01) removed the timer, so the server expiry stands. | #0073, Figma: Home 3704 | resolved in design v3 (draft 35 withdrawn) |
| M6 | Rates | Rates and "Select their currency" have Global, Africa and Asia tabs. `/transfer/rates` and `/transfer/supported-countries` have no region field, and the rates are all against USD, some six weeks old. | #0031, #0034, Figma: Rates | open (draft 36) |
| M7 | Send | Payout asks for the transaction PIN. `POST /china-payments/execute` lists no PIN field (only `POST /transfer` does). | #0116, #0124, #0132 to #0134, Figma: Payout | question (draft 37) |

### Server errors

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| E1 | Rates | `GET /transfer/fx-quote` always returns a 500 error | #0076, #0081 to #0085 | none |
| E2 | Banks | `GET /kora/banks` returns a 500 error | #0090 | none |
| E3 | Transactions | `GET /account/transactions` returns a 500 error for an unknown `type` or `status`, instead of a validation error | #0054, #0055 | none |
| E4 | Send | `PUT /user/china-payout-sender` accepts an empty body and saves a row of empty values | #0144 | none |
| E5 | Convert | Estimate and quote disagree on the NGN to CNY rate (0.00449741 against 0.00465441) | #0072, #0073 | none |
| E6 | Send | `POST /transfer` only checks the PIN for 4 or more characters, while the PIN itself must be exactly 6 digits | #0120, #0141 | none |
| E7 | Auth | `POST /auth/logout` with an empty body signs out the access token but leaves the refresh token working, so the session can be brought back. Sending the refresh token in the body ends both. | #0234 to #0240 | none |
| E8 | Send | `PUT /user/china-payout-sender` accepts any text in almost every field (a date as `12/04/1990`, a country as `NGA`, an empty postcode). Only `idType` is checked. | #0220 | none |
| E9 | Account | A wrong current PIN returns `409`, where every other wrong-credential answer is `401` or `400` | #0192 (draft 39) | none |
| E10 | Errors | Only two errors carry a machine-readable `code` (`KYC_TIER_REQUIRED` and `EMAIL_ALREADY_EXISTS`). Every other error has only a sentence, so the app would have to match on wording. | #0168, #0262 | none |
| E11 | Auth | Any dead refresh token answers "Token reuse detected. All sessions have been revoked.", even after a normal logout. The app cannot tell a real reuse alarm from an ordinary signed-out token. | #0240, #0245 (draft 40) | none |
| E12 | Auth | A password change keeps every existing session alive (old access and refresh tokens still work). A password reset revokes the refresh token but the access token keeps working until it expires. | #0198, #0199, #0210 (draft 41) | none |
| E13 | Account | `PATCH /user/profile` silently ignores `dateOfBirth`, `businessName`, `country` and `email` and answers "No fields provided", so the app cannot tell which fields are editable | #0184 to #0188 | none |
| E14 | KYC | `POST /kyc/phone/otp` answered success for a toll-free number that cannot receive texts | #0171 | none |
| E15 | Sign up | Register accepts a phone number that a verified account already uses (a new email with that phone returns 201). A repeated email is refused. So phone is not unique while email is. | #0264, #0262 | none |
| E16 | Auth | Login tells a caller whether an email has an account: an unknown email is `404 "No account found with this email."`, a known email with a wrong password is `401 "Password is incorrect."`. Password reset is careful and gives one neutral answer. Register also reveals it (`409 EMAIL_ALREADY_EXISTS`). | #0260, #0155, #0261 | none |
| E17 | Errors | A body that is not valid JSON (cut off half way) returns `500 Internal server error`, not a `400`. A JSON list where an object is expected does return a proper `400`. | #0287, #0288 | none |
| E18 | Send | The `Idempotency-Key` header is ignored on create: the same `POST /china-payments/beneficiaries` body sent twice with the same key made two rows. A retry on a weak connection could act twice. | #0297, #0298 | none |
| E19 | KYC | Tier 1 `.../completed` trusts the caller that the Dojah widget finished: with the owner's go-ahead, calling it on a session that never ran the widget returned `200`, recorded `providerStatus: "WidgetCompleted"` and moved the session to `PROCESSING`. The tier was **not** granted (stayed `NONE`), so the call alone does not pass KYC, and `canRetry` stayed true. Open: whether a backend job then polls Dojah and, in test mode, flips `PROCESSING` to verified. | #0305, #0306, #0309 (draft 42) | none |

### Test setup problems

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| T1 | Testing | The persona's phone cannot receive texts. Any step that texts a code needs a real number. | none | open |
| T2 | Testing | Identity checks on staging run in Dojah's test mode (the widget key starts with `test_pk_`), not against the real registry. Whether money providers are also in test mode, and how to fund a test account, is still unknown. | none | question (#0254) |
| T3 | Testing | The Dojah widget needs a camera, so the face step cannot be done from the terminal. A person has to complete it, or the backend approves the test user from the admin side. | none | open (#0254) |

### Docs problems

| Id | Area | Finding | Proof | Status |
|---|---|---|---|---|
| D1 | Swagger | Swagger shows every response as `data: {}` and request bodies as loose examples | api-docs.json | none |
| D2 | Swagger | Swagger marks public calls like register as needing a token; they do not | #0005 | none |
| D3 | Swagger | No plain login endpoint is named; `/auth/verify` is the login | #0006 | none |
| D4 | Swagger | Unknown routes return HTML instead of the JSON error shape | #0004 | none |
| D5 | Swagger | Swagger says errors carry `code` and `details`; real validation errors carry `errors: [{ field, message }]` and no code | #0005 | none |
| D6 | Swagger | Swagger's request examples are generic placeholders and contradict real bodies. The example for `POST /kyc/tier-1/sessions` shows `firstName`, `lastName`, `dateOfBirth` and `address`, but the server wants `nin` and `consentGranted`. The example for `POST /kyc/phone/otp` shows `email` and `code`, but the server wants `phone`. | #0170, #0173, spec.json (draft 38) | none |
