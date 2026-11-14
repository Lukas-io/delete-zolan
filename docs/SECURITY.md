# Zolan security plan

How we protect the data Zolan keeps, shares, connects to and changes, how the app enforces what the server decides, and how we keep both working as the app grows. This is a plan: nothing here exists in code unless a file path or commit says so.

Path shorthands used below:

| Short | Absolute path |
|---|---|
| `lib/...`, `android/...`, `ios/...` | `/Users/lukasio/StudioProjects/zolan-mobile/...` |
| `OGO/` | `/Users/lukasio/SigmaProjects/Sanga/OgoDrop-mobile/` |
| `CORE/` | `/Users/lukasio/SigmaProjects/Sanga/sanga-ride-building-blocks/packages/sanga_ride_core/lib/src/` |

Priorities: **P0** before any real money moves, **P1** before public launch, **P2** later. **Needs API** marks work that cannot be finished until the backend exists. **To verify** marks legal, regulatory, package or platform points we have not confirmed.

---

## 0. Principles

### 0.1 The server decides policy. The client enforces and reports.

| The server decides | The client does |
|---|---|
| Who may send, convert, add money or create accounts, and on which channel (KYC gating, `pending` included) | Asks, renders the answer, blocks the action when the answer says no |
| Limits, cool-downs, new device rules, post-reset holds | Shows the server's reason, time and amount. Never computes them |
| When step-up is needed (PIN, biometric, OTP) and above which threshold | Collects the proof the server asks for and sends it with the request |
| Payee name, fees, FX rate, totals | Shows the server's values on review. Client estimates are labelled as estimates and never sent as the amount to charge |
| What happens on a rooted, jailbroken or tampered device | Reports the signal. Applies the locally selected response (default report only) and whatever the server returns |
| Whether a version is supported, whether a channel is switched off | Shows the update or maintenance screen, disables the channel |

Rules that follow:

1. **No client policy.** No KYC tier tables, limits, thresholds or cool-down lengths in Dart. If a screen needs one, it comes from an API field.
2. **Fail closed.** If the server's answer is missing, stale or unreadable, money actions are blocked with a "could not check, try again" state. Viewing stays available. A cached "no" may be shown offline; a cached "yes" never unlocks a money action past its expiry.
3. **Report signals.** Device id, app version, platform, integrity level and (P1) attestation tokens go to the server on every request or on a dedicated call. The server decides what they mean.
4. **Server is authoritative for money.** The amount executed is the amount the server previewed and the user approved, identified by a preview or quote id. The client never sends a fee or a total for the server to trust.

### 0.2 The client's core job is protecting data

Everything the app keeps, shows, copies, shares, logs or sends is classified (section 3) and handled by one shared layer, so a screen cannot leak by forgetting. These protections need no product decision and are built now:

| Protection | Where |
|---|---|
| Secrets only in secure storage (Keychain, Keystore) | D1 |
| Nothing sensitive persisted outside secure storage; memory-only caches | D2 |
| Sensitive screens shielded while visible: Android blocks screenshots and recording; iOS cannot block still screenshots, so it hides sensitive values while recording or mirroring and shows a notice after a screenshot. App switcher: iOS blur, Android recents protection | D3 |
| Overlay and keyboard defences: Android tapjacking filter, iOS third-party keyboards off, WebView rules | D16 |
| Clipboard expiry (iOS) and sensitive flag (Android) for account numbers and addresses, set natively | D4 |
| Keyboard hygiene on sensitive fields | D5 |
| Short-lived PIN and password buffers | D6 |
| Temp files and KYC images deleted after use | D7 |
| Redacted logs, nothing sensitive in routes, analytics or crash breadcrumbs | D8 |
| Minimal receipts and share text | D9 |
| Wipe on logout, account switch and delete | D10 |
| No backups of app data | D11 |
| TLS only, then certificate pinning | D12 |
| Request integrity: idempotency, payload-bound keys, minor units, server amounts and names | D13 |
| Deep link and push payload validation | D14 |
| Release hardening and dependency hygiene | D15 |

---

## 1. Where we are today

### 1.1 What exists

| Area | Current behaviour | Evidence |
|---|---|---|
| Boot | `GetStorage.init()` then every module's `bind()` | `lib/initialize.dart`, `lib/main.dart` |
| Session state | `AuthStatus { unknown, onboardingRequired, signedOut, locked, signedIn }`. `lock()` exists but nothing calls it | `lib/controller/auth/session_controller.dart` |
| Routing | One `GoRouter`, no `redirect`, no `refreshListenable`. Every route is reachable in every session state | `lib/core/router/router.dart` |
| Data | Every repository is an interface plus an in-memory `Mock*`; the mock session resets each launch | `lib/core/data/*`, `lib/core/data/data_module.dart` |
| Error codes | **Landed (C0, 027510c).** `ZlApiException(message, {code, details})` with `ZlErrorCode` and `endsSession` | `lib/core/data/zl_api_exception.dart` |
| Mock harness | **Landed (C0).** `MockSwitches` for session, lock timeout, PIN lockout, integrity, new device, send outcome, payee name, disabled channels, force update, maintenance, biometrics; debug-only switches screen | `lib/core/data/mock_switches.dart`, `lib/core/data/mock_latency.dart` |
| PIN entry | One six digit `ZlPinScaffold` for login, signup, payment and change PIN (7abd3c4). The PIN is a `String _pin` in widget state | `lib/design/widgets/zl_pin_scaffold.dart:59-98` |
| Platform, config, storage | **In progress (C1, uncommitted):** `ZlEnv`, `StartupErrorApp`, `ZlSecureStore` with install marker, `ZlSecureWindow` with per-screen `acquire/release`, `ZlLog` with redaction, backup rules, network security config | `lib/core/config/zl_env.dart`, `lib/core/security/zl_secure_store.dart`, `lib/core/security/zl_secure_window.dart:16-25`, `lib/core/log/zl_log.dart` |
| Device list | **In progress (C8, uncommitted)** | `lib/core/data/device_repository.dart`, `lib/view/account/devices_screen.dart` |
| Transfer PIN | Service calls `verifyPin(pin)`, then `send(...)` as a second call with no PIN | `lib/core/services/payment/payment_service.dart:76-79` |
| Duplicate sends | `_attemptKey` is a timestamp set once per flow start; `_settled` map in memory | `lib/controller/payment/payment_controller.dart:135`, `lib/core/services/payment/payment_service.dart:74,88` |
| Money type | `Money.amount` is a `double`; amounts parsed with `double.tryParse`; repositories take `double amount` | `lib/model/common/money.dart`, `lib/controller/payment/payment_controller.dart:96`, `lib/core/data/wallet_repository.dart:16-60` |
| KYC gate | Client rule in Home only (`kycStatus != unverified`); Wallet detail, Rates and the Payment tab skip it | `lib/view/home/home_screen.dart:67-87`, `lib/view/wallet/wallet_detail_screen.dart:167-178`, `lib/view/rates/rates_screen.dart:112`, `lib/view/payment/payment_home_screen.dart:23-25` |
| Payee name | Computed inside `PaymentService` from `PaymentDirectory`, not a repository | `lib/core/services/payment/payment_service.dart:49-54` |
| BVN | Accepted at 10 or 11 digits, never passed on (`createAccount(currency)`) | `lib/controller/wallet/account_request_controller.dart:11-31` |
| Client credit | `WalletRepository.deposit(...)` lets the app credit a wallet | `lib/core/data/wallet_repository.dart:25`, `lib/controller/wallet/add_money_controller.dart:69` |
| Clipboard | Account numbers and addresses copied with `Clipboard.setData`, never cleared | `lib/view/wallet/widgets/account_details_body.dart:14-21,105` |
| Text fields | `ZlTextField` exposes no `autocorrect`, `enableSuggestions` or `enableIMEPersonalizedLearning`, so Flutter defaults (on) apply to BVN, account number and name fields | `lib/design/widgets/zl_text_field.dart:105-116` |
| Secrets in memory | Passwords sit in `RxString`s on long-lived controllers (`Get.lazyPut(..., fenix: true)`, never route-disposed under go_router); `SignupDraft.toJson` includes `password`; change-PIN keeps `_currentPin` and `_createdPin` | `lib/controller/auth/login_controller.dart:17`, `lib/controller/auth/signup_controller.dart:39`, `lib/controller/auth/forgot_controller.dart:20`, `lib/model/auth/signup_draft.dart:83`, `lib/controller/account/security_controller.dart:26-27` |
| Receipts | Share text includes counterparty, reference and the free-text note | `lib/view/home/widgets/home_format.dart:44-56`, `lib/view/home/transaction_detail_screen.dart:39` |
| Statements | Mock export path is the public `Downloads` folder | `lib/core/data/transaction_repository.dart:96` |
| Persisted data | Only GetStorage (C1 install marker). No disk cache, no network images, no `path_provider` use | `lib/core/security/zl_secure_store.dart:19` |
| Delete account | Typing the keyword is enough | `lib/controller/account/delete_account_controller.dart:26-40` |
| Release signing | Release signed with the debug key (C1 is changing this) | `android/app/build.gradle.kts:36` at e4ad14d |

### 1.2 Biggest risks in the current code

1. **Transfer authorisation split in two calls.** If the API mirrors it, the send endpoint is unprotected. `payment_service.dart:76-79`.
2. **Idempotency key not tied to the payload.** After a failure the user can edit and resubmit under the same key. `payment_controller.dart:135`.
3. **Money as `double`.** `lib/model/common/money.dart`.
4. **Client-side policy and client-side truth:** KYC rule in one screen, payee name from local data, client credit endpoint. `home_screen.dart:67`, `payment_service.dart:49`, `wallet_repository.dart:25`.
5. **No route guard and no app lock.** `router.dart`, `session_controller.dart`.
6. **Sensitive data defaults:** keyboard learning on BVN and account fields, clipboard never cleared, passwords kept in memory for the app's life, receipts carry free text, statements written to public Downloads.

---

## 2. Threat model

### 2.1 Assets

| Asset | Where it lives | Why it matters |
|---|---|---|
| Wallet balances (NGN, USD, GBP, EUR, USDT, USDC) | Server ledger | Direct theft target |
| Ability to move money | Transfer endpoints, PIN, biometric key | The thing attackers want |
| Session tokens | Secure storage on device | Full account access until revoked |
| Transaction PIN and password | User memory; server hash | Step-up factors |
| Device-bound signing key (P1) | Secure Enclave, Android Keystore | Proves this device, this user, this transfer |
| PII: name, email, phone, DOB, address, BVN, ID images, selfie | Server; transiently on device during KYC | NDPA obligations, identity theft |
| Beneficiaries (bank, Alipay, WeChat) | Server; in controller memory | Fraud redirect target, third-party PII |
| Own account details and deposit addresses | Server; shown and copied | Swap attacks via clipboard or overlays |
| Statements and receipts | Server; files; share sheet | Financial PII |

### 2.2 Actors

| Actor | Capability |
|---|---|
| Remote fraudster | Phished or reused credentials, social engineering, SIM swap |
| Person holding the unlocked phone | Minutes of access, may know the device passcode |
| Android malware | Accessibility abuse, overlays, clipboard reads, screen capture, keyboard logging via third-party keyboards |
| Network attacker | Hostile Wi-Fi, TLS interception, rogue CA |
| Reverse engineer | Repackaged APK, hooks, rooted or jailbroken device, emulators |
| Scammer who convinces the user | Authorised push payment fraud |
| Screen-share scammer | Talks the user into a screen-sharing app or a call with screen share, then reads codes and balances or guides the user through a send |
| Insider or compromised partner | Admin tools, raw API |
| The app itself | Logs, crash reports, analytics, backups, notifications, snapshots, temp files |

### 2.3 Top threats and the controls that answer each

| # | Threat | Client controls | Server controls (needs API) |
|---|---|---|---|
| T1 | Account takeover | Device id reported (E5), app lock (E2), session wipe (D10) | New device verification, cool-downs, alerts |
| T2 | SIM swap, OTP interception | Render server holds (E6) | Email OTP, post-reset holds |
| T3 | Stolen unlocked phone | App lock (E2), PIN proof per transfer (E4), remote logout (E1) | Revocation, device list |
| T4 | Malware, overlays, keyloggers, screen-share scams | Capture shield (D3), keyboard hygiene (D5), tapjacking filter and iOS keyboard extension block (D16), clipboard expiry (D4), integrity signal (E5) | Risk scoring |
| T5 | Rooted, jailbroken, hooked | Signal plus selectable local response (E5) | Attestation and decision |
| T6 | MITM | API client rejects non-https URLs itself, pinning mechanism to verify (D12) | HSTS, modern TLS |
| T7 | Replay or duplicate transfer | Payload-bound idempotency keys (D13) | Key store with request hash |
| T8 | Tampered amount or recipient | Preview id, minor units, signed payload P1 (D13, E4) | Execute only the previewed transfer |
| T9 | Social engineering | Render payee name and notices (E6) | Payee check, first payment flags, holds |
| T10 | Insider or raw API abuse | Version and device headers (D12) | Authz, rate limits, audit |
| T11 | Logs, crash, analytics leaks | Redaction, no PII in routes or breadcrumbs (D8) | Log hygiene |
| T12 | Screenshots, recording, app switcher | D3 (iOS still screenshots can only be detected, not blocked) | |
| T13 | Clipboard | D4 | |
| T14 | Backups | D11, D1 | |
| T15 | Notification content | D14 | Generic push text |
| T16 | Malicious link or push | D14 | Ids resolved server side |
| T17 | Vulnerable build in the wild | Force update and kill switch (E7) | Config endpoint |

---

## 3. Data inventory

Every class of data the app holds or touches, and how it is treated. "Shield" means the screen holds `ZlSecureWindow.acquire()` while it is **visible** (D3). On Android that sets `FLAG_SECURE`, which blocks screenshots and recording. On iOS still screenshots cannot be blocked: `UIScreen.isCaptured` covers recording and mirroring only, so the shield hides sensitive values while captured and the app shows a short notice after a screenshot (`userDidTakeScreenshotNotification`). Per the 2026-11-14 decisions, shielded screens are balances, account details, PIN and receipts. App switcher: iOS native blur on entering the background, on by default; Android 13+ `setRecentsScreenshotEnabled(false)`; Android 12 and below `FLAG_SECURE` app-wide (the only way to hide the recents thumbnail there, so screenshots are blocked everywhere on those versions).

### 3.1 Storage, transport and logs

| Data | Lives in (target) | At rest | In transit | Logs, analytics, crash |
|---|---|---|---|---|
| Access token | `ZlSecureStore` plus one in-memory copy for the API client | Keychain `this_device`; Keystore-backed | Authorization header, TLS, pinned | Never. Headers not logged |
| Refresh token | `ZlSecureStore` only; read for the refresh call, not cached | As above | Body of `/auth/refresh` only | Never |
| Transaction PIN (entry buffer) | `ZlPinScaffold` state until submit, then cleared | Never stored | Request body with the transfer (needs API) | Never; key `pin` redacted |
| Password | Field controller until submit, then cleared | Never stored | Login, signup, change, reset bodies | Never; `password` redacted |
| OTP | Field until submit | Never stored | Verify body | Never; `otp`, `code` redacted |
| BVN, ID numbers, DOB | Field until submit; masked value from server afterwards | Never stored on device | KYC and account bodies | Never; `bvn`, `idNumber`, `dateOfBirth` redacted |
| KYC images, selfie | Temp file from picker or provider SDK; deleted after upload (D7) | OS file protection while it exists | Multipart upload, TLS | File names and sizes only |
| Own account numbers, IBANs | Controller memory from API | Not persisted | API responses | Masked (`accountNumber`, `iban` redacted) |
| Deposit addresses | Controller memory from API | Not persisted | API responses | `walletAddress` redacted |
| Balances | Controller memory | Not persisted | API responses | Never with user id |
| Transactions, receipts | Controller memory; statements as server files | Not persisted; exported statement in app temp dir only, deleted after share (D7) | API | Ids only |
| Beneficiaries (third-party PII) | Controller memory | Not persisted | API | Ids only; `alipayId`, `wechatId`, names redacted |
| Profile PII (name, email, phone, address) | `SessionController.user` in memory | Not persisted | API | Opaque user id only |
| Device id | `ZlSecureStore`, survives logout, not reinstall | Keychain, Keystore | `X-Device-Id` header (a spoofable signal, never proof) | Allowed (not PII on its own; to verify under NDPA) |
| Biometric key id, enrol flag (P1) | `ZlSecureStore` | Keychain, Keystore; private key in hardware | Enrol and signing bodies | `signature`, `nonce`, `challengeId`, `publicKey` redacted |
| Settings (onboarded, biometric unlock opt-in) | GetStorage for onboarded; `ZlSecureStore` for biometric opt-in | GetStorage is plaintext: non-sensitive flags only | n/a | Allowed |
| Idempotency keys, preview and quote ids | Service memory; a pending key (with its fingerprint and preview id) is also written to `ZlSecureStore` until the outcome is known (P0) | Keychain, Keystore; deleted on settle and on wipe | Header | Allowed |
| Cached API responses | Memory only (D2) | Not persisted. If a disk cache is ever needed: encrypted box (D2, P1) | n/a | n/a |
| Images | Bundled assets only today. Remote avatars later: memory cache only, no PII in URLs | n/a | TLS | URLs without query secrets |
| Push payloads (P2) | OS notification centre | OS | APNs, FCM | Ids only |
| Logs | Debug console only; release drops debug logs | n/a | n/a | Redacted by `ZlLog` |

### 3.2 Exposure and lifecycle

| Data | On screen | Clipboard | Share and receipts | Push | Backups | Wipe: logout · switch · delete |
|---|---|---|---|---|---|---|
| Tokens | Never | Never | Never | Never | Excluded | Yes · yes · yes |
| PIN | Dots only; shield inside `ZlPinScaffold` | Never | Never | Never | n/a | Buffer cleared on submit, dispose, background |
| Password, OTP | Obscured (password); OTP visible while typed | Paste in allowed, copy out blocked for password | Never | OTP never in push | n/a | Cleared on submit and on session end |
| BVN, ID numbers | Masked after submit | Never copied by the app | Never | Never | n/a | Memory cleared |
| KYC images | Preview only during capture; shield | Never | Never | Never | Excluded | Temp files deleted |
| Own account details | Shield | `ZlClipboard.copySensitive`: expires after 60 s (iOS), marked sensitive (Android) | User-initiated share of name, bank, number only | Never | Excluded | Memory cleared |
| Deposit addresses | Shield; shown only if format matches network | `copySensitive`, as above | User-initiated share of address and network | Never | Excluded | Memory cleared |
| Balances | Shield on Home, Wallets, Wallet detail | Never | Never | Generic only ("You received money") | n/a | Memory cleared |
| Receipts, transaction detail | Shield | Reference only | Minimal: amount, status, date, reference, masked counterparty; no note, no full account number | Ids only | n/a | Memory cleared |
| Statements | n/a | n/a | Share sheet from app temp dir; deleted afterwards | Never | Excluded | Temp dir cleared |
| Beneficiaries | Masked identifiers in lists | Never | Never | Never | n/a | Memory cleared |
| Profile PII | Personal details screen (no shield; to review) | Never | Never | Never | n/a | Memory cleared |
| Device id | Never | Never | Never | n/a | Excluded | Kept on logout and switch; kept on delete (identifies the device, not the user; to verify) |
| Biometric opt-in, key | Toggle only | n/a | n/a | n/a | Excluded | Cleared on logout and switch; key revoked on server then deleted on delete |

"Switch" means a different user signs in on the same device. It always runs the full logout wipe first, so nothing of the previous user survives.

---

## 4. Systems

Two groups. **D** systems protect data and need no product decision. **E** systems are thin layers that render and enforce what the server decides. Naming follows the codebase: `Zl` prefix, `abstract final class` for static holders, GetX controllers and services with constructor-injected repositories, registration in a module's `bind()`, strings in `lib/core/copy/<area>_copy.dart`.

Old ids from e4ad14d map as follows: S1 to D15, S2 to D1 and E1, S3 to E2 and D3, S4 to E3, S5 to E4, S7 and S13 to D13, S8 and S9 to E5, S10 to E6, S11 to D3 and D4, S12 to D12, S14 to D8, S15 to E7, S16 to D14, S17 to E8, S18 to D7, S19 to D11 and D15, S20 landed in C0.

### D1. Secure storage and token lifecycle · P0

- **Status:** `ZlSecureStore` in progress in C1 (port of `CORE/net/secure_token_store.dart`: install marker deletes Keychain items that survive a reinstall; serialized writes; `read/write/delete/wipe`).
- **Still to build:** single-flight refresh (port `CORE/net/token_refresher.dart`) and 401 handling (port the code mapping in `CORE/net/api_client.dart`). **Needs API.**
- **Rules:** refresh token is read only for the refresh call; access token lives in one place in memory; tokens never in GetStorage, logs, routes or crash reports; WebSocket auth (if added) never in the query string (OgoDrop does at `OGO/lib/core/realtime/phoenix_socket.dart:69`).
- **Backend contract:** rotating refresh with reuse detection, `POST /auth/logout`, `POST /auth/logout-all`, codes `session_expired`, `session_revoked`, `account_suspended`.

### D2. Local cache policy · P0 (rule), P1 (encrypted box when first needed)

- **Rule (P0):** nothing sensitive is persisted outside `ZlSecureStore`. API responses are cached in memory only. GetStorage holds non-sensitive flags only (onboarded, install marker); a CI grep blocks new GetStorage writes outside an allow-list.
- **Encrypted box (P1, when first needed):** if a feature ever needs a disk cache of user data, build `ZlEncryptedBox` then: AES-GCM with a random 256-bit key kept in `ZlSecureStore`, ciphertext under the app support directory, key deleted on wipe. Not built now: nothing needs it and it adds a crypto dependency (package choice **to verify** at that time).

### D3. Screen exposure · P0

- **Status:** `ZlSecureWindow.acquire/release` (ref-counted `FLAG_SECURE`), `setCoverEnabled` and an `isCaptured` stream are in progress in C1 (`lib/core/security/zl_secure_window.dart:16-25`).
- **Shield on visibility, not on mount.** The tabs are a `StatefulShellRoute.indexedStack` (`lib/core/router/shell_module.dart:14`), so Home stays mounted while another tab or a pushed route is on top. A shield that acquires on mount would keep `FLAG_SECURE` on everywhere. `ZlCaptureShield` (`lib/design/widgets/zl_capture_shield.dart`) acquires only while its screen is visible:
  - its `ModalRoute` is current (a `RouteAware` subscription to a `RouteObserver` on the root navigator and on each shell branch navigator), and
  - its branch is the active one (listen to `TickerMode.getNotifier(context)`; inactive `indexedStack` branches have tickers disabled, **to verify** against the go_router version in `pubspec.lock`), and
  - the app is in the foreground.
  When any of these turns false it calls `release()`; when all are true again it calls `acquire()`. `ZlSecureWindow` keeps the reference count, so overlapping shields never turn protection off early.
- **Android:** `FLAG_SECURE` while a shielded screen is visible (blocks screenshots and recording). Recents: Android 13+ `setRecentsScreenshotEnabled(false)` app-wide; Android 12 and below `FLAG_SECURE` app-wide (decided 2026-11-14).
- **iOS:** still screenshots **cannot be blocked**. `UIScreen.isCaptured` reports recording and mirroring only. While captured, the shield replaces sensitive values with a neutral surface. After a screenshot (`UIApplication.userDidTakeScreenshotNotification`) the app shows a short notice; the screenshot itself already exists (decided 2026-11-14: detect and blur).
- **Where it is applied:** inside `ZlPinScaffold` (login, signup, payment and change PIN), Home, Wallets, Wallet detail, Account details, Add money, Transaction detail, Payment success, Convert success.
- **App switcher:** iOS native blur view added when the app enters the background (not on resign active, so Face ID, permission alerts and Control Center do not trigger it), on by default natively, because Flutter may not paint before the snapshot (decided 2026-11-14). Android as above.

### D4. Clipboard · P0

- Dart timers do not run while the app is in the background, and reading the clipboard back to compare can trigger the iOS paste prompt. So expiry is native and the app never reads the clipboard:
  - **iOS:** `UIPasteboard.general.setItems(_, options: [.localOnly: true, .expirationDate: now + 60 s])` (no Universal Clipboard, system expiry).
  - **Android:** set the clip with `ClipDescription.EXTRA_IS_SENSITIVE` (Android 13+; the `android.content.extra.IS_SENSITIVE` extra on older versions, **to verify**) and a unique label. On resume after 60 s, check only `primaryClipDescription` (label and timestamp, not the content) and `clearPrimaryClip()` if the label is ours. That checking the description does not show the Android 12+ clipboard access toast is **to verify**; if it does, drop the clear and keep the sensitive flag only.
- Dart API: `lib/core/security/zl_clipboard.dart`, `ZlClipboard.copySensitive(String value)` over a `zolan/clipboard` method channel. Native code in `MainActivity.kt` and `AppDelegate.swift` (C4, after C1 hands them over).
- Replaces `copyToClipboard` in `lib/view/wallet/widgets/account_details_body.dart:14`.
- Future crypto withdrawals: after paste, show first 6 and last 6 characters for the user to compare (clipboard hijack defence).

### D5. Keyboard hygiene · P0

- `ZlTextField`, `ZlOtpInput`, `ZlPhoneField` and `ZlAmountInput` gain a `ZlFieldSensitivity` with a safe default:

| Sensitivity | Used for | Settings |
|---|---|---|
| `secret` | Password, current password | `obscureText`, `autocorrect: false`, `enableSuggestions: false`, `enableIMEPersonalizedLearning: false`, `smartDashesType` and `smartQuotesType` disabled, autofill hints only `password` or `newPassword` |
| `financial` (default for number keyboards) | BVN, account number, ID number, amount, OTP | No suggestions, no autocorrect, no personalised learning, digits only where applicable |
| `personal` (default for text) | Names, email, address | No suggestions, no autocorrect, no personalised learning; autofill hints allowed |
| `free` | Payment description, support message, delete reason | Platform defaults. Each opt-in is set by the chunk that owns that screen |

- Default is never `free`, so a new field cannot forget. PIN entry uses the in-app keypad, so no system keyboard sees it.
- Third-party keyboards on Android cannot be blocked; the in-app keypad and the flags above are the mitigation.

### D6. Memory hygiene · P0

- Dart strings are immutable and cannot be zeroed, so the goal is **short lifetime and few copies**:
  - PIN: lives only in `ZlPinScaffold` state; cleared on submit, on error, on dispose and when the app goes to the background.
  - Passwords and OTPs: cleared from controllers right after submit and on session end; `LoginController`, `SignupController`, `ForgotController` and `SecurityController` reset secrets in `onClose` and on session end.
  - `SignupDraft.toJson` drops `password` (it is sent directly in the signup request body, never serialized for anything else).
  - No secret in string interpolation, `toString`, exception messages or route `extra`.
- User-scoped controllers registered with `fenix: true` are reset on session end through `ZlUserScope` (D10).

### D7. Temp files and KYC images · P0 (rules), P1 (provider SDK review)

- `lib/core/security/zl_temp_files.dart`: `ZlTempFiles.track(File)`, `deleteAfter(Future upload, File file)`, `purge()`. Everything goes in a `zolan_tmp` folder under the temp directory; `purge()` runs on cold start and on session end.
- Picker images are deleted after upload succeeds or the user cancels. Statements are written to `zolan_tmp`, shared, then deleted, not written to public Downloads (`lib/core/data/transaction_repository.dart:96`).
- iOS file protection class for that folder: `complete` (**to verify** impact on uploads after lock).
- KYC provider SDK, when chosen: review where it stores captures and whether it uploads directly (**to verify** at selection).

### D8. Logs, analytics, crash reports, routes · P0

- **Status:** `ZlLog` with redaction in progress in C1 (`lib/core/log/zl_log.dart`), based on `CORE/net/log_interceptor.dart` and the key list in `CORE/net/api_client.dart:33`, extended for Zolan.
- **Rules:**
  - `print` and `debugPrint` only inside `lib/core/log/` (CI grep).
  - Do not port `OGO/lib/core/api/contract_recorder.dart` as is: it writes unredacted bodies to `systemTemp`.
  - No sensitive data in route paths or query strings: ids only (transaction id, currency code, channel code are fine; never amounts, names, account numbers, addresses). The lock redirect's `from` holds a route location, which follows the same rule.
  - Crash SDK (P1): only after a scrubber exists; opaque user id; strip route queries from breadcrumbs; scrub exception messages through `ZlLog.redactText`.
  - Analytics (P1): event names and coarse values; no amounts tied to user ids; no recipient data.

### D9. Receipt and share minimisation · P0

- Receipt share text (`lib/view/home/widgets/home_format.dart:44-56`): amount, type, status, date, reference, counterparty with the identifier masked; drop the free-text note.
- Account details share: name, bank and number only (no balance, no email).
- Deposit address share: address and network only.
- Share sheets are always user-initiated; nothing is shared automatically.

### D10. Wipe on logout, account switch and delete · P0

- `ZlSessionHub` (E1) runs registered teardowns on every session end. Teardowns registered by their owners:

| Teardown | Owner |
|---|---|
| Tokens and per-user secure items (`ZlSecureStore.clear`, biometric opt-in) | D1 |
| User-scoped controllers reset (`ZlUserScope.resetAll`) | D10 |
| Encrypted boxes cleared, key deleted (only once D2's box exists, P1) | D2 |
| Temp files purged | D7 |
| Android: clip cleared if its label is ours (content never read); iOS: system expiry already applies | D4 |
| Biometric key revoked on server (delete only, P1) | E4 |

- `ZlUserScope` in `lib/core/security/zl_user_scope.dart`: controllers that hold user data register a reset callback; on session end every callback runs, so the next user starts clean.

### D11. Backups · P0

- **Status:** C1 is adding `data_extraction_rules.xml` and `backup_rules.xml` and the manifest entries.
- Keychain items use `this_device` accessibility so they never sync or restore elsewhere. GetStorage holds no sensitive data, so a restored GetStorage file is harmless (and the install marker logic treats it as a fresh install for secure items).

### D12. Network security · P0 (TLS-only client), P1 (pinning). Needs API

- **Port** `CORE/net/` structure into `lib/core/net/` (envelope check on 2xx, retries only for keyed mutations, timeout profiles). Port, do not depend on `sanga_ride_core` (open decision 2).
- **The API client enforces TLS itself.** Android `network_security_config.xml` and iOS ATS do not govern `dart:io` sockets, so they are defence in depth for native SDKs only. `ZlApiClient` rejects any base URL or redirect that is not `https`, in every build mode; `ZlEnv` also refuses non-https in release (C1).
- **Debug proxying:** `debug-overrides` in `network_security_config.xml` may trust user CAs in debug builds only; never in release.
- **Pinning (P1), mechanism to verify.** `badCertificateCallback` only runs for certificates that already failed validation, so it cannot pin a valid chain or check an SPKI or intermediate. Candidates to evaluate:
  - `SecurityContext(withTrustedRoots: false)` with the issuing intermediate or root bundled (certificate pinning, not SPKI; rotation needs a release).
  - A native HTTP stack (`cronet_http` on Android, `cupertino_http` on iOS) so platform pinning applies (`<pin-set>` in network security config, `NSPinnedDomains` in `Info.plist`).
  - A maintained pinning package (**to verify** maintenance and how it checks).
  Whatever is chosen: at least two pins (current and next key, or two CAs), pins from `ZlEnv`, add the next pin one release before rotating, force update (E7) as the escape hatch, API host only. Pin failure maps to `ZlErrorCode.insecureConnection`.
- Headers on every request: `X-Device-Id`, `X-App-Version`, `X-Platform`, `X-Request-Id`, plus `Idempotency-Key` on mutations. `X-Device-Id` is a spoofable signal for the server's risk model, never proof of a device; proof comes from attestation (E5, P1) and device-bound keys (E4, P1).
- Request signing with a device HMAC is not planned; TLS, pinning and per-transfer proofs (E4) cover the money paths.

### D13. Request integrity · P0

- **Idempotency:** `lib/core/services/zl_money_intent.dart`. Port `CORE/net/idempotency_key.dart` (`Random.secure()`, header `Idempotency-Key`). Unlike OgoDrop, the key is bound to a fingerprint of everything the user approved: a changed field mints a new key; an unknown outcome keeps the key and polls status by key; the UI shows "Processing", never "Failed", for an unknown outcome. The pending key, its fingerprint and preview id are written to `ZlSecureStore` before the send (P0), so a crash or kill mid-send resumes the status check on next launch instead of allowing a second send.
- **Minor units:** `Money` stores `int minor`; parse from strings. Source compatible: the `Money(double, currency)` constructor stays (rounding to minor units) and `.amount` stays as a display getter, so `home_format.dart`, `zl_transaction_row.dart`, `wallet_transaction_row.dart`, `account_transaction_row.dart` and `payment_amount_screen.dart` compile unchanged. Wire format integer or decimal string (**backend decision**). Stablecoin precision **to verify**.
- **Server-authoritative amounts:** review shows the server preview (amount, fee, rate, total, payee name, notices) identified by `previewId`; the send call references `previewId`. Client fee estimates on the amount screen are labelled estimates. **Needs API** for the preview endpoint; mock now.
- **Server-authoritative payee name:** `PayeeRepository.resolve` replaces the in-service lookup (`payment_service.dart:49`).
- **Format validators** (`lib/core/validation/`) give early feedback only; the server re-validates. BVN exactly 11 digits; NUBAN 10 digits only (the check digit algorithm is unverified, so it is not used; payee resolve is the authority); IBAN mod-97 (P1); CNY payout fields (rules **to verify** with the partner); crypto address checksum and network match (deposit addresses shown only if they match their declared network).
- **No client credit:** `WalletRepository.deposit` stays mock only and is removed from the production contract.

### D14. Deep links and push payloads · P2 (rules apply now)

- None exist yet (`AndroidManifest.xml` has only the launcher filter; no `CFBundleURLTypes`).
- When added: port `OGO/lib/core/router/deep_link.dart` (allow-listed paths, ids resolved by the server, links held through onboarding). Links and notifications only navigate, never act. Money screens reached by link still pass E1 and E3. Push payloads carry ids, not amounts, names or account numbers. Lock-screen text is generic.

### D15. Release hardening and dependency hygiene · P0

| Item | Target | Status |
|---|---|---|
| Env config | `ZlEnv` refuses missing, placeholder or non-https `BASE_URL`, and mocks, in release | C1 in progress (`lib/core/config/zl_env.dart`) |
| No mocks in release | Today `ZlData.register()` always registers mocks (`lib/core/data/data_module.dart:9-22`) and `main.dart` never reads `ZlEnv`. Target: `register()` branches on `ZlEnv.usesMocks`; in release with no real implementation for a repository it throws, and `main.dart` shows `StartupErrorApp`. No demo builds (decided) | Integrator (both files are integrator-owned) |
| Signing | Release signing from env; build fails if missing (no fallback to debug as OgoDrop has) | C1 in progress |
| Signing key custody | Upload key in a secrets manager or CI secret store, never in the repo or a laptop only; Play App Signing enrolled so Google holds the app signing key; documented recovery (**to verify** with whoever owns the Play Console) | Process |
| Obfuscation | `--obfuscate --split-debug-info=build/symbols`, symbols archived | C9 script |
| R8 | `isMinifyEnabled`, `isShrinkResources`, keep rules per plugin (**to verify**) | C1 in progress |
| Debug routes | Only under `kDebugMode` (C0 did this for the switches screen) | Landed |
| Exported components | Only `MainActivity` | Review rule |
| Secrets | None in Dart; `gitleaks` in CI | C9 |
| Reproducible builds | Pinned Flutter version in CI (for example a `.fvmrc` or the CI setup step); `flutter pub get --enforce-lockfile` | C9 |
| Dependencies | `osv-scanner --lockfile=pubspec.lock`; `flutter pub outdated` reviewed; every new package reviewed for permissions and data flows | C9 and review rule |

### D16. Overlay, keyboard extension and WebView defences · P0 (tapjacking, keyboards), rules for WebView

- **iOS third-party keyboards off:** `application(_:shouldAllowExtensionPointIdentifier:)` in `AppDelegate.swift` returns `false` for `.keyboard`. System keyboards (including Chinese pinyin for CNY recipient names) still work. Owned by C4.
- **Android tapjacking:** set `filterTouchesWhenObscured` on the Flutter view (window level) in `MainActivity.kt`, so touches are dropped while another app's overlay covers the window. Android 12+ already blocks untrusted overlay touches by default (**to verify** per version). Owned by C4.
- **WebView:** none today. If one is added: https only, no JavaScript bridges that expose tokens or user data, no file or content access, no mixed content, and no money actions inside a WebView.

### E1. Session and auth routing · P0

- `ZlSessionHub` (port of `CORE/runtime/session_hub.dart`): `end(reason)`, `ended`, `generation`, `register(name, teardown)`. Reasons: `loggedOut, expired, revoked, otherDevice, suspended, deleted, pinLocked, deviceRevoked`.
- `MockLatency.onSessionEnd` (C0) and later the API client call `end` for any `ZlErrorCode.endsSession`.
- Router: `refreshListenable` on `SessionController.status`; `redirect` sends `signedOut` to `/login`, `locked` to `/login/pin?from=<location>`, and blocks every non-auth route until `signedIn`.
- Logout and delete go through the hub so D10 always runs.

### E2. App lock · P0 (biometric unlock P1)

- Decided: 60 s timeout, biometric unlock opt-in, both as named constants in one place (`ZlLockPolicy`).
- **App lock is a privacy screen.** The session token stays valid while locked; the lock stops a person holding the phone from seeing data. Money stays protected by the server-verified PIN or signature on each transfer (E4).
- `ZlAppLock` (lifecycle observer): records the time on `paused`; on `resumed` past the timeout calls `SessionController.lock()`; the redirect returns the user to the same route after unlock. `pauseFor(Duration)` for deliberate exits (pickers, `url_launcher` in `lib/view/account/support_screen.dart:50`).
- `ZlBiometrics` (adapt `OGO/lib/core/security/biometric_vault.dart`, which never authenticates): `isAvailable`, `kind`, `authenticate`, `isEnabled`, `setEnabled`. Turned off when device biometrics change.
- Unlock PIN attempts and lockout are counted by the server (`attemptsLeft`, `pin_locked`).
- Replaces the in-memory "PIN login" toggle in `lib/controller/account/security_controller.dart:15` with the persisted biometric opt-in.

### E3. Money permissions and guard · P0

- **Thin layer.** No KYC or limit rules in the client. The server returns what the user may do:

```dart
class MoneyPermissions {
  final Map<GuardedAction, ActionPermission> actions;
  final DateTime expiresAt;
}

class ActionPermission {
  final bool isAllowed;
  final ZlErrorCode? reason;
  final Set<PaymentChannel> disabledChannels;
  final Map<String, Object?> details;
}

enum GuardedAction { send, convert, addMoney, createAccount, addBeneficiary, exportStatement, withdrawCrypto }
```

- `ZlMoneyGuard` (shape from `OGO/lib/core/guards/access_guard.dart`): `can(action, {channel})` reads fresh permissions; `ensure(context, action, {channel})` refetches if stale, fails closed if unavailable, and hands a denial to `ZlDenialPresenter`, which maps the server's reason to UI (`kycRequired` to the existing verify sheet, `channelDisabled` to a notice, `upgradeRequired` to the update gate, `deviceRestricted` to a banner, anything else to the server message).
- The client check is UX: it avoids sending users into a flow that will be refused. The server is the control and enforces every rule on every money call.
- Entry points go through `ZlMoneyNav` (`startSend`, `startConvert`, `startAddMoney`, `startGetAccount`); services call `can` again before the repository and throw `guardRefused`.
- **Backend contract:** `GET /me/permissions` (or a field on `/me`) with reasons and `expiresAt`; the server also enforces on every money call.
- **Mock:** a `MockSwitches` map from action to denial reason, plus `permissionsUnavailable` to test fail closed.

### E4. Transaction proof and step-up · P0 (PIN), P1 (biometric signing)

- The send flow collects the PIN (as designed) and the PIN travels **in the transfer request** (`TransactionAuth`); the separate `verifyPin` call goes.
- Other actions (convert, add beneficiary, delete account) ask for proof only when the server returns `stepUpRequired` with `details.methods`. The threshold is the server's.
- `TransactionAuth` (`PinAuth`, later `BiometricAuth`) has library-private constructors; only `ZlStepUp.authorise` mints one, so money cannot move without it (compile-time).
- P1 biometric signing: port `OGO/lib/core/services/wallet/biometric_signing_service.dart` but sign everything approved (`nonce|idempotencyKey|previewId|amountMinor|currency|channel|recipient`), not only `nonce|amount|accountId` (OgoDrop line 166), and no silent re-enrol without a prompt (OgoDrop line 135).

### E5. Device signals and integrity response · P0 (framework, mocks), P1 (detection and attestation)

- `ZlDeviceSignals` reports `{deviceId, platform, appVersion, integrity}` (headers, plus attestation tokens in P1 from App Attest and Play Integrity, **to verify**). Detection package (`freerasp`, `safe_device` or native checks) **to verify**.
- Local response is a single selected enum value; each response is its own switch branch so it can be swapped or commented out in one place (decided 2026-11-14):

```dart
enum IntegrityLevel { clean, suspicious, compromised, tampered }

enum IntegrityResponse { reportOnly, warn, blockMoneyActions, signOut }

abstract final class ZlIntegrityPolicy {
  static const IntegrityResponse selected = IntegrityResponse.reportOnly;
}

Future<void> respondToIntegrity(IntegrityLevel level) async {
  if (level == IntegrityLevel.clean) return;
  switch (ZlIntegrityPolicy.selected) {
    case IntegrityResponse.reportOnly:
      await _report(level);
    case IntegrityResponse.warn:
      await _report(level);
      _showBanner(level);
    case IntegrityResponse.blockMoneyActions:
      await _report(level);
      _blockMoneyActions();
    case IntegrityResponse.signOut:
      await _report(level);
      await _signOut();
  }
}
```

- The server's answer is applied on top: `deviceRestricted` in permissions (E3) or a session end (E1). The effective result is the stricter of local and server.
- Device list and revoke: C8 in progress.

### E6. Server notices on money screens · P0 (render), needs API

- The preview (D13) returns `notices: [{kind, message, details}]` such as `firstPayment`, `beneficiaryCoolingOff`, `newDeviceCoolingOff`, `limitExceeded`, `unusualActivity`. The review screen renders them with one `ZlServerNotice` widget; a notice with `blocking: true` disables continue. No client logic decides when a first-payment warning appears.
- Payee name from the server is read-only on review; mismatch or unresolved states come from the server.
- `rateLimited` with `details.retryAfter` shows a countdown on OTP, login, PIN and payee lookup.

### E7. Remote config, kill switch, force update · P0

- `ZlRemoteConfig` fetched on cold start and on resume (at most every 5 minutes) from `GET /config/app`: `minSupportedVersion`, `disabledChannels`, `isConvertDisabled`, `isMaintenance`, `notice`. A cached "disabled" never becomes "enabled" offline. `ZlUpdateGate` wraps the app (integrator line in `main.dart`). Server also enforces with `channel_disabled` and `upgrade_required`.

### E8. Account deletion · P0 (client), needs API

- Delete collects the PIN and sends it with the request; the server refuses with `accountHasBalance` or `accountHasPending`. Success ends the session with `deleted` (D10 wipe). Retention is a server and legal matter (section 9).

### 4.1 Backend contract summary (proposal to agree with the API team)

| Need | Endpoint or field |
|---|---|
| Common headers | `Authorization`, `X-Device-Id`, `X-App-Version`, `X-Platform`, `X-Request-Id`, `Idempotency-Key` on mutations |
| Error envelope | `{code, message, details}`; `details.attemptsLeft`, `retryAfter`, `availableAt`, `remaining`, `methods` |
| Tokens | `POST /auth/refresh` (rotating), `POST /auth/logout`, `POST /auth/logout-all` |
| Unlock PIN | `POST /auth/pin/verify` with `attemptsLeft` or `pin_locked` |
| Permissions | `GET /me/permissions` with reasons and `expiresAt` |
| Devices | `GET /me/devices`, `DELETE /me/devices/:id`, `POST /auth/device/verify` |
| Payee | `POST /payees/resolve` |
| Preview | `POST /transfers/preview` returns `previewId`, amounts, fee, rate, total, payee name, notices, required proof |
| Transfer | `POST /transfers {previewId, auth}`; `GET /transfers/by-key/:key` |
| Convert | `POST /conversions {quoteId, auth?}` |
| Biometric (P1) | `POST /me/biometric-keys`, `DELETE /me/biometric-keys/:id`, `POST /transfers/challenge` |
| Signals (P1) | Attestation on login and enrolment |
| Config | `GET /config/app` |
| Deletion | `POST /me/delete {auth}` |
| Deposits | No client credit endpoint; deposits arrive from partners |

---

## 5. OgoDrop patterns: port, adapt, or do differently

| OgoDrop piece | Path | Zolan decision |
|---|---|---|
| `SecureTokenStore` with install marker | `CORE/net/secure_token_store.dart` | **Ported** in C1 |
| `SessionHub` | `CORE/runtime/session_hub.dart` | **Port** (E1), add `pinLocked`, `deviceRevoked` |
| `SessionExpiry` | `OGO/lib/core/services/session_expiry.dart` | **Adapt**: router redirect with `from` instead of pushing over the stack |
| `TokenRefresher` | `CORE/net/token_refresher.dart` | **Port** (D1), needs API |
| `AccessGuard`, `guard_policy`, `RequirementRule` | `OGO/lib/core/guards/` | **Port the shape only**: rules become server reasons (E3) |
| `BiometricVault` | `OGO/lib/core/security/biometric_vault.dart` | **Adapt** into `ZlBiometrics` that authenticates (E2) |
| `BiometricSigningService` | `OGO/lib/core/services/wallet/biometric_signing_service.dart` | **Port with changes** (E4, P1) |
| `IdempotencyKey`, keyed retries | `CORE/net/idempotency_key.dart`, `CORE/net/api_client.dart` | **Port**, bind to payload (D13) |
| `RedactedLogInterceptor` | `CORE/net/log_interceptor.dart` | **Ported** into `ZlLog` in C1 |
| `ContractRecorder` | `OGO/lib/core/api/contract_recorder.dart` | **Do differently**: redact first, or skip |
| `AppEnv` | `OGO/lib/core/config/app_env.dart` | **Ported** in C1 as `ZlEnv`, also refuses mocks |
| Deep link allow-list | `OGO/lib/core/router/deep_link.dart` | **Port** when links arrive (D14) |
| Debug-only gallery | `OGO/lib/core/router/modules.dart:30` | **Ported** for the switches screen in C0 |
| No pinning, no screen protection, no app lock, no keyboard or clipboard hygiene, no obfuscation, debug-sign fallback | `CORE/net/`, `OGO/android/...`, `OGO/codemagic.yaml` | **Do differently**: Zolan builds all of these |

---

## 6. Keeping it going

### 6.1 Checklist for every feature

A builder answers each line in the PR description. "N/A" needs a reason.

1. **Policy?** Does the feature contain a rule (limit, tier, threshold, cool-down, warning trigger)? Move it to an API field and render it.
2. **Fail closed?** What happens when the server answer is missing or stale? Money actions must block.
3. **Money action?** Entry through `ZlMoneyNav`; action in `GuardedAction`; service calls `ZlMoneyGuard.can`.
4. **Moves money?** Repository takes `TransactionAuth` and a key from `ZlMoneyIntent`; amounts are `Money` in minor units; the executed amount is the server preview.
5. **Unknown outcome?** Shows "Processing", polls by key.
6. **Data classified?** Every new field appears in the section 3 inventory with its storage, logs, screen, clipboard, share, push, backup and wipe treatment.
7. **Stored?** Nothing sensitive outside `ZlSecureStore`; GetStorage for non-sensitive flags only; a disk cache of user data needs D2's encrypted box first.
8. **On screen?** Sensitive screen wrapped in `ZlCaptureShield`.
9. **Text input?** Uses a `Zl*` field with the right `ZlFieldSensitivity`; no raw `TextField` in views.
10. **Secrets in memory?** Cleared after submit and registered with `ZlUserScope`.
11. **Files?** Through `ZlTempFiles`, deleted after use.
12. **Copied or shared?** `ZlClipboard.copySensitive`; share text minimal.
13. **Logged, routed, tracked?** Only through `ZlLog`; no PII in route paths, query strings, analytics or breadcrumbs.
14. **Leaves the app?** `ZlAppLock.pauseFor`.
15. **Input from user, link, QR or push?** Format check in `lib/core/validation/`; server re-validates.
16. **New package?** Licence, maintenance, permissions, data flows reviewed.
17. **New branch?** A `MockSwitches` value so it can be seen on a simulator.

### 6.2 Where enforcement lives so screens cannot forget

| Concern | Enforced in | Can a screen forget? |
|---|---|---|
| Signed in and unlocked | Router redirect | No |
| Lock on resume | `ZlAppLock` installed once | No |
| App switcher | iOS native blur on entering the background (on by default); Android 13+ `setRecentsScreenshotEnabled(false)`, Android 12 and below `FLAG_SECURE` app-wide | No |
| Overlay touches, keyboards | `filterTouchesWhenObscured` on the Flutter view; iOS keyboard extensions refused in `AppDelegate` | No |
| PIN pad shield | Inside `ZlPinScaffold`, visibility based | No |
| Other sensitive screens | `ZlCaptureShield` per screen, active only while visible | Yes: review checklist and the inventory |
| Keyboard hygiene | Safe default in `Zl*` fields; raw `TextField` banned in views | No (CI grep) |
| Money permissions | `ZlMoneyNav` at entry; `ZlMoneyGuard.can` in services | Entry: CI grep; service: no |
| Transfer proof | `TransactionAuth` required by repository signatures | No (compile error) |
| Idempotency | API client refuses a mutation without a key | No |
| Session-ending errors | Hub, from mocks and the API client | No |
| Wipe | Teardowns registered with the hub | Only if a new store skips `ZlUserScope`: review |
| Redaction | `ZlLog` | Only via `print`: lint and grep |

### 6.3 Code review checks

- Any number, tier, threshold or duration that looks like policy in Dart.
- Any money call without `TransactionAuth`, a key, or a preview id.
- Any `double` amount that reaches a repository.
- Any `Clipboard`, `SharePlus`, `FlutterSecureStorage`, `LocalAuthentication`, `GetStorage().write`, `File(` or `getTemporaryDirectory` outside its wrapper.
- Any raw `TextField` in `lib/view`.
- Any new route with a parameter that could carry PII.
- Any new permission in `AndroidManifest.xml` or usage string in `Info.plist`.
- Any change to `MockSwitches` defaults (must stay on the happy path).

### 6.4 CI checks

`tool/security_check.sh`, run after `flutter analyze`. Each line fails on a match:

| Check | Command sketch |
|---|---|
| Analyzer | `flutter analyze --fatal-infos` |
| No print | `grep -rnE '\b(print|debugPrint)\(' lib | grep -v '^lib/core/log/'` |
| Clipboard wrapper | `grep -rn 'Clipboard.setData' lib | grep -v 'lib/core/security/zl_clipboard.dart'` |
| Secure storage wrapper | `grep -rn 'FlutterSecureStorage(' lib | grep -v '^lib/core/security/'` |
| Biometrics wrapper | `grep -rn 'LocalAuthentication(' lib | grep -v 'lib/core/security/zl_biometrics.dart'` |
| GetStorage writes | `grep -rn '\.write(' lib | grep -i storage` against `tool/security_allowlist.txt` |
| Temp files wrapper | `grep -rn 'getTemporaryDirectory\|getApplicationDocumentsDirectory' lib | grep -v 'lib/core/security/'` |
| Raw text fields | `grep -rnE '(^|[^A-Za-z0-9_])TextField\(' lib/view` against the allow-list (today: `lib/view/rates/widgets/rate_amount_card.dart:60`, a rates calculator) |
| Money routes via nav | `grep -rnE 'PaymentRoutes\.(recipientOf|payment)\b|WalletRoutes\.(convert|addMoney)\b|getAccountOf' lib/view | grep -v '^lib/view/payment/'` against the allow-list |
| No cleartext | `grep -rnE 'http://' lib android/app/src/main ios/Runner | grep -vE 'schemas\.android\.com|www\.apple\.com/DTDs|xmlns'` |
| No double amounts | `grep -rn 'double amount' lib/core/data lib/core/services` |
| Release flags | `tool/build_release.sh` uses `--obfuscate --split-debug-info` |
| Backups off | `grep -q 'android:allowBackup="false"' android/app/src/main/AndroidManifest.xml` |
| Locked dependencies | `flutter pub get --enforce-lockfile` with the pinned Flutter version |
| Dependencies | `osv-scanner --lockfile=pubspec.lock` |
| Secrets | `gitleaks detect --no-git -s .` |

### 6.5 Device verification with mocks

The debug switches screen (C0) toggles `MockSwitches`; every mock call goes through `MockLatency.wait()`, which throws the selected error.

| Switch | What to see |
|---|---|
| `sessionOutcome` revokeNext, expireNext, suspendNext | Next call ends the session; login with the reason; back cannot return; wipe ran (clipboard, temp files, controllers) |
| `persistSession` | Relaunch lands on PIN unlock |
| `lockTimeout` 5 s | Background 6 s, resume: unlock, then same route |
| `pinLockAfter` 2 | Two wrong PINs: forced logout |
| `deviceIntegrity` | Report logged; banner or block only if `ZlIntegrityPolicy.selected` says so |
| `isNewDevice` | Server-style notice on review (from the mock preview), no client rule |
| `sendOutcome` | `timeoutAfterCommit` shows Processing then success, one ledger entry |
| `payeeName` | Review shows the server name, or blocks |
| `disabledChannels`, `forceUpdate`, `maintenance` | Channel disabled, update gate, maintenance screen |
| `biometrics` | Toggle hidden, or turned off with a notice |
| `deniedActions` (new, C4 adds, C5 uses) | The server's reason drives the same sheet from every entry point |
| `permissionsUnavailable` (new, C4 adds, C5 uses) | Money actions blocked with "could not check"; viewing works |

| `forceCaptured` (new, C4) | Shielded values hidden as if the screen were being recorded (the iOS simulator may not set `isCaptured`) |

Shield checks: on Android 13+ emulator, screenshot is black on a shielded screen and normal elsewhere, including after switching tabs away from Home (proves visibility-based shielding); recents shows no thumbnail. On Android 12 and below, screenshots are blocked everywhere. On iOS, `forceCaptured` hides shielded values on the simulator; the native `isCaptured` path, the screenshot notice and the app-switcher blur need a real device for a full check.

---

## 7. Rollout plan

### Phase A · now, against mocks

| Step | Build | Status | Done means |
|---|---|---|---|
| A1 | Error codes, mock harness | **Done** (C0, 027510c) | |
| A2 | Env, secure store, secure window, logger, backups, signing | **In progress** (C1) | C1 done-means |
| A3 | Device list | **In progress** (C8) | C8 done-means |
| A4 | Session hub, router redirect, delete with PIN | C2 | Revoke from any screen lands on login; signed-out deep push refused |
| A5 | Capture shield, native window and clipboard hardening, address check | C4 | Shielded screens black in screenshots, others normal |
| A6 | Data protection layer (keyboard, memory, temp files, wipe, share minimisation) | C10 | Keyboard learning off on BVN; logout leaves no temp files or user state |
| A7 | App lock and biometrics | C3 | Lock after 60 s (5 s in debug), returns to same route |
| A8 | Permissions, guard, remote config, integrity response | C5 | Same denial from every entry; fail closed when unavailable |
| A9 | Money pipeline (proof in request, keys, minor units, preview, payee repository) | C6 | Send without proof does not compile; one ledger entry on unknown outcome |
| A10 | Format validators and server notices on review | C7 | 10-digit BVN refused; notices from mock preview rendered |
| A11 | CI script | C9 | Passes on main |

### Phase B · when the API arrives (needs API)

Port `CORE/net/` into `lib/core/net/` with headers and `ZlErrorCode` mapping; API repositories behind the same interfaces, chosen by `ZlEnv`; contract in 4.1; remove `deposit` from the production interface; reproduce every mock switch scenario on staging.

### Phase C · before public launch (P1)

Pinning (mechanism chosen first, D12) with rotation runbook; attestation; detection package; biometric signing; crash SDK with scrubber; encrypted persistence of pending idempotency keys; IBAN and crypto withdrawal validation; external penetration test (**to schedule**).

### Phase D · later (P2)

Push and deep links (D14); custom lints replacing greps; card issuing (PCI scope review); Travel Rule data capture.

---

## 8. Decisions needed from the product owner

Decided on 2026-11-14:

| Question | Decision | How it is built |
|---|---|---|
| Does `pending` KYC allow money actions? | The backend decides | No client rule. The server returns which money actions the user may take, the money guard reads it, and a mock switch covers every combination |
| App lock timeout and biometric default | 60 s, biometric unlock opt-in, subject to change | Both are named constants in one place |
| Screenshot and recording blocking | Sensitive screens only (balances, account details, PIN, receipts) | `ZlCaptureShield` per screen drives `ZlSecureWindow.acquire/release`. The iOS app-switcher cover stays app-wide |
| Response to rooted or jailbroken devices | Undecided; must be easy to change | An enum of responses with one selected value, each response implemented in its own switch branch so it can be swapped or commented out in one place |

Decided by the 2026-11-14 reframe (server decides policy): new device and post-reset cool-downs, send caps, step-up thresholds (including whether convert needs a PIN) and first-payment warnings are backend rules. The app only renders them (E3, E4, E6).

Decided after the audit on 2026-11-14:

| Question | Decision | How it is built |
|---|---|---|
| Demo builds with mock data | None. Release always refuses mocks | `ZlData.register()` branches on `ZlEnv.usesMocks` and fails loudly in release (D15) |
| iOS screenshots | Detect and blur | Hide sensitive values while recording or mirroring; short notice after a screenshot via `userDidTakeScreenshotNotification` (D3) |
| Old Android recents | Android 13+ `setRecentsScreenshotEnabled(false)`; Android 12 and below `FLAG_SECURE` app-wide | Native, in `MainActivity.kt` (C4) |
| App in the background | Blur over the app in the app switcher | iOS native blur view on entering the background, on by default natively (built in C1) |

Still open:

1. Copy and designs for the new states (lock screen, server notices, fail-closed state, force update, maintenance, device list, integrity banner). README requires strings from the design.
2. Port `sanga_ride_core` networking into Zolan (recommended) or depend on it.
3. Which licence or partner carries the CNY payout and stablecoin features (drives section 9).
4. Whether Personal details and Transactions lists also get the capture shield (not in the decided list).

---

## 9. Compliance to verify with counsel

All rows are **to verify**. They shape server design more than the app, but the app collects the data and shows the consent.

| Topic | Why it touches the app |
|---|---|
| Nigeria Data Protection Act 2023 and NDPC guidance (successor to NDPR 2019) | Lawful basis and consent screens, data subject rights (export, delete), breach notification (72 hours is the commonly cited window), possible registration as a data controller of major importance, DPIA for BVN and biometrics |
| CBN licensing for the product (PSSP, MMO, IMTO for cross-border CNY payouts, or partner model) | Determines who holds funds, KYC tiers and limits the server returns |
| CBN KYC tiers and transaction limits | Enforced server side, rendered by the app |
| CBN BVN usage and consent rules | Consent text and purpose limitation at BVN entry |
| CBN Risk-Based Cybersecurity Framework and consumer protection regulations | Security controls, complaint handling, disclosures |
| AML: MLPPA 2022 record keeping | Retention after account deletion |
| SEC Nigeria digital asset rules and VASP registration, ISA 2025 | Stablecoin features may need registration or a licensed partner |
| FATF Travel Rule (Recommendation 16) | Originator and beneficiary data for crypto withdrawals above the threshold |
| UK GDPR and EU GDPR | If GBP and EUR accounts serve UK or EU residents |
| China PIPL and partner rules | Collecting CNY recipient names and ids |
| PCI DSS | Only if cards are added; card data stays in a provider SDK |
| Apple and Google store rules | In-app account deletion; crypto features require licensing in the regions offered |
| Cross-border transfer of BVN, ID data and images to KYC vendors | Vendor location, transfer basis under NDPA, CBN rules on BVN sharing, consent wording at collection |
| Store data-safety declarations | Play Data safety form and App Store privacy labels must match the section 3 inventory and every SDK added |

---

## 10. Build chunks

Work packages for parallel builders. Each chunk owns its files outright; no two chunks own the same file. A chunk may read any file not owned by a running chunk. A landed chunk's files can be handed to a later chunk (C4 takes over `mock_switches.dart` and the debug screen from C0, and the native window files from C1 once C1 lands).

### 10.1 Integrator-owned files

Owned by the integrator (the coordinating session). Each chunk ends its report with the exact lines to add; the integrator applies them right after the chunk lands, before on-device checks.

`lib/main.dart`, `lib/initialize.dart`, `lib/core/router/modules.dart`, `lib/core/router/app_module.dart`, `lib/core/data/data_module.dart`, `pubspec.yaml`, `README.md`.

Integrator task from the audit (D15): make `ZlData.register()` branch on `ZlEnv.usesMocks` and throw in release when a repository has no real implementation; have `main.dart` read `ZlEnv` and show `StartupErrorApp` on that failure. Do it once C1 lands.

### 10.2 Rules for every chunk

- No code comments (repo rule), no em dashes, `Zl` prefix, absolute `package:zolan/...` imports, durations from `ZlMotion`, colours and type from the theme.
- No client policy: no limits, tiers, thresholds or cool-down lengths. Render what the (mock) server returns; fail closed when it returns nothing.
- New user-facing strings go in the chunk's own copy file and are flagged in the report as needing design copy.
- Every security branch has a `MockSwitches` value; C4 owns `mock_switches.dart` and adds the remaining switches, other chunks read them.
- PIN entry is `lib/design/widgets/zl_pin_scaffold.dart` (7abd3c4). `account_pin_pad.dart`, `login_pin_view.dart` and `signup_pin_pad.dart` no longer exist; chunks needing a PIN use `ZlPinScaffold` read-only.
- `flutter analyze` clean before reporting.
- Report: files changed, integrator lines, how each "done means" was checked, anything not done.

### 10.3 Landed and in-progress chunks

#### C0 · Error contract and mock harness · P0 · **Landed** (027510c)

- **Owned:** `lib/core/data/zl_api_exception.dart`, `lib/core/data/mock_latency.dart`, `lib/core/data/mock_switches.dart`, `lib/core/router/debug_module.dart`, `lib/core/router/debug_routes.dart`, `lib/view/debug/security_switches_screen.dart`, `lib/view/debug/debug_entry.dart`, `lib/core/copy/debug_copy.dart`.
- **Handover:** `mock_switches.dart`, `security_switches_screen.dart` and `debug_copy.dart` pass to C4, which adds the remaining switches. The rest stays read-only for later chunks.

#### C1 · Platform, config and storage · P0 · **In progress** (definition from e4ad14d, scope unchanged)

- **Goal:** S1, secure store part of S2, `ZlLog` (S14), backup exclusion and signing guard (S19), screen blocking, iOS snapshot cover and capture channel (S11). Screen blocking is per screen via `ZlSecureWindow.acquire/release`, not app-wide `FLAG_SECURE`.
- **Owns:** `lib/core/config/zl_env.dart` (new), `lib/view/common/startup_error_app.dart` (new), `lib/core/copy/startup_copy.dart` (new), `lib/core/security/zl_secure_store.dart` (new), `lib/core/security/zl_secure_window.dart` (new), `lib/core/log/zl_log.dart` (new), `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/data_extraction_rules.xml` (new), `android/app/src/main/res/xml/backup_rules.xml` (new), `android/app/src/main/res/xml/network_security_config.xml` (new), `android/app/src/main/kotlin/com/zolan/mobile/MainActivity.kt`, `android/app/build.gradle.kts`, `ios/Runner/SceneDelegate.swift`, `ios/Runner/AppDelegate.swift`.
- **Reads only:** `OGO/lib/core/config/app_env.dart`, `CORE/net/secure_token_store.dart`, `CORE/net/log_interceptor.dart`.
- **Creates:** `ZlEnv`, `StartupErrorApp`, `ZlTokenStore` and `ZlSecureStore` (`hydrate`, `save`, `readRefreshToken`, `clear`, `read/write/delete/wipe`), `ZlSecureWindow` (`protectApp`, `acquire/release`, `setCoverEnabled`, `isCaptured`), `ZlLog` with the redaction set.
- **Integrator lines:** `if (ZlEnv.isMissingLiveConfig) runApp(const StartupErrorApp())` branch in `main.dart`; `await ZlSecureStore.instance.hydrate()` and `await ZlSecureWindow.protectApp()` in `initialize.dart`.
- **Depends on:** nothing.
- **Done means:** analyze clean; Android emulator: screenshot is black on a screen holding `acquire()`; iOS simulator: app switcher shows the cover; release build on Android with `--dart-define=BASE_URL=http://example.com` opens the startup error; `assembleRelease` fails without release signing env; reinstall clears stored tokens.
- **Handover after it lands:** `MainActivity.kt`, `AppDelegate.swift`, `SceneDelegate.swift` and `zl_secure_window.dart` pass to C4 for the 2026-11-14 decisions (recents, blur, screenshot notice, clipboard channel, tapjacking, keyboard extensions). The manifest, XML resources, `build.gradle.kts`, `zl_env.dart`, `zl_secure_store.dart` and `zl_log.dart` stay C1's, read-only for others.

#### C8 · Device list on mocks · P1 · **In progress** (definition from e4ad14d, one required correction)

- **Goal:** S8 client side (now E5 device list).
- **Owns:** `lib/core/data/device_repository.dart`, `lib/model/account/trusted_device.dart`, `lib/controller/account/devices_controller.dart`, `lib/view/account/devices_screen.dart`, `lib/core/copy/device_copy.dart` (all new), `lib/core/router/account_routes.dart`, `lib/core/router/account_module.dart`.
- **Reads only:** `ZlSecureStore` (device id), `MockSwitches`, `ZlPinScaffold` (replaces the removed `account_pin_pad.dart`), `lib/design/widgets/*`.
- **Creates:** `DeviceRepository` (`list`, `revoke(id, pin)`, `revokeOthers(pin)`), `AccountRoutes.devices`.
- **Required correction (policy leak):** `lib/core/copy/device_copy.dart:7` ("Sending limits are lower on a new device for 24 hours.") invents policy. The device screen renders a message provided by the server (a `notice` field on the device list response, mocked from `MockSwitches.isNewDevice`); no limit or duration in copy.
- **Integrator lines:** register `DeviceRepository` mock in `data_module.dart`.
- **Depends on:** C0 (C1 for the device id).
- **Done means:** analyze clean; `/account/security/devices` lists the current device first with a badge and two mock others; revoking asks for the PIN and removes the row; revoking the current device is not offered; the new-device message appears only when the mock returns one.

### 10.4 Chunks still to build

#### C2 · Session hub and auth routing · P0

- **Goal:** E1, E8 client side, the hub side of D10.
- **Owns:** `lib/core/security/zl_session_hub.dart` (new), `lib/controller/auth/session_controller.dart`, `lib/core/data/session_repository.dart`, `lib/core/data/mock_account_store.dart`, `lib/core/router/router.dart`, `lib/view/auth/splash_screen.dart`, `lib/view/account/logout_sheet.dart`, `lib/controller/account/delete_account_controller.dart`, `lib/view/account/delete_account_screen.dart`, `lib/core/copy/session_copy.dart` (new).
- **Reads only:** C0, C1 outputs, `ZlPinScaffold`, `ZlFieldSensitivity` (C10, if landed), route constants.
- **Creates:** `ZlSessionHub` (`end`, `ended`, `generation`, `register`); router `redirect` with `from`; `SessionRepository.deleteAccount({required String pin})`, `logoutEverywhere()`; mock `verifyPin` checks the stored PIN and counts attempts against `MockSwitches.pinLockAfter`; mock session persists when `persistSession` is on; the delete "other reason" field opts into `free` once C10 lands (otherwise left for a follow-up).
- **Integrator lines:** `Get.put(ZlSessionHub(...), permanent: true)` before `SessionController` in `app_module.dart`; `MockLatency.onSessionEnd = hub.endFor`; hub teardown `tokens` registered to `ZlSecureStore.clear`.
- **Depends on:** C1.
- **Done means:** analyze clean; `revokeNext` from Home, Wallet detail and the payment PIN screen lands on login with the reason and back cannot return; signed out, `context.go('/payment/bank/pin')` lands on login; delete asks for the PIN, wrong PIN shows the error, success wipes and lands on login; `persistSession` relaunch lands on PIN unlock.

#### C4 · Screen, clipboard and native hardening · P0

- **Adjusted after the Fable re-check (2026-11-14).** Already built in C1, do not rebuild: Android 13+ `setRecentsScreenshotEnabled(false)` and `FLAG_SECURE` app-wide on 12 and below (`MainActivity.kt`), `filterTouchesWhenObscured` on the decor view, the iOS blur cover on entering the background (on by default, independent of Dart, `AppDelegate.swift`), the iOS screenshot notification and `ZlSecureWindow.screenshotTaken`, iOS `isCaptured` events, and the third-party keyboard block. The `SceneDelegate.swift` handover is not needed. C4 keeps: the visibility-based `ZlCaptureShield` with route and branch visibility, the screenshot notice UI, `debugForceCaptured` and its mock switches, the clipboard channel on both platforms and `ZlClipboard`, PIN buffer clearing, shield placements and the address check. C4 also owns one fix in `lib/core/security/zl_secure_window.dart`: `isCaptured` and `screenshotTaken` each become a single shared broadcast stream (today every access calls `receiveBroadcastStream()`, so a second listener replaces the first and any cancel silences all of them); `isCaptured` replays its latest value to new listeners.
- **Known side effects to accept or tune:** `filterTouchesWhenObscured` makes the app ignore taps while screen dimmer or chat bubble overlays are drawn; the keyboard block also applies to free-text fields.


- **Goal:** D3 (visibility-based shield and the 2026-11-14 platform decisions), D4 (native clipboard), D16 (tapjacking, keyboard extensions), deposit address format check (D13), and the remaining mock switches.
- **Owns:**
  - New: `lib/design/widgets/zl_capture_shield.dart`, `lib/core/security/zl_clipboard.dart`, `lib/core/security/zl_route_visibility.dart` (the `RouteObserver` instances and helpers), `lib/core/validation/zl_validation.dart` (shared result type), `lib/core/validation/zl_crypto_address.dart`.
  - Existing: `lib/design/widgets/zl_pin_scaffold.dart`, `lib/design/widgets/zl_keypad.dart`, `lib/view/wallet/widgets/account_details_body.dart`, `lib/view/wallet/account_details_screen.dart`, `lib/view/wallet/wallets_screen.dart`, `lib/view/home/transaction_detail_screen.dart`, `lib/core/router/shell_module.dart` (attach branch observers).
  - Handed over from C1 after it lands: `android/app/src/main/kotlin/com/zolan/mobile/MainActivity.kt`, `ios/Runner/AppDelegate.swift`, `ios/Runner/SceneDelegate.swift`, `lib/core/security/zl_secure_window.dart`.
  - Handed over from C0: `lib/core/data/mock_switches.dart`, `lib/view/debug/security_switches_screen.dart`, `lib/core/copy/debug_copy.dart`.
- **Reads only:** `ZlLog`, `lib/model/wallet/wallet.dart`, `lib/core/router/router.dart` (C2 owns; the root observer is passed in by the integrator).
- **Creates:**
  - `ZlCaptureShield({required Widget child})`, acquiring only while its route is current, its branch active and the app foregrounded; PIN buffer cleared on submit, error, dispose and background inside `ZlPinScaffold`.
  - `ZlSecureWindow` additions: `screenshotTaken` stream (iOS), `debugForceCaptured`.
  - Native: Android 13+ `setRecentsScreenshotEnabled(false)`, Android 12 and below `FLAG_SECURE` app-wide, `filterTouchesWhenObscured` on the Flutter view, clipboard channel with the sensitive extra; iOS blur view on entering the background (on by default), screenshot notification, `isCaptured` events, keyboard extensions refused, clipboard `localOnly` plus `expirationDate`.
  - `ZlClipboard.copySensitive` with no read-back.
  - `MockSwitches.forceCaptured`, `deniedActions` (keyed by a `MockMoneyAction` enum), `permissionsUnavailable`, shown on the switches screen.
- **Integrator lines:** pass `ZlRouteVisibility.rootObserver` to `GoRouter(observers: ...)` (in `router.dart`, owned by C2: hand the line to C2 if C2 has not landed, otherwise the integrator applies it).
- **Depends on:** C1 landed (handover).
- **Done means:** analyze clean; all five PIN screens still work; Android 13+ emulator: screenshot black on PIN, Wallets, Account details and Transaction detail, normal on Rates and Account home, and normal on another tab after leaving Home; recents shows no thumbnail; iOS simulator: `forceCaptured` hides shielded values; a mock address that does not match its network shows an error instead of the QR; copying an account number never triggers a paste prompt. Needs a real device (noted in the report, not blocking): native `isCaptured` during recording, the screenshot notice, the app-switcher blur, the Android clipboard sensitive preview, the overlay touch filter.

#### C10 · Data protection layer · P0

- **Goal:** D5 (field defaults), D6 (signup and forgot), D7, D9 (receipts), D10 (`ZlUserScope`). No encrypted box (D2 is P1, when first needed).
- **Owns:** `lib/core/security/zl_temp_files.dart` (new), `lib/core/security/zl_user_scope.dart` (new), `lib/design/widgets/zl_text_field.dart`, `lib/design/widgets/zl_text_area.dart`, `lib/design/widgets/zl_otp_input.dart`, `lib/design/widgets/zl_phone_field.dart`, `lib/design/widgets/zl_amount_input.dart`, `lib/controller/auth/signup_controller.dart`, `lib/controller/auth/forgot_controller.dart`, `lib/model/auth/signup_draft.dart`, `lib/view/home/widgets/home_format.dart`, `lib/core/data/transaction_repository.dart` (mock statement path into `ZlTempFiles`), `lib/controller/account/statement_controller.dart`.
- **Does not edit views.** Fields that should keep suggestions opt into `free` in the chunk that owns the screen: payment description (`lib/view/payment/payment_review_screen.dart:103`, C7), delete "other reason" (`delete_account_screen.dart`, C2).
- **Reads only:** `ZlSecureStore`, `ZlSessionHub`, `ZlLog`.
- **Creates:** `ZlFieldSensitivity` with safe defaults (`free` never the default); `ZlTempFiles.track/deleteAfter/purge`; `ZlUserScope.register/resetAll`; minimal receipt text; `SignupDraft.toJson` without `password`.
- **Integrator lines:** `ZlTempFiles.purge()` on cold start in `initialize.dart`; hub teardowns `userScope` and `tempFiles`.
- **Depends on:** C1, C2.
- **Done means:** analyze clean; on a device keyboard, BVN, account number and name fields show no suggestions and the password field none at all; statement share works and leaves no file in `zolan_tmp`; after logout and login as another mock user no previous name, recipient or amount appears on any screen; shared receipt text has a masked counterparty and no note.

#### C3 · App lock and biometrics · P0 (biometric unlock P1)

- **Resume gap (from the Fable re-check):** the iOS blur cover lifts when the app becomes active, before the lock redirect paints. C3 must make sure no sensitive frame shows on resume (show the lock surface before the cover lifts, or keep the cover until the lock screen has painted).

- **Goal:** E2, D6 for the login and change-PIN controllers.
- **Owns:** `lib/core/security/zl_app_lock.dart` (new, includes `ZlLockPolicy` constants), `lib/core/security/zl_biometrics.dart` (new), `lib/controller/auth/login_controller.dart`, `lib/view/auth/login_pin_screen.dart`, `lib/controller/account/security_controller.dart`, `lib/view/account/security_screen.dart`, `lib/view/account/support_screen.dart` (`pauseFor` around `launchUrl`), `lib/core/copy/lock_copy.dart` (new).
- **Reads only:** `SessionController`, `ZlSessionHub`, `ZlSecureStore`, `ZlSecureWindow`, `ZlUserScope` (C10), `MockSwitches`, `AccountRoutes.devices` (C8).
- **Creates:** `ZlAppLock` (`pauseFor`), `ZlBiometrics`; Security rows "Unlock with biometrics" and "Devices"; secrets cleared after submit and registered with `ZlUserScope`.
- **Integrator lines:** `Get.put(ZlAppLock(...), permanent: true)` after session setup.
- **Depends on:** C1, C2, C8, C10.
- **Done means:** analyze clean; `lockTimeout = 5 s`, background 6 s, resume shows unlock and returns to the same route; under 5 s no lock; Face ID on the iOS simulator unlocks on match and falls back to PIN; opt-in survives relaunch with `persistSession`; `pinLockAfter = 2` forces logout; opening Support's external link and returning within the pause does not lock.

#### C5 · Money permissions, guard, remote config, integrity response · P0

- **Goal:** E3, E5 framework, E7.
- **Owns:** `lib/core/guards/zl_money_guard.dart`, `lib/core/guards/zl_money_nav.dart`, `lib/core/guards/zl_denial_presenter.dart`, `lib/model/common/money_permissions.dart`, `lib/core/data/permissions_repository.dart`, `lib/core/data/config_repository.dart`, `lib/model/common/app_config.dart`, `lib/core/services/zl_remote_config.dart`, `lib/core/security/zl_device_signals.dart`, `lib/core/security/zl_integrity_policy.dart`, `lib/view/common/update_gate.dart`, `lib/core/copy/guard_copy.dart` (all new); call sites `lib/view/home/home_screen.dart`, `lib/view/wallet/wallet_detail_screen.dart`, `lib/view/rates/rates_screen.dart`, `lib/view/payment/payment_home_screen.dart`, `lib/view/wallet/add_money_screen.dart`.
- **Reads only:** `OGO/lib/core/guards/*`, `lib/view/home/widgets/home_verify_sheet.dart`, `ZlCaptureShield` (C4), `MockSwitches` (C4 adds `deniedActions` and `permissionsUnavailable`), `ZlApiException`.
- **Creates:** `MoneyPermissions`, `GuardedAction`, `ZlMoneyGuard.can/ensure`, `ZlDenialPresenter`, `ZlMoneyNav.*`, `ZlRemoteConfig`, `ZlUpdateGate`, `IntegrityResponse` with `ZlIntegrityPolicy.selected = reportOnly` and one switch branch per response. Wraps Home, Wallet detail and Add money in `ZlCaptureShield`.
- **Integrator lines:** register `PermissionsRepository` and `ConfigRepository` mocks in `data_module.dart`; `Get.put` for `ZlRemoteConfig`, `ZlDeviceSignals`, `ZlMoneyGuard` in `app_module.dart`; wrap the router child with `ZlUpdateGate` in `main.dart`.
- **Depends on:** C0 (landed), C4.
- **Done means:** analyze clean; the client KYC rule in `home_screen.dart` is gone; `deniedActions = {send: kycRequired}` shows the same verify sheet from Home, Wallet detail, Rates and a Payment channel; `permissionsUnavailable` blocks money actions with a retry state while balances stay visible; `disabledChannels = {alipay}` disables the row; `forceUpdate` shows the gate on launch and resume; changing `ZlIntegrityPolicy.selected` to each value with `deviceIntegrity = compromised` produces the matching branch; the money-route grep finds no direct pushes outside `lib/view/payment/` and `ZlMoneyNav`.

#### C6 · Money pipeline · P0

- **Goal:** E4 (PIN in request, step-up when the server asks), D13 (keys bound to payload and persisted while pending, minor units, preview, payee repository, no client credit).
- **Owns:** `lib/core/security/zl_step_up.dart` (new), `lib/design/widgets/zl_pin_sheet.dart` (new, built on `ZlPinScaffold` read-only), `lib/core/services/zl_money_intent.dart` (new), `lib/core/data/payee_repository.dart` (new), `lib/model/payment/payment_preview.dart` (new, includes `ServerNotice`), `lib/core/copy/step_up_copy.dart` (new), `lib/model/common/money.dart`, `lib/core/format/money_format.dart`, `lib/model/payment/payment_result.dart`, `lib/core/data/wallet_repository.dart`, `lib/core/data/mock_ledger.dart`, `lib/core/services/payment/payment_service.dart`, `lib/controller/payment/payment_controller.dart`, `lib/view/payment/payment_pin_screen.dart`, `lib/view/payment/payment_success_screen.dart`, `lib/view/payment/payment_failed_screen.dart`, `lib/controller/wallet/convert_controller.dart`, `lib/view/wallet/convert_screen.dart`, `lib/view/wallet/convert_success_screen.dart`, `lib/controller/wallet/add_money_controller.dart`, `lib/core/router/payment_module.dart`, `lib/core/router/wallet_module.dart`.
- **Must stay source compatible:** `Money(double, currency)` and `.amount` keep working, so `lib/view/home/widgets/home_format.dart` (C10), `lib/design/widgets/zl_transaction_row.dart`, `lib/view/wallet/widgets/wallet_transaction_row.dart`, `lib/view/account/widgets/account_transaction_row.dart` and `lib/view/payment/payment_amount_screen.dart` compile without edits. C6 does not own them.
- **Reads only:** `ZlPinScaffold`, `ZlCaptureShield` (C4), `ZlSecureStore`, `MockSwitches`, `ZlApiException`, `CORE/net/idempotency_key.dart`, `OGO/lib/core/services/wallet/*`.
- **Creates:** `TransactionAuth` and `ZlStepUp.authorise`; `ZlMoneyIntent` (persists the pending key, fingerprint and preview id in `ZlSecureStore`; on launch a pending key triggers `transferByKey`); `Money.minor`, `Money.parse`; `WalletRepository.preview(...)`, `send({previewId, auth, idempotencyKey})`, `transferByKey`, `convert({quoteId, auth?, idempotencyKey})`, `createAccountDetails(currency, {String? bvn})`; `PaymentStatus.pending`, `pinLocked`, `rateLimited`, `stepUpRequired`; `PaymentController.preview` exposing server amounts, payee name and notices for C7. The mock preview emits `firstPayment` and `newDeviceCoolingOff` notices from `MockSwitches`, standing in for the server. Wraps Payment success and Convert success in `ZlCaptureShield`.
- **Integrator lines:** register `PayeeRepository` mock in `data_module.dart`; call `ZlMoneyIntent.resumePending()` after session restore.
- **Depends on:** C0 (landed), C1, C4.
- **Done means:** analyze clean; `send` without `TransactionAuth` does not compile; no `verifyPin` call remains in the send path; `timeoutAfterCommit` shows pending then success with exactly one ledger entry; killing the app on the pending screen and relaunching resumes the status check and still yields one entry; editing the amount after a failure uses a new key; `stepUpRequired` on convert opens the PIN sheet; `0.1 + 0.2` style NGN sums show exact kobo; the five source-compatible files are untouched.

#### C7 · Format validators and review rendering · P0

- **Goal:** D13 format checks (BVN, NUBAN length and digits, CNY, IBAN P1), E6 rendering, BVN fix, payment description opt-in.
- **Owns:** `lib/core/validation/zl_bvn.dart`, `lib/core/validation/zl_nuban.dart`, `lib/core/validation/zl_iban.dart`, `lib/core/validation/zl_cny_payout.dart`, `lib/design/widgets/zl_server_notice.dart`, `lib/core/copy/payment_safety_copy.dart` (all new), `lib/view/payment/recipient_details_screen.dart`, `lib/view/payment/payment_review_screen.dart`, `lib/controller/wallet/account_request_controller.dart`, `lib/view/wallet/get_account_screen.dart`, `lib/controller/wallet/wallet_controller.dart`.
- **Reads only:** `PaymentController`, `PayeeRepository`, `WalletRepository` (C6), `ZlValidation` (C4), `ZlFieldSensitivity` (C10), `lib/model/payment/*`.
- **Creates:** validators returning `ZlValidation` (NUBAN: 10 digits only; no check digit, payee resolve is the authority); `ZlServerNotice`; review shows server amounts, read-only server payee name and notices; blocking notices disable continue; the description field (`payment_review_screen.dart:103`) uses `ZlFieldSensitivity.free`.
- **Integrator lines:** none.
- **Depends on:** C4, C6, C10.
- **Done means:** analyze clean; a 10-digit BVN cannot submit and an 11-digit BVN reaches the mock repository; a 9-digit or non-numeric account number shows an inline error before lookup; `payeeName = mismatch` blocks continue; `isNewDevice` shows the mock server's notice on review; no notice appears without one in the mock preview; the description field keeps keyboard suggestions.

#### C9 · Security CI and release scripts · P0

- **Goal:** section 6.4, the D15 build items (obfuscation, enforced lockfile, pinned Flutter version).
- **Owns:** `tool/security_check.sh`, `tool/build_release.sh`, `tool/security_allowlist.txt`, `.fvmrc` or the equivalent pin file (all new), `analysis_options.yaml`.
- **Reads only:** everything.
- **Depends on:** all other chunks landed.
- **Done means:** `bash tool/security_check.sh` exits 0 on main; adding a `Clipboard.setData` in a view, a `print(`, a raw `TextField(` in a view (but not `ZlTextField(`), an `http://` URL in `lib`, or a direct `context.push(WalletRoutes.convert)` each makes it exit non-zero; the manifest's `xmlns` and the plist DOCTYPE do not trigger the cleartext check.

### 10.5 Order

```
In progress: C1, C8
Wave 2: C2 (C1)   C4 (C1 landed, handover)               parallel
Wave 3: C10 (C1,C2)   C5 (C4)   C6 (C1,C4)                parallel
Wave 4: C3 (C1,C2,C8,C10)   C7 (C4,C6,C10)                parallel
Wave 5: C9 (all)
```

C2 to C7 touch `lib/view/account`, `lib/view/payment`, `lib/view/wallet` or `lib/view/home`; dispatch them only when no device verifier is editing those folders.

Phase B (API client with https enforcement, real repositories) and Phase C (pinning, attestation, biometric signing, crash SDK) are not chunked: they need the contract in 4.1 agreed and the pinning mechanism chosen first.
