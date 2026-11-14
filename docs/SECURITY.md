# Zolan security plan

How we build the safety and security systems for Zolan, in what order, and how we keep them working as the app grows. This is a plan: nothing here exists in code yet unless a file path says so.

Path shorthands used below:

| Short | Absolute path |
|---|---|
| `lib/...`, `android/...`, `ios/...` | `/Users/lukasio/StudioProjects/zolan-mobile/...` |
| `OGO/` | `/Users/lukasio/SigmaProjects/Sanga/OgoDrop-mobile/` |
| `CORE/` | `/Users/lukasio/SigmaProjects/Sanga/sanga-ride-building-blocks/packages/sanga_ride_core/lib/src/` |

Priorities: **P0** before any real money moves, **P1** before public launch, **P2** later. Anything legal or regulatory, and any guess about a package or platform behaviour, is marked **to verify**.

---

## 1. Where we are today

### 1.1 What exists

| Area | Current behaviour | Evidence |
|---|---|---|
| Boot | `GetStorage.init()` then every module's `bind()`. No env config, no secure storage, no lifecycle observer. | `lib/initialize.dart`, `lib/main.dart` |
| Session state | `AuthStatus { unknown, onboardingRequired, signedOut, locked, signedIn }`. `lock()` exists but nothing calls it. | `lib/controller/auth/session_controller.dart` |
| Cold start | Splash maps status to a route once. A restored session lands on `locked` and goes to `/login/pin`. | `lib/view/auth/splash_screen.dart:33` |
| Routing | One `GoRouter` with no `redirect` and no `refreshListenable`. Any route, including `/payment/:channel/pin`, is reachable whatever the session state. | `lib/core/router/router.dart` |
| Data | Every repository is an interface plus a `Mock*` that keeps state in memory. The mock session resets each launch. | `lib/core/data/*`, `lib/core/data/data_module.dart` |
| Errors | `ZlApiException(message)` only. No error code, so the app cannot tell "wrong PIN" from "session revoked" from "rate limited". | `lib/core/data/zl_api_exception.dart` |
| PIN for transfers | The service calls `verifyPin(pin)` and then, as a second call, `send(...)` with no PIN or proof. | `lib/core/services/payment/payment_service.dart:76-79` |
| Duplicate sends | `_attemptKey = DateTime.now().microsecondsSinceEpoch.toString()` set once per flow start, plus an in-memory `_settled` map. | `lib/controller/payment/payment_controller.dart:135`, `lib/core/services/payment/payment_service.dart:74,88` |
| Money type | `Money.amount` is a `double`; amounts are parsed with `double.tryParse`. Repositories take `double amount`. | `lib/model/common/money.dart`, `lib/controller/payment/payment_controller.dart:96`, `lib/core/data/wallet_repository.dart:16-60` |
| KYC gate | Only Home guards Send, Add and Convert (`_guarded`). Wallet detail, Rates and the Payment tab channel list push the same flows without a check. `pending` counts as cleared. | `lib/view/home/home_screen.dart:67-87`, `lib/view/wallet/wallet_detail_screen.dart:167-178`, `lib/view/rates/rates_screen.dart:112`, `lib/view/payment/payment_home_screen.dart:23-25`, `lib/controller/wallet/wallet_controller.dart:70-73` |
| Payee name | The account name "lookup" is computed inside `PaymentService` from `PaymentDirectory`, not from a repository. No server contract exists. | `lib/core/services/payment/payment_service.dart:49-54` |
| BVN | Accepted at 10 or 11 digits, and never passed on: `createAccount(currency)` drops it. | `lib/controller/wallet/account_request_controller.dart:11-31` |
| Deposits | `WalletRepository.deposit(...)` lets the client credit a wallet ("I've paid" button). | `lib/core/data/wallet_repository.dart:25`, `lib/controller/wallet/add_money_controller.dart:69` |
| Clipboard and share | Account numbers and wallet addresses are copied with plain `Clipboard.setData` and never cleared. | `lib/view/wallet/widgets/account_details_body.dart:14-21` |
| Security settings | "PIN login" toggle is an in-memory `RxBool`, not persisted, not read by anything. | `lib/controller/account/security_controller.dart:15`, `lib/view/account/security_screen.dart:38-41` |
| Delete account | Typing the keyword is enough; no PIN or password re-check. | `lib/controller/account/delete_account_controller.dart:26-40` |
| Packages already in | `flutter_secure_storage ^10.3.4`, `local_auth ^3.0.2` (both unused), `share_plus`, `image_picker`, `url_launcher`. | `pubspec.yaml` |
| Android | `MainActivity` is a `FlutterFragmentActivity` (good for `local_auth`). No `allowBackup`, no `dataExtractionRules`, no network security config, no `FLAG_SECURE`. Release is signed with the **debug** key. | `android/app/src/main/kotlin/com/zolan/mobile/MainActivity.kt`, `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts:36` |
| iOS | No ATS exceptions (good). Face ID, camera and photo usage strings present. No app switcher cover. | `ios/Runner/Info.plist:33-37`, `ios/Runner/SceneDelegate.swift` |
| Logging | No `print`/`debugPrint` in `lib` today. `flutter_lints` (includes `avoid_print`) is on. | `analysis_options.yaml` |
| Docs drift | README says "PIN: any four digits pass"; the PIN is 6 digits since bd709bf, but the mock still accepts 4 (`^(\d{4}|\d{6})$`). Mock `verifyPin` ignores the stored PIN, so lockout cannot be exercised. | `README.md`, `lib/core/data/session_repository.dart:148,225` |

### 1.2 Biggest risks in the current code

1. **Transfer authorisation is split in two calls.** If the API mirrors `verifyPin` then `send`, the send endpoint is unprotected and the PIN check is a client formality. `lib/core/services/payment/payment_service.dart:76-79`.
2. **Idempotency key is not tied to the payload.** After a failed send the user can go back, change amount or recipient, and resubmit under the same key; a real server will either replay the old result or reject. The key is also timestamp based, not random. `lib/controller/payment/payment_controller.dart:135`.
3. **Money as `double`.** Floating point amounts will drift on fees, FX and NGN kobo. `lib/model/common/money.dart`.
4. **No central route or action guard.** KYC gating lives in one screen; three other entry points skip it. No router redirect means session end or lock cannot force navigation. `lib/core/router/router.dart`, `lib/view/home/home_screen.dart:67`.
5. **No app lock, no screenshot or app switcher protection.** Balances, account numbers and PIN entry are visible in recents and screenshots. `lib/controller/auth/session_controller.dart` (`lock()` unused).
6. **Client-side credit and client-side name lookup** would become real vulnerabilities if copied into API implementations. `lib/core/data/wallet_repository.dart:25`, `lib/core/services/payment/payment_service.dart:49`.
7. **Release signing uses the debug key** and there are no obfuscation flags or backup exclusions. `android/app/build.gradle.kts:36`, `android/app/src/main/AndroidManifest.xml`.

---

## 2. Threat model

### 2.1 Assets

| Asset | Where it lives | Why it matters |
|---|---|---|
| Wallet balances (NGN, USD, GBP, EUR, USDT, USDC) | Server ledger | Direct theft target |
| Ability to move money (send, convert, withdraw later) | Transfer endpoints, PIN, biometric key | The thing attackers want |
| Session tokens (access, refresh) | Secure storage on device | Full account access until revoked |
| Transaction PIN and password | User memory; server hash | Step-up factors |
| Device-bound signing key (P1) | Secure Enclave / Android Keystore | Proves "this device, this user, this transfer" |
| PII: name, email, phone, DOB, address, BVN, ID images, selfie | Server; transiently on device during KYC | NDPA obligations, identity theft |
| Beneficiary list (bank accounts, Alipay, WeChat IDs) | Server; cached in controllers | Redirect target for fraud, PII of third parties |
| Local bank account details and stablecoin deposit addresses | Server; shown and copied in app | Swap attacks via clipboard or screen overlays |
| Statements and receipts | Server; exported files; share sheet | Financial PII |

### 2.2 Actors

| Actor | Capability |
|---|---|
| Remote fraudster | Phished credentials, leaked email/password combos, social engineering, SIM swap |
| Thief or nosy person with the unlocked phone | Physical access for minutes, may know the device passcode |
| Malware on Android | Accessibility abuse, overlays, clipboard reads, screen capture |
| Network attacker | Hostile Wi-Fi, corporate TLS interception, rogue CA |
| Reverse engineer | Repackaged APK, Frida hooks, rooted or jailbroken device, emulator farms |
| Scammer who convinces the user | Authorised push payment fraud (user sends willingly) |
| Insider or compromised partner | Abuses admin tools or raw API |
| The app itself | Leaks via logs, crash reports, analytics, backups, notifications, snapshots |

### 2.3 Top threats and the system that answers each

| # | Threat | Main controls (system ids in section 3) |
|---|---|---|
| T1 | Account takeover from reused password | Device binding and new device verification (S8), OTP on new device, cool-down on new device (S4, S10) |
| T2 | SIM swap and OTP interception | Email OTP primary; no SMS-only recovery; password or PIN reset triggers cool-down and alerts (S10); device binding (S8) |
| T3 | Device theft, unlocked phone | App lock on cold start and background timeout (S3), PIN for every money action (S5), remote logout and device revoke (S2, S8) |
| T4 | Malware, overlays, accessibility abuse | `FLAG_SECURE`, capture shield on PIN pad (S11), integrity signal with graded response (S9), signed transfers bound to amount and recipient (S5) |
| T5 | Rooted, jailbroken, emulator, hooked | Integrity signal plus server attestation (S9), graded response in the money guard (S4) |
| T6 | MITM | TLS only, no cleartext, ATS, then SPKI pinning with backup pins (S12) |
| T7 | Replayed or duplicated transfers | Idempotency key bound to payload (S7), server nonce per challenge (S5) |
| T8 | Tampered amount or recipient | Server-side PIN plus transfer in one call, signed payload binds amount and recipient (S5), integer minor units (S13) |
| T9 | Social engineering of payouts | Confirmation of payee name from server, first payment warning, new beneficiary cool-down, scam copy (S10) |
| T10 | Insider or raw API abuse | Server authorisation, rate limits, audit log; app sends device and version headers (S12). Mostly backend, listed for the contract |
| T11 | Leakage via logs, crash reports, analytics | Redacted logger only, PII scrubber before any crash SDK (S14) |
| T12 | Leakage via screenshots, recording, app switcher | `FLAG_SECURE`, iOS snapshot cover, capture shield (S11) |
| T13 | Leakage via clipboard | Sensitive copy with auto-clear, Android sensitive flag (S11) |
| T14 | Leakage via backups | Android backup exclusion, Keychain `this_device` only (S1, S2) |
| T15 | Leakage via notifications | No amounts or account numbers on lock screen payloads (S16) |
| T16 | Malicious deep link or push payload | Allow-listed routes only, server-resolved ids, no action from payload alone (S16) |
| T17 | Lost config or stuck vulnerable build | Force update and per-channel kill switch (S15) |

---

## 3. Systems to build

Naming follows the codebase: `Zl` prefix, `abstract final class` for static holders (like `ZlData` in `lib/core/data/data_module.dart`), GetX controllers and services with constructor-injected repositories, registration in a module's `bind()`, strings in `lib/core/copy/<area>_copy.dart`.

New folders:

| Folder | Holds |
|---|---|
| `lib/core/config/` | `ZlEnv` |
| `lib/core/security/` | Secure store, session hub, app lock, biometrics, step-up, secure window, clipboard, device integrity |
| `lib/core/guards/` | `ZlMoneyGuard`, policy, rules, `ZlMoneyNav` |
| `lib/core/validation/` | Pure validators (NUBAN, BVN, IBAN, crypto address, CNY payout) |
| `lib/core/log/` | `ZlLog` with redaction |
| `lib/core/net/` | API client, interceptors, pinning (API phase) |

### S1. Environment and release config · P0

- **Purpose:** one place for build-time config; release builds refuse unsafe config.
- **Port from OgoDrop:** `OGO/lib/core/config/app_env.dart` (`isMissingLiveConfig` refuses an empty, placeholder or non-https `BASE_URL` in release) and the `StartupErrorApp` branch in `OGO/lib/main.dart:26`.
- **Zolan shape:** `lib/core/config/zl_env.dart`

```dart
abstract final class ZlEnv {
  static bool get isDev;
  static Uri get apiRoot;
  static bool get usesMocks;
  static bool get isMissingLiveConfig;
  static List<String> get pinnedSpkiHashes;
}
```

- `--dart-define` names: `APP_ENV`, `BASE_URL`, `USE_MOCKS`, `PINS` (comma separated base64 SHA-256 SPKI hashes).
- **Differs from OgoDrop:** also refuses release builds with `USE_MOCKS=true`, and `ZlData.register()` must throw in release if mocks are selected. A money app must never ship a mock ledger.
- **Plugs into:** `lib/main.dart` (show `StartupErrorApp` before `initializeZolan()`), `lib/core/data/data_module.dart` (choose mock or API repositories).
- **Backend contract:** none.

### S2. Session and token lifecycle · P0

- **Purpose:** tokens live only in secure storage, refresh is single flight, any session-ending response tears everything down and lands on login.
- **Port from OgoDrop:**
  - `CORE/net/secure_token_store.dart` (Keychain `first_unlock_this_device`, `synchronizable: false`, install marker in GetStorage that deletes Keychain tokens surviving a reinstall).
  - `CORE/runtime/session_hub.dart` (`SessionEndReason`, `register(name, teardown)`, `generation` counter, idempotent `end()`).
  - `CORE/net/token_refresher.dart` (single-flight `_inFlight`, proactive refresh near `exp`, only a definitive refresh rejection ends the session; network errors do not).
  - The 401/403 code mapping in `CORE/net/api_client.dart` (`session_revoked` to `otherDevice`, `account_suspended` to `suspended`).
- **Differs from OgoDrop:**
  - Android: set `AndroidOptions` explicitly rather than relying on plugin defaults (OgoDrop passes none). Which options are right for `flutter_secure_storage` 10.x is **to verify**.
  - Keychain accessibility `when_unlocked_this_device` for Zolan, not `first_unlock_this_device`: the app has no background work that needs tokens while the phone is locked. **To verify** once push and background refresh are designed.
  - Add `SessionEndReason.pinLocked` and `SessionEndReason.deviceRevoked`.
  - Keep refresh tokens out of any in-memory cache longer than the refresh call (OgoDrop caches both in fields).
  - WebSocket auth (if added) must not put the token in the query string as `OGO/lib/core/realtime/phoenix_socket.dart:69` does.
- **Zolan shape:**

```dart
abstract interface class ZlTokenStore {
  String? get accessToken;
  bool get hasSession;
  Future<void> hydrate();
  Future<void> save({required String accessToken, required String refreshToken});
  Future<String?> readRefreshToken();
  Future<void> clear();
}

enum SessionEndReason { loggedOut, expired, revoked, otherDevice, suspended, deleted, pinLocked, deviceRevoked }

class ZlSessionHub extends GetxService {
  int get generation;
  Stream<SessionEndReason> get ended;
  void register(String name, FutureOr<void> Function() teardown);
  Future<void> end(SessionEndReason reason);
}
```

- **Files:** `lib/core/security/zl_secure_store.dart`, `lib/core/security/zl_session_hub.dart`; `SessionController` listens to `ended` and sets `signedOut`.
- **Router:** `lib/core/router/router.dart` gets `refreshListenable` bound to `SessionController.status` and a `redirect` that sends `signedOut` to `/login`, `locked` to `/login/pin?from=<location>`, and blocks every non-auth route until `signedIn`. This is the one place auth is enforced for navigation.
- **Plugs into:** `SessionController.logout()`, `logout_sheet.dart`, `DeleteAccountController.delete()`, splash bootstrap, every API call (through S12).
- **Backend contract:**
  - `POST /auth/refresh` with rotation, refresh token reuse detection revokes the family.
  - `POST /auth/logout` (this device), `POST /auth/logout-all`.
  - Error codes `session_expired`, `session_revoked`, `account_suspended`.
  - Short access token life (proposal: 10 to 15 minutes), refresh bound to device id.

### S3. App lock and privacy cover · P0 (biometric unlock P1)

- **Purpose:** someone holding an unlocked phone cannot open Zolan, and the app switcher never shows balances.
- **OgoDrop has none of this** (no lifecycle lock, no cover; `OGO/lib/core/security/biometric_vault.dart` only probes capability). Build it new.
- **Behaviour:**
  - Cold start with a stored session goes to `locked` (already true today via `restoreSession`).
  - On `AppLifecycleState.paused`, record the time. On `resumed`, if more than the timeout passed (proposal: 60 s, **product decision**), call `SessionController.lock()`; the router redirect sends the user to `/login/pin?from=...` and back after unlock.
  - On `inactive` and `hidden`, show a full cover. iOS needs a native view added in `sceneWillResignActive` because the system snapshot can be taken before Flutter paints. Android relies on `FLAG_SECURE` (S11), which also blanks recents.
  - Biometric unlock with `local_auth` when the user turned it on, PIN fallback always. Changing biometrics on the device turns it off.
  - 5 wrong unlock PINs (count from the server) end the session with `pinLocked`.
- **Zolan shape:**

```dart
class ZlAppLock extends GetxService with WidgetsBindingObserver {
  ZlAppLock(this._session, this._clock, {this.timeout = const Duration(seconds: 60)});
  void pauseFor(Duration window);
}

class ZlBiometrics {
  Future<bool> get isAvailable;
  Future<ZlBiometricKind> get kind;
  Future<bool> authenticate(String reason);
  Future<bool> get isEnabled;
  Future<void> setEnabled(bool value);
}
```

- `pauseFor` exists for flows that leave the app on purpose (camera or photo picker for KYC, `url_launcher` in `lib/view/account/support_screen.dart:50`). `image_picker` is in `pubspec.yaml` but not called yet; whoever wires it must call `pauseFor`.
- **Files:** `lib/core/security/zl_app_lock.dart`, `lib/core/security/zl_biometrics.dart`, native cover in `ios/Runner/SceneDelegate.swift`.
- **Plugs into:** `lib/view/auth/login_pin_screen.dart` and `lib/controller/auth/login_controller.dart` (unlock and return to `from`), `lib/view/account/security_screen.dart` (replace the in-memory "PIN login" toggle with a persisted "Unlock with Face ID / fingerprint" toggle), future picker call sites (call `pauseFor`).
- **Backend contract:** unlock PIN verification `POST /auth/pin/verify` returns `attemptsLeft` and `pin_locked`.

### S4. Money action guard · P0

- **Purpose:** every money action checks the same requirements, from every entry point, and the service refuses if a screen forgot.
- **Port from OgoDrop:** `OGO/lib/core/guards/access_guard.dart` (`can`, `ensure(context, action)`, re-entrancy flag), `guard_policy.dart` (action to requirement map), `requirement_rule.dart` (`met/unmet/unknown`, `refresh`, `recheck`, `resolve(context, action)`). OgoDrop enforces at call sites only (for example `OGO/lib/view/wallet/cash_out_amount_screen.dart:63`).
- **Differs from OgoDrop:**
  - Enforce in three layers: router redirect for session (S2), `ZlMoneyGuard.ensure` at the entry, and `ZlMoneyGuard.can` again inside the service before any money call (throws `ZlApiException` with `ZlErrorCode.guardRefused`).
  - Entries go through one navigation facade, `ZlMoneyNav`, so screens never push money routes directly. A CI grep enforces this (section 5.4).
  - Requirements include risk and config, not just KYC.
- **Zolan shape:** `lib/core/guards/`

```dart
enum GuardedAction { send, convert, addMoney, createAccount, addBeneficiary, exportStatement, withdrawCrypto }

enum Requirement { kycCleared, channelEnabled, appSupported, deviceTrusted, deviceIntact }

class ZlMoneyGuard extends GetxService {
  bool can(GuardedAction action, {PaymentChannel? channel});
  Future<bool> ensure(BuildContext context, GuardedAction action, {PaymentChannel? channel});
}

abstract final class ZlMoneyNav {
  static Future<void> startSend(BuildContext context, {PaymentChannel? channel});
  static Future<void> startConvert(BuildContext context, {Currency? from});
  static Future<void> startAddMoney(BuildContext context, {Currency? currency});
  static Future<bool> startGetAccount(BuildContext context, Currency currency);
}
```

- **Rules:** `KycRule` (from `HomeController.kycStatus`; whether `pending` may send is a **product decision**, today it may), `ChannelEnabledRule` (S15), `AppSupportedRule` (S15), `DeviceTrustRule` (S8), `IntegrityRule` (S9).
- **Plugs into:** replaces `_guarded` in `lib/view/home/home_screen.dart:67`; adds guards to `lib/view/wallet/wallet_detail_screen.dart:167-178`, `lib/view/rates/rates_screen.dart:112`, `lib/view/payment/payment_home_screen.dart:23`, `lib/view/wallet/add_money_screen.dart:59`; services in `lib/core/services/payment/payment_service.dart` and the convert path.
- **Backend contract:** the server enforces the same rules and returns `kyc_required`, `channel_disabled`, `device_unverified`, `device_restricted`, `upgrade_required`. The client guard is UX; the server is the authority.

### S5. Transaction authorisation · P0 (PIN), P1 (device-bound biometric signing)

- **Purpose:** a transfer only happens with fresh proof from the user, verified by the server in the same request that moves the money.
- **P0, PIN in the request:** remove the separate `verifyPin` before `send`. `WalletRepository.send` and `convert` take a `TransactionAuth`, which can only be built by `ZlStepUp`. The server verifies the PIN and executes atomically.
- **P1, biometric signing. Port** `OGO/lib/core/services/wallet/biometric_signing_service.dart`:
  - Hardware ECDSA P-256 key, `setInvalidatedByBiometricEnrollment: true`, enrol `POST /me/biometric-keys` with PIN, `keyId` returned.
  - Per transfer: `POST .../challenge` returns `{nonce, challengeId}`; sign; send `{auth: {type: 'biometric', keyId, challengeId, signature}}`.
  - Handle `biometric_key_revoked`, `pin_required`, `signature_invalid`.
- **Differs from OgoDrop because Zolan moves more money, across borders:**
  - Signed payload binds everything the user approved: `nonce|idempotencyKey|amountMinor|currency|channel|beneficiaryIdOrRecipientHash|payoutCurrency|quoteId`. OgoDrop signs only `nonce|amount|accountId` (`biometric_signing_service.dart:166`).
  - No silent re-enrolment without a biometric prompt (OgoDrop re-enrols with `confirmsPresence: false` at line 135).
  - Challenge expires in 2 minutes and is single use.
  - Above a server-set threshold, or for a first payment to a new beneficiary, the server can require PIN even when biometric is on (`step_up_required` with `methods: ['pin']`).
- **Zolan shape:** `lib/core/security/zl_step_up.dart`

```dart
sealed class TransactionAuth {
  Map<String, Object?> toJson();
}

final class PinAuth extends TransactionAuth { }
final class BiometricAuth extends TransactionAuth { }

class ZlStepUp {
  Future<TransactionAuth?> authorise(BuildContext context, StepUpRequest request);
}
```

- `TransactionAuth` subclasses have library-private constructors so only `ZlStepUp` can mint them; any code path that sends money must have gone through it.
- **Plugs into:** `lib/view/payment/payment_pin_screen.dart`, `PaymentController.submit`, `PaymentService.submit`, convert (`lib/controller/wallet/convert_controller.dart:101`) when the server answers `step_up_required`, delete account (S17), change PIN, add beneficiary (P1).
- **Limits and cool-downs** are server rules surfaced in the app: `limit_exceeded` (with remaining amount), `beneficiary_cooling_off` (with `availableAt`), `new_device_cooling_off`. The app shows them; it never computes them.

### S7. Idempotency and duplicate-send protection · P0

- **Port from OgoDrop:** `CORE/net/idempotency_key.dart` (`IdempotencyKey.newFor(intent)`, `Random.secure()`, header `Idempotency-Key`), the retry rule in `CORE/net/api_client.dart` (mutations retry only with a key), `ApiException.outcomeUnknown` in `CORE/net/api_exception.dart:20`, and the service pattern `_key ??= IdempotencyKey.newFor('cashout')`, cleared only on a definitive outcome.
- **Differs from OgoDrop:**
  - The key is bound to a payload fingerprint. `ZlMoneyIntent` holds `{key, fingerprint}`; if any approved field changes, a new key is minted. OgoDrop keeps the key per service field, which is fine for its single cash-out shape but not for Zolan's editable flow.
  - On `outcomeUnknown` the app shows "Processing" and polls `GET /transfers/by-key/:key`. It never shows "failed" and never re-mints the key.
  - The mirrored body field (`OGO/lib/core/api/idempotency_body_key.dart`) is not needed if the backend reads the header. **Backend decision.**
- **Zolan shape:** `lib/core/services/zl_money_intent.dart`

```dart
class ZlMoneyIntent {
  ZlMoneyIntent(this.intent);
  String keyFor(Object fingerprint);
  void settle();
  void keepForRetry();
}
```

- **Plugs into:** replaces `_attemptKey` in `lib/controller/payment/payment_controller.dart:54,135` and `_settled` in `payment_service.dart`; convert; create account details; add beneficiary.
- **Backend contract:** `Idempotency-Key` on every mutation; server stores key plus request hash for at least 24 hours; same key with a different hash returns `idempotency_conflict`; `GET` by key for status.

### S8. Device trust and binding · P1

- **Purpose:** a password alone is never enough on a new device.
- **Behaviour:**
  - Device id: random 128-bit, created once, stored in secure storage (pattern from OGO `deviceId` in `biometric_signing_service.dart`). Sent as `X-Device-Id`.
  - Login on an unknown device requires email OTP plus PIN, then the device enters a cool-down (proposal 24 h: lower send limit, no new beneficiaries; **product decision**). The user gets an email alert.
  - Account > Security > Devices: list name, platform, last seen, current device badge; revoke one or all others (step-up with PIN).
  - P1 later: App Attest (iOS) and Play Integrity (Android) tokens on login and enrolment. **To verify** cost and availability for Nigerian Play Store users.
- **Files:** `lib/core/data/device_repository.dart`, `lib/model/account/trusted_device.dart`, `lib/controller/account/devices_controller.dart`, `lib/view/account/devices_screen.dart`, route `AccountRoutes.devices`.
- **Backend contract:** `GET /me/devices`, `DELETE /me/devices/:id`, `POST /auth/device/verify`, codes `device_unverified`, `new_device_cooling_off`, push of `session_revoked` to revoked devices.

### S9. Device integrity · P1 (graded response framework P0 with mocks)

- **Purpose:** detect rooted, jailbroken, emulator, debugger and hooking environments and respond in proportion.
- **Detection:** local heuristics plus server attestation (S8). Candidate packages such as `freerasp` or `safe_device` are **to verify** (maintenance, false positives on Nigerian OEM ROMs, licence). Local checks are bypassable, so the server decision (from attestation) is authoritative.
- **Graded response (proposal, product decision):**

| Signal | Response |
|---|---|
| Clean | Normal |
| Emulator or debugger in a release build | Allow viewing and receiving; block send, convert and withdraw; show a banner |
| Rooted or jailbroken | Allow viewing and receiving; send capped and biometric signing disabled (PIN only); banner; server flags the account |
| Hooking or repackaged app detected | End session (`deviceRevoked`), show a blocking screen |

- **Zolan shape:** `lib/core/security/zl_device_integrity.dart`

```dart
enum IntegrityLevel { clean, suspicious, compromised, tampered }

abstract interface class ZlDeviceIntegrity {
  Future<IntegrityLevel> assess();
}
```

- **Plugs into:** `IntegrityRule` in S4; S2 on `tampered`.

### S10. Fraud and abuse UX · P0 (payee name, first payment warning), P1 (rest)

- **Confirmation of payee (P0):** move name lookup out of `PaymentService` into `PayeeRepository.resolve`. The review screen shows the server-returned name as read-only. For manual entry on Alipay or WeChat, where no lookup exists (**to verify** with the payout partner), the user must tick "I have confirmed this name".
- **First payment warning (P0):** the review screen shows a short warning when the beneficiary is new or has never been paid, with a scam checklist. Copy needs design (README rule: strings come from the design).
- **Cool-downs and limits (P1):** show `beneficiary_cooling_off` and `limit_exceeded` with a time or amount, not a generic error.
- **Unusual activity (P1):** server can answer `step_up_required` with `reason: 'unusual_activity'`; the app shows a sheet and requires PIN plus OTP.
- **Rate limit feedback (P0, cheap):** `rate_limited` with `retryAfter` shows "Try again in N minutes" on OTP, login, PIN and payee lookup screens instead of a generic error.
- **After password or PIN reset (P1):** 24 h send cool-down and email alert (**product decision**), because reset is the SIM swap and email takeover path.
- **Files:** `lib/core/data/payee_repository.dart`, `lib/view/payment/payment_review_screen.dart`, `lib/view/payment/recipient_details_screen.dart`.
- **Backend contract:** `POST /payees/resolve {channel, payoutCurrency, bankCode, accountNumber | alipayId | wechatId}` returns `{name, matchConfidence}`; transfer response includes `isFirstPayment`.

### S11. Sensitive screen and clipboard handling · P0 (FLAG_SECURE, iOS cover, capture shield), P1 (clipboard)

- **OgoDrop has none of this** (no `FLAG_SECURE`, no screen protection).
- **Android:** set `FLAG_SECURE` app-wide in release from `MainActivity.kt`. Blocks screenshots, screen recording and recents thumbnails. Receipts stay shareable through the share button. App-wide versus per-screen is a **product decision**; app-wide is recommended because no screen can forget it.
- **iOS:** screenshots cannot be blocked. Do: snapshot cover (S3); listen to `UIScreen.capturedDidChangeNotification` and blank the PIN pad and account details while recording or mirroring; optionally log `userDidTakeScreenshotNotification` (no PII).
- **Capture shield:** `ZlCaptureShield` in `lib/design/widgets/zl_capture_shield.dart`, used inside `ZlKeypad` so every PIN pad (`signup_pin_pad.dart`, `login_pin_view.dart`, `payment_pin_screen.dart`, `account_pin_pad.dart`) is covered without touching each screen.
- **Clipboard (P1):** `ZlClipboard.copySensitive(value, {Duration clearAfter = const Duration(seconds: 60)})` clears only if the clipboard still holds the same value; on Android 13+ marks the clip sensitive through the platform channel. Replaces `copyToClipboard` in `lib/view/wallet/widgets/account_details_body.dart:14`. For future crypto withdrawals, after paste show first 6 and last 6 characters for the user to compare (clipboard hijack defence).
- **Share:** receipts (`lib/view/home/transaction_detail_screen.dart:39`) and account details are user-initiated; fine. Statements exported to `Downloads` (mock path in `lib/core/data/transaction_repository.dart:96`) should go to app storage and the share sheet instead (P1).
- **Platform channel:** `zolan/secure_window` with `protectApp`, `setCoverEnabled`, `isCaptured` stream.

### S12. Network security · P0 (TLS-only client and header contract), P1 (pinning)

- **Port from sanga_ride_core:** `CORE/net/api_client.dart` structure (envelope check even on 2xx, `RetryPolicy` only for keyed mutations, `RequestProfile` timeouts, `validateStatus: (_) => true` with explicit mapping), `CORE/net/log_interceptor.dart` (redaction), `CORE/net/token_refresher.dart`.
- **Port or depend?** Copy into `lib/core/net/` rather than depending on `sanga_ride_core`. Zolan needs pinning, request headers and error codes that do not belong in a shared ride-hailing package, and the package is a private git dependency of another product. **Product owner decision.**
- **Differs from OgoDrop:**
  - Certificate pinning. `CORE` has none (no `SecurityContext`, no `badCertificateCallback`). Zolan pins SPKI SHA-256 hashes: current leaf key, next leaf key, and the issuing intermediate as backup; at least two pins always. Pins come from `ZlEnv.pinnedSpkiHashes`. Rotation: add the next key's pin one release before rotating, keep both for one release after; force update (S15) is the escape hatch. Pinning applies to the API host only, not to KYC provider SDK hosts (**to verify** with the provider).
  - `badCertificate` maps to a distinct `ZlErrorCode.insecureConnection` (OgoDrop folds it into `offline`).
  - Headers: `X-Device-Id`, `X-App-Version`, `X-Platform`, `X-Request-Id`, `Idempotency-Key`.
  - Request signing (HMAC of body with a device key) is **not** planned: TLS plus pinning plus per-transfer signatures (S5) cover the money paths. Revisit if the server team wants it.
  - Android: `network_security_config.xml` with `cleartextTrafficPermitted="false"` and no `127.0.0.1` exception in release (OgoDrop allows it, per its `network_security_config.xml`). iOS: keep ATS default (today's `Info.plist` has no exceptions).
- **Backend contract:** error envelope `{code, message, details}` on every non-2xx and a stable list of `code` values (S20).

### S13. Input and data validation · P0

- **Money:** `Money` stores integer minor units (`int minor`) and parses from strings; never `double` on the wire. Wire format: `{"amount": "12500", "currency": "NGN", "scale": 2}` or decimal strings (**backend decision**). Stablecoins use 6 decimals (**to verify** per token and network).
- **Validators** in `lib/core/validation/`, pure functions returning a `ZlValidation` result:

| Validator | Rule | Priority |
|---|---|---|
| `ZlBvn.check` | exactly 11 digits (fixes `minBvnLength = 10`) | P0 |
| `ZlNuban.check` | 10 digits plus CBN NUBAN check digit against the selected bank code; server name enquiry is authoritative. Algorithm revision for 6-digit institution codes **to verify** | P0 |
| `ZlIban.check` | ISO 13616 mod-97 and country length table (GBP, EUR payouts later) | P1 |
| `ZlCnyPayout.check` | Recipient name in Chinese characters or pinyin as the partner requires, Alipay id is email or mainland mobile, WeChat id format, per-transaction CNY cap. All rules **to verify** with the payout partner | P0 |
| `ZlCryptoAddress.check` | TRON base58check with `T` prefix, EVM `0x` plus EIP-55 checksum, network must match the token's network list | P1 (withdrawals); P0 sanity check before showing a deposit address |
| Amount | `> 0`, `<= balance - fee`, minor unit precision, server min and max per channel | P0 |

- Deposit addresses from the server are shown only if their format matches the declared network (`Wallet.network` in `lib/model/wallet/wallet.dart`); otherwise show an error, not the address.
- **Plugs into:** `lib/view/payment/recipient_details_screen.dart:144-147` (today: digits only, max 19), `lib/controller/wallet/account_request_controller.dart`, `lib/controller/payment/payment_controller.dart`, `lib/view/wallet/widgets/account_details_body.dart`.

### S14. Logging, crash reporting, analytics · P0 (logger), P1 (crash SDK)

- **Port:** redaction set from `CORE/net/api_client.dart:33` (`pin, code, otp, password, token, ...accountNumber`), debug-only body logging (`logBodies: kDebugMode` in `OGO/lib/core/api/api.dart`).
- **Add for Zolan:** `bvn, idNumber, dateOfBirth, address, selfie, document, signature, nonce, challengeId, publicKey, iban, alipayId, wechatId, walletAddress, email, phone`.
- **Do not port** `OGO/lib/core/api/contract_recorder.dart` as is: it writes unredacted request and response bodies to `systemTemp`. If Zolan wants a contract recorder, it runs through the same redactor.
- **Zolan shape:** `abstract final class ZlLog { static void debug(String event, [Map<String, Object?> data]); static void warn(...); static void error(Object error, StackTrace stack); }`. Release builds drop `debug`; all data maps pass the redactor. `print` and `debugPrint` are banned outside `lib/core/log/` (CI grep).
- **Crash SDK rule:** none until the scrubber exists. When added: no user email or phone as user id (use opaque id), strip breadcrumbs of route query params, scrub exception messages through the redactor.
- **Analytics:** event names and coarse values only; no amounts tied to user ids, no recipient data.

### S15. Remote config, kill switch, force update · P0

- **Purpose:** respond to an incident without a store release.
- **Zolan shape:**

```dart
class AppConfig {
  final String minSupportedVersion;
  final String? latestVersion;
  final Set<PaymentChannel> disabledChannels;
  final bool isConvertDisabled;
  final bool isMaintenance;
  final String? notice;
}

class ZlRemoteConfig extends GetxService {
  Rx<AppConfig> get config;
  Future<void> refresh();
}
```

- Fetched on cold start and on resume (at most every 5 minutes). Cached copy used offline, but a cached "disabled" never becomes "enabled" offline.
- `ZlUpdateGate` wraps the app in `lib/main.dart`'s builder and shows a blocking update screen when below `minSupportedVersion` (uses `package_info_plus`, already in `pubspec.yaml`).
- `ChannelEnabledRule` and `AppSupportedRule` in S4 read it. The server also enforces (`channel_disabled`, `upgrade_required`).
- **Backend contract:** `GET /config/app?platform=&version=` (unauthenticated, cacheable).

### S16. Notifications and deep links · P2 (rules apply now)

- No push and no deep links exist yet (`AndroidManifest.xml` has only the launcher intent filter; `Info.plist` has no `CFBundleURLTypes`).
- When added, port `OGO/lib/core/router/deep_link.dart` (allow-listed paths only, ids resolved by the server, links held through onboarding in `PendingLink`).
- Rules: a link or notification can only navigate, never act (no "approve payment" from a tap); money screens reached by link still pass S2 and S4; push payloads carry an id, not amounts, names or account numbers; lock-screen text is generic ("You received money").

### S17. Account deletion and data retention · P0 (step-up), P1 (retention)

- Delete requires PIN (S5) and is refused by the server while balance is non-zero or transfers are pending (`account_has_balance`, `account_has_pending`).
- On success: `ZlSessionHub.end(deleted)` wipes secure store, GetStorage, biometric key (revoke on server first, as `OGO/lib/core/services/auth/session_service.dart` does).
- Retention: AML records kept for the statutory period after closure (Nigeria MLPPA 2022 suggests 5 years, **to verify**); account appears deleted to the user immediately. Apple requires in-app deletion (App Review 5.1.1(v), **to verify** current wording).

### S18. KYC and PII storage · P0

- BVN and ID numbers: sent once over TLS, never stored on device, never logged, shown masked afterwards.
- Fix the dropped BVN: `WalletRepository.createAccountDetails(currency, {String? bvn})` and pass it from `AccountRequestController`.
- ID and selfie images from `image_picker` are temp files: delete after upload; never put in GetStorage. A third-party KYC SDK, when chosen, must be checked for its own data flows (**to verify** at selection).
- Cached profile (`UserProfile`) stays in memory only, as today. If a disk cache is added, it must not include BVN, DOB or address.
- Consent text for BVN use at the point of collection (**to verify** with counsel against CBN BVN rules).

### S19. Release hardening · P0

| Item | Today | Target |
|---|---|---|
| Signing | release uses debug key (`android/app/build.gradle.kts:36`) | Release config from env; build fails if missing (do not copy OgoDrop's fallback to debug signing) |
| Obfuscation | none | `flutter build ... --obfuscate --split-debug-info=build/symbols`, symbols uploaded to the crash tool and archived; OgoDrop's `codemagic.yaml` lacks both, do not copy |
| R8 | default | `isMinifyEnabled = true`, `isShrinkResources = true`, keep rules for plugins (**to verify** per plugin) |
| Backups | default on | `android:allowBackup="false"` plus `dataExtractionRules` excluding everything; Keychain `this_device` items only |
| Debug routes | none yet | Debug screens only behind `if (kDebugMode)` in `lib/core/router/modules.dart`, as OGO does for its gallery (`OGO/lib/core/router/modules.dart:30`) |
| Mocks | always on | Refused in release (S1) |
| Exported components | `MainActivity` exported (needed for launcher) | No other exported components without review |
| Secrets | none in repo | `gitleaks` in CI; no API keys in Dart (they ship in the binary) |
| Dependencies | `pubspec.lock` committed | `osv-scanner --lockfile=pubspec.lock` and `flutter pub outdated` in CI |

### S20. Error code contract · P0

`ZlApiException` gains a code: `ZlApiException(String message, {ZlErrorCode code = ZlErrorCode.unknown, Map<String, Object?> details = const {}})`. Keeping `message` positional keeps every existing `throw const ZlApiException('...')` compiling.

```dart
enum ZlErrorCode {
  unknown, validation, offline, timeout, outcomeUnknown, insecureConnection,
  sessionExpired, sessionRevoked, accountSuspended,
  pinIncorrect, pinLocked, stepUpRequired,
  rateLimited, limitExceeded, beneficiaryCoolingOff, newDeviceCoolingOff,
  deviceUnverified, deviceRestricted, guardRefused,
  kycRequired, channelDisabled, upgradeRequired, maintenance,
  quoteExpired, idempotencyConflict, payeeUnresolved,
  accountHasBalance, accountHasPending,
}
```

Server `code` strings map 1:1 in snake_case.

### 3.21 Backend contract summary (proposal to agree with the API team)

| Need | Endpoint or field |
|---|---|
| Common headers | `Authorization: Bearer`, `X-Device-Id`, `X-App-Version`, `X-Platform`, `X-Request-Id`, `Idempotency-Key` on mutations |
| Error envelope | `{code, message, details}`; `details.attemptsLeft`, `details.retryAfter`, `details.availableAt`, `details.remaining` |
| Tokens | `POST /auth/refresh` (rotating), `POST /auth/logout`, `POST /auth/logout-all` |
| Unlock PIN | `POST /auth/pin/verify` returns `attemptsLeft` or `pin_locked` |
| Devices | `GET /me/devices`, `DELETE /me/devices/:id`, `POST /auth/device/verify` |
| Payee | `POST /payees/resolve` |
| Transfer | `POST /transfers {amount, currency, channel, beneficiaryId \| recipient, payoutCurrency, quoteId, note, auth}`; `GET /transfers/by-key/:key` |
| Convert | `POST /conversions {quoteId, auth?}` with `Idempotency-Key`; `step_up_required` above threshold |
| Biometric (P1) | `POST /me/biometric-keys`, `DELETE /me/biometric-keys/:id`, `POST /transfers/challenge` |
| Config | `GET /config/app` |
| Deletion | `POST /me/delete {auth}` |
| Deposits | **No client credit endpoint.** Deposits arrive from partner webhooks; the app polls or listens. `WalletRepository.deposit` stays mock only |

---

## 4. OgoDrop patterns: port, adapt, or do differently

| OgoDrop piece | Path | Zolan decision |
|---|---|---|
| `SecureTokenStore` with install marker | `CORE/net/secure_token_store.dart` | **Port**, add explicit Android options, `when_unlocked_this_device` (to verify) |
| `SessionHub` with generation and teardowns | `CORE/runtime/session_hub.dart` | **Port**, add `pinLocked`, `deviceRevoked` |
| `SessionExpiry` push over stack, resume for same user | `OGO/lib/core/services/session_expiry.dart` | **Adapt**: Zolan uses a router redirect with `from` instead of pushing over the stack; money flows restart rather than resume |
| `TokenRefresher` single flight | `CORE/net/token_refresher.dart` | **Port** |
| `AccessGuard`, `guard_policy`, `RequirementRule` | `OGO/lib/core/guards/` | **Port and extend**: three layers, `ZlMoneyNav`, risk and config rules |
| `BiometricVault` | `OGO/lib/core/security/biometric_vault.dart` | **Adapt** into `ZlBiometrics`, which also authenticates for app unlock (OgoDrop never calls `authenticate`) |
| `BiometricSigningService` | `OGO/lib/core/services/wallet/biometric_signing_service.dart` | **Port with changes** (P1): bind idempotency key, currency, channel, recipient and quote; no silent re-enrol |
| `IdempotencyKey` and keyed retries | `CORE/net/idempotency_key.dart`, `CORE/net/api_client.dart` | **Port**, bind to payload fingerprint, add status-by-key |
| `IdempotencyBodyKey` | `OGO/lib/core/api/idempotency_body_key.dart` | Only if the backend needs the body field |
| `RedactedLogInterceptor` | `CORE/net/log_interceptor.dart` | **Port**, extend key list |
| `ContractRecorder` | `OGO/lib/core/api/contract_recorder.dart` | **Do differently**: redact before writing, or skip |
| `AppEnv` release refusal | `OGO/lib/core/config/app_env.dart` | **Port**, also refuse mocks in release |
| Deep link allow-list | `OGO/lib/core/router/deep_link.dart` | **Port** when links arrive |
| Gallery only in debug | `OGO/lib/core/router/modules.dart:30` | **Port** pattern for the debug switches screen |
| No pinning, no FLAG_SECURE, no app lock, no integrity checks, no obfuscation, debug-sign fallback | `CORE/net/`, `OGO/android/...`, `OGO/codemagic.yaml` | **Do differently**: Zolan builds all of these |

---

## 5. Keeping it going

### 5.1 Security checklist for every feature

A builder answers each line in the PR description. "N/A" needs a reason.

1. **Money action?** Entry goes through `ZlMoneyNav`, the action is in `GuardedAction`, and the service calls `ZlMoneyGuard.can` before the repository.
2. **Moves or commits money?** Repository method takes `TransactionAuth` and an idempotency key from `ZlMoneyIntent`; amounts are `Money` in minor units.
3. **Outcome unknown handled?** Timeouts show "Processing", not "Failed".
4. **New error states?** Mapped to a `ZlErrorCode`; the screen handles `rateLimited`, `stepUpRequired`, `sessionRevoked` through shared handlers.
5. **New route?** Lives behind the router redirect (no public route without review); debug screens only under `kDebugMode`.
6. **Shows or copies sensitive data?** Uses `ZlClipboard.copySensitive`; PIN entry uses `ZlKeypad` (shielded).
7. **Stores anything?** Secrets only in `ZlSecureStore`; never PII in GetStorage; temp files deleted.
8. **Logs anything?** Only through `ZlLog`; checked the key is in the redaction list.
9. **Backgrounds the app (picker, browser, share)?** Calls `ZlAppLock.pauseFor`.
10. **Input from a user, link, QR or push?** Validated in `lib/core/validation/`, server re-validates.
11. **New package?** Licence, maintenance, permissions and data flows reviewed; added to the dependency audit.
12. **New mock behaviour?** A switch in `MockSwitches` for each security branch so it can be seen on a simulator.

### 5.2 Where enforcement lives so screens cannot forget

| Concern | Enforced in | A screen can forget? |
|---|---|---|
| Signed in and unlocked | `lib/core/router/router.dart` redirect | No |
| App lock on resume | `ZlAppLock` observer installed once | No |
| Screenshots (Android), recents | `MainActivity.kt` app-wide | No |
| PIN pad capture | inside `ZlKeypad` | No |
| Money requirements | `ZlMoneyNav` at entry, `ZlMoneyGuard.can` in services | Entry: caught by CI grep; service: no |
| Transfer proof | `TransactionAuth` required by repository signatures, minted only by `ZlStepUp` | No (compile error) |
| Idempotency | API client refuses a mutation without a key | No |
| Session-ending errors | API client calls `ZlSessionHub.end` | No |
| Redaction | `ZlLog` and the log interceptor | Only by using `print`, caught by lint and grep |
| Kill switch, force update | `ZlUpdateGate` in `main.dart`, guard rules | No |

### 5.3 Code review checks

- Any new call to `context.go/push` with `PaymentRoutes`, `WalletRoutes.convert`, `WalletRoutes.addMoney` or `getAccountOf` outside `ZlMoneyNav`.
- Any repository method that moves money without `TransactionAuth` and a key.
- Any `double` used for an amount that reaches a repository.
- Any new `ZlApiException` thrown without a code where the UI must react differently.
- Any `Clipboard`, `SharePlus`, `FlutterSecureStorage`, `LocalAuthentication`, `GetStorage().write` outside its owning wrapper.
- Any new permission in `AndroidManifest.xml` or usage string in `Info.plist`.
- Any change to `MockSwitches` defaults (must stay "happy path").

### 5.4 CI checks

`tool/security_check.sh`, run after `flutter analyze`. Each line fails the build on a match:

| Check | Command sketch |
|---|---|
| Analyzer clean | `flutter analyze --fatal-infos` |
| No print | `grep -rnE '\b(print|debugPrint)\(' lib --include='*.dart' | grep -v '^lib/core/log/'` |
| Clipboard only in wrapper | `grep -rn 'Clipboard.setData' lib | grep -v 'lib/core/security/zl_clipboard.dart'` |
| Secure storage only in wrapper | `grep -rn 'FlutterSecureStorage(' lib | grep -v '^lib/core/security/'` |
| local_auth only in wrapper | `grep -rn 'LocalAuthentication(' lib | grep -v 'lib/core/security/zl_biometrics.dart'` |
| Money routes only via nav | `grep -rnE 'PaymentRoutes\.(recipientOf|payment)|WalletRoutes\.(convert|addMoney)|getAccountOf' lib/view | grep -v '^lib/view/payment/'` (allow-list file for exceptions) |
| No cleartext | `grep -rn "http://" lib android/app/src/main ios/Runner` |
| No double amounts in repos | `grep -rn 'double amount' lib/core/data lib/core/services` |
| Mocks off in release | build step: `flutter build apk --release --dart-define=USE_MOCKS=true` must fail at startup check (assert in `ZlEnv`) |
| Release flags | release scripts use `--obfuscate --split-debug-info` |
| Backup off | `grep -q 'android:allowBackup="false"' android/app/src/main/AndroidManifest.xml` |
| Dependencies | `osv-scanner --lockfile=pubspec.lock`; `flutter pub outdated --no-dev-dependencies` reviewed weekly |
| Secrets | `gitleaks detect --no-git -s .` |

Custom lints (`custom_lint` package) can replace the greps later (P2).

### 5.5 Device verification with mocks

`lib/core/data/mock_switches.dart` holds every security branch as a switch, reset on each launch, defaults on the happy path. A debug-only screen (`/debug/security`, registered only when `kDebugMode`) toggles them. `MockLatency.wait()` (`lib/core/data/mock_latency.dart`, called by every mock) reads them, so any mock call can throw the selected error.

| Switch | Values | What to see on device |
|---|---|---|
| `sessionOutcome` | ok, expireNext, revokeNext, suspendNext | Next call ends the session; app lands on login with the reason; back button cannot return |
| `persistSession` | off, on | On: kill and relaunch lands on the PIN unlock |
| `lockTimeout` | 60 s, 5 s | Background for 6 s, return: unlock screen, then same route |
| `pinLockAfter` | 5, 2 | Wrong PIN twice: `pinLocked`, forced logout |
| `deviceIntegrity` | clean, suspicious, compromised, tampered | Banner or block per S9 table |
| `isNewDevice` | off, on | Send capped and add beneficiary refused with cool-down copy |
| `sendOutcome` | approve, fail, timeoutAfterCommit, rateLimited, limitExceeded, stepUpRequired | `timeoutAfterCommit` shows Processing, then success after poll, one ledger entry only |
| `payeeName` | match, mismatch, unresolved | Review screen shows the server name or blocks |
| `disabledChannels` | set of channels | Channel row disabled with notice; deep push still refused by service |
| `forceUpdate`, `maintenance` | off, on | Blocking update or maintenance screen |
| `biometrics` | available, unavailable, changed | Toggle hidden, or turned off with a notice |

On iOS simulator use Features > Face ID to enrol and match. On Android emulator use Extended controls > Fingerprint. Screenshot blocking is checked on the Android emulator (screenshot is black or refused); the app switcher cover on both.

---

## 6. Rollout plan

### Phase A · now, against mocks (no backend)

| Step | Build | Done means |
|---|---|---|
| A1 | Error codes (S20), `MockSwitches`, debug switches screen | `flutter analyze` clean; switches screen opens in debug only; each switch makes the next mock call throw the right code |
| A2 | `ZlEnv`, startup refusal, `ZlSecureStore`, `ZlLog`, backup exclusion, `FLAG_SECURE`, iOS snapshot cover, release signing guard | Release build on Android emulator with `BASE_URL=http://...` shows the startup error; screenshots black on Android; app switcher shows cover on both |
| A3 | `ZlSessionHub`, router redirect, logout and delete wipe, delete with PIN | `revokeNext` lands on login from any screen; signed out user cannot reach `/payment/bank/pin`; delete asks for PIN |
| A4 | `ZlAppLock`, unlock with PIN then biometric, persisted toggle | Background past the timeout locks; unlock returns to the same route; picker does not lock mid-KYC |
| A5 | `ZlMoneyGuard`, rules, `ZlMoneyNav`, remote config and `ZlUpdateGate`, integrity signal | Every entry point (Home, Wallet detail, Rates, Payment tab) shows the same KYC sheet; disabled channel refused even when the route is pushed directly |
| A6 | `TransactionAuth`, `ZlStepUp`, `ZlMoneyIntent`, `Money` minor units, `PayeeRepository`, convert step-up | `send` without auth does not compile; `timeoutAfterCommit` produces one ledger entry; changing amount after a failure mints a new key |
| A7 | Validators, BVN fix, review screen payee and first payment warning, capture shield, sensitive clipboard | 10-digit BVN refused; NUBAN typo flagged before lookup; clipboard cleared after 60 s |
| A8 | Device list screen on mocks | List shows current device; revoking others asks for PIN |
| A9 | `tool/security_check.sh` | Script passes on main |

### Phase B · when the API arrives

| Step | Build | Done means |
|---|---|---|
| B1 | `lib/core/net/` client ported from `CORE/net/`, headers, error mapping to `ZlErrorCode`, refresh | Every API repository uses it; 401 refresh replays once; `session_revoked` ends the session |
| B2 | API repositories behind the same interfaces, registered in `ZlData.register()` by `ZlEnv.usesMocks` | Release build cannot select mocks |
| B3 | Transfer, convert, payee, config, devices, delete against the agreed contract (3.21) | Staging run of each `MockSwitches` scenario reproduced with real server responses |
| B4 | Remove `deposit` from the production interface | No client credit path in API mode |

### Phase C · before public launch (P1)

SPKI pinning with rotation runbook; device binding and new device cool-down; biometric transfer signing; integrity detection package plus App Attest and Play Integrity; crash SDK with scrubber; clipboard hardening; IBAN and crypto withdrawal validation; unusual activity step-up; reset cool-down; statement export to app storage; external penetration test (**to schedule**).

### Phase D · later (P2)

Push notifications and deep links with the rules in S16; custom lints replacing greps; card issuing (PCI scope review); Travel Rule data capture for crypto withdrawals.

---

## 7. Compliance to verify with counsel

All rows are **to verify**. They shape server design more than the app, but the app collects the data and shows the consent.

| Topic | Why it touches the app |
|---|---|
| Nigeria Data Protection Act 2023 and NDPC guidance (successor to NDPR 2019) | Lawful basis and consent screens, data subject rights (export, delete), breach notification (72 hours is the commonly cited window), possible registration as a data controller of major importance, DPIA for BVN and biometrics |
| CBN licensing for the product (PSSP, MMO, IMTO for cross-border CNY payouts, or partner model) | Determines who holds funds, KYC tiers and limits the app must show |
| CBN KYC tiers and transaction limits | Tier limits enforced server side, surfaced in the app |
| CBN BVN usage and consent rules | Consent text and purpose limitation at BVN entry |
| CBN Risk-Based Cybersecurity Framework and consumer protection regulations | Security controls, complaint handling, disclosures |
| AML: MLPPA 2022 record keeping | Retention after account deletion |
| SEC Nigeria digital asset rules and VASP registration, ISA 2025 | Stablecoin features may need registration or a licensed partner |
| FATF Travel Rule (Recommendation 16) | Originator and beneficiary data for crypto withdrawals above the threshold |
| UK GDPR and EU GDPR | If GBP and EUR accounts serve UK or EU residents |
| China PIPL and partner rules | Collecting CNY recipient names and ids |
| PCI DSS | Only if cards are added; keep card data out of the app via a provider SDK |
| Apple and Google store rules | In-app account deletion; crypto features require licensing in the regions offered |

---

## 8. Decisions needed from the product owner

1. Does `pending` KYC allow sending? Today it does (`lib/controller/wallet/wallet_controller.dart:73`).
2. App lock timeout (proposed 60 s) and whether biometric unlock is on by default.
3. `FLAG_SECURE` app-wide (recommended) or only on sensitive screens.
4. Graded response to rooted or jailbroken devices (S9 table), given how common rooted Android devices are in the target market.
5. New device and post-reset cool-down length and the send cap during it.
6. Does convert need a PIN by default, or only above a threshold (`step_up_required`)?
7. Copy and designs for the new states (lock screen, cool-downs, first payment warning, force update, maintenance, device list). README requires strings from the design.
8. Port `sanga_ride_core` networking into Zolan (recommended) or depend on it.
9. Which licence or partner carries the CNY payout and stablecoin features (drives section 7).

---

## 9. Build chunks

Work packages for parallel builders. Each chunk owns its files outright; no two chunks own the same file. A chunk may read any file not owned by a running chunk.

### 9.1 Integrator-owned files

These shared wiring files are owned by the integrator (the coordinating session), not by any chunk. Each chunk ends its report with the exact lines to add; the integrator applies them right after the chunk lands, before on-device checks.

`lib/main.dart`, `lib/initialize.dart`, `lib/core/router/modules.dart`, `lib/core/router/app_module.dart`, `lib/core/data/data_module.dart`, `pubspec.yaml`, `README.md`.

### 9.2 Rules for every chunk

- No code comments (repo rule), no em dashes, `Zl` prefix, absolute `package:zolan/...` imports, durations from `ZlMotion`, colours and type from the theme.
- New user-facing strings go in the chunk's own copy file and are marked in the report as needing design copy.
- Every security branch gets a `MockSwitches` value (defined by C0) so it can be checked on a simulator.
- `flutter analyze` clean before reporting.
- Report: files changed, integrator lines, how each "done means" was checked, anything not done.

### 9.3 Chunks

#### C0 · Error contract and mock harness · P0

- **Goal:** `ZlErrorCode` (S20), `MockSwitches` with every switch in section 5.5, `MockLatency.wait()` throwing the selected error, debug switches screen.
- **Owns:** `lib/core/data/zl_api_exception.dart`, `lib/core/data/mock_latency.dart`, `lib/core/data/mock_switches.dart` (new), `lib/core/router/debug_module.dart` (new), `lib/core/router/debug_routes.dart` (new), `lib/view/debug/security_switches_screen.dart` (new), `lib/view/debug/debug_entry.dart` (new, small floating entry shown only in debug), `lib/core/copy/debug_copy.dart` (new).
- **Reads only:** `lib/core/data/*_repository.dart`, `lib/design/widgets/*`.
- **Creates:** `ZlErrorCode`, `ZlApiException(message, {code, details})`, `abstract final class MockSwitches` (static `Rx` values), `MockLatency.onSessionEnd` callback (`void Function(ZlErrorCode)?`) that C2 wires to the hub.
- **Integrator lines:** `if (kDebugMode) const DebugModule()` in `modules.dart`; `DebugEntry` in the `main.dart` builder under `kDebugMode`.
- **Depends on:** nothing.
- **Done means:** analyze clean; every existing `throw const ZlApiException('...')` still compiles; debug entry opens the switches screen; setting `sessionOutcome = revokeNext` makes the next mock call throw `sessionRevoked`; release build tree has no debug route.

#### C1 · Platform, config and storage · P0

- **Goal:** S1, secure store part of S2, `ZlLog` (S14), backup exclusion and signing guard (S19), `FLAG_SECURE`, iOS snapshot cover and capture channel (S11).
- **Owns:** `lib/core/config/zl_env.dart` (new), `lib/view/common/startup_error_app.dart` (new), `lib/core/security/zl_secure_store.dart` (new), `lib/core/security/zl_secure_window.dart` (new), `lib/core/log/zl_log.dart` (new), `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/data_extraction_rules.xml` (new), `android/app/src/main/res/xml/backup_rules.xml` (new), `android/app/src/main/res/xml/network_security_config.xml` (new), `android/app/src/main/kotlin/com/zolan/mobile/MainActivity.kt`, `android/app/build.gradle.kts`, `ios/Runner/SceneDelegate.swift`, `ios/Runner/AppDelegate.swift`.
- **Reads only:** `OGO/lib/core/config/app_env.dart`, `CORE/net/secure_token_store.dart`, `CORE/net/log_interceptor.dart`.
- **Creates:** `ZlEnv`, `StartupErrorApp`, `ZlTokenStore` and `ZlSecureStore` (`hydrate`, `save`, `readRefreshToken`, `clear`, plus generic `read/write/delete` for other secrets such as the biometric toggle and device id), `ZlSecureWindow` (`protectApp()`, `setCoverEnabled(bool)`, `Stream<bool> isCaptured`), `ZlLog` with the redaction set.
- **Integrator lines:** `if (ZlEnv.isMissingLiveConfig) runApp(const StartupErrorApp())` branch in `main.dart`; `await ZlSecureStore.instance.hydrate()` and `await ZlSecureWindow.protectApp()` in `initialize.dart`.
- **Depends on:** nothing (can run alongside C0).
- **Done means:** analyze clean; Android emulator: screenshot is black or refused and recents shows a blank card; iOS simulator: app switcher shows the cover; release build on Android with `--dart-define=BASE_URL=http://example.com` opens the startup error; `assembleRelease` fails without release signing env (by design, document the env names in the report); reinstall clears stored tokens (check by writing a token, uninstalling, reinstalling, `hydrate` reports no session).

#### C2 · Session lifecycle and router guard · P0

- **Goal:** `ZlSessionHub` (S2), router redirect, logout and delete wipe, delete account with PIN (S17), mock session persistence switch.
- **Owns:** `lib/core/security/zl_session_hub.dart` (new), `lib/controller/auth/session_controller.dart`, `lib/core/data/session_repository.dart`, `lib/core/data/mock_account_store.dart`, `lib/core/router/router.dart`, `lib/view/auth/splash_screen.dart`, `lib/view/account/logout_sheet.dart`, `lib/controller/account/delete_account_controller.dart`, `lib/view/account/delete_account_screen.dart`, `lib/core/copy/session_copy.dart` (new).
- **Reads only:** C0 and C1 outputs, `lib/view/account/widgets/account_pin_pad.dart`, `lib/core/router/*_routes.dart`.
- **Creates:** `ZlSessionHub` (`end(reason)`, `ended`, `generation`, `register`), `SessionRepository.deleteAccount({required String pin})`, `SessionRepository.logoutEverywhere()`, mock `verifyPin` checks the stored PIN and counts attempts (`MockSwitches.pinLockAfter`), router `redirect` with `from` for `locked`.
- **Integrator lines:** `Get.put(ZlSessionHub(...), permanent: true)` before `SessionController` in `app_module.dart`; `MockLatency.onSessionEnd = ...` wiring.
- **Depends on:** C0, C1. Wait until the device verifiers are done with `lib/view/account`.
- **Done means:** analyze clean; `revokeNext` from Home, Wallet detail and the payment PIN screen lands on login with a reason toast and back does not return; signed-out `context.go('/payment/bank/pin')` lands on login; logout clears the secure store; delete asks for the PIN, wrong PIN shows the error, success lands on onboarding or login with storage wiped; `persistSession = on` relaunch lands on `/login/pin`.

#### C3 · App lock and biometrics · P0 (biometric unlock P1)

- **Goal:** S3.
- **Owns:** `lib/core/security/zl_app_lock.dart` (new), `lib/core/security/zl_biometrics.dart` (new), `lib/controller/auth/login_controller.dart`, `lib/view/auth/login_pin_screen.dart`, `lib/view/auth/widgets/login_pin_view.dart`, `lib/controller/account/security_controller.dart`, `lib/view/account/security_screen.dart`, `lib/core/copy/lock_copy.dart` (new).
- **Reads only:** `SessionController`, `ZlSessionHub`, `ZlSecureStore`, `ZlSecureWindow`, `MockSwitches`, `AccountRoutes` (for the Devices row from C8).
- **Creates:** `ZlAppLock` (`pauseFor`), `ZlBiometrics` (`isAvailable`, `kind`, `authenticate`, `isEnabled`, `setEnabled`); Security screen rows "Unlock with biometrics" and "Devices".
- **Integrator lines:** `Get.put(ZlAppLock(...), permanent: true)` after session setup.
- **Depends on:** C1, C2, C8 (Devices route constant).
- **Done means:** analyze clean; with `lockTimeout = 5 s`, background 6 s then resume shows the unlock screen and returns to the same route; under 5 s does not lock; enabling biometrics on the iOS simulator (Face ID enrolled) unlocks with a match and falls back to PIN on non-match; the toggle survives a relaunch with `persistSession = on`; `pinLockAfter = 2` forces logout after two wrong PINs.

#### C4 · Capture shield and sensitive clipboard · P0 (shield), P1 (clipboard)

- **Goal:** S11 widgets, plus the deposit address format check from S13 (inside `StablecoinDetailsBody`).
- **Owns:** `lib/design/widgets/zl_capture_shield.dart` (new), `lib/design/widgets/zl_keypad.dart`, `lib/core/security/zl_clipboard.dart` (new), `lib/core/validation/zl_crypto_address.dart` (new), `lib/view/wallet/widgets/account_details_body.dart` (holds `BankDetailsBody` and `StablecoinDetailsBody`, used by `account_details_screen.dart` and `add_money_screen.dart`).
- **Reads only:** `ZlSecureWindow`, `ZlLog`.
- **Creates:** `ZlCaptureShield({required Widget child})`, `ZlClipboard.copySensitive(String value, {Duration clearAfter})`, `ZlCryptoAddress.check(address, network)` returning the same `ZlValidation` shape as C7 (C4 defines its own small result type in the same file if C7 has not landed; C7 then reuses it).
- **Integrator lines:** none.
- **Depends on:** C1.
- **Done means:** analyze clean; every PIN pad still works; iOS simulator screen recording (or `isCaptured` forced by a debug switch) blanks the keypad; copying an account number then waiting 60 s leaves the clipboard empty; copying, then copying something else, does not clear the newer value; a stablecoin wallet whose mock address does not match its network shows an error instead of the QR and address.

#### C5 · Money guard, entry facade, remote config, integrity signal · P0

- **Goal:** S4, S15, the P0 framework part of S9.
- **Owns:** `lib/core/guards/zl_money_guard.dart`, `lib/core/guards/guard_policy.dart`, `lib/core/guards/requirement_rule.dart`, `lib/core/guards/rules/kyc_rule.dart`, `lib/core/guards/rules/channel_enabled_rule.dart`, `lib/core/guards/rules/app_supported_rule.dart`, `lib/core/guards/rules/device_trust_rule.dart`, `lib/core/guards/rules/integrity_rule.dart`, `lib/core/guards/zl_money_nav.dart`, `lib/core/data/config_repository.dart`, `lib/model/common/app_config.dart`, `lib/core/services/zl_remote_config.dart`, `lib/core/security/zl_device_integrity.dart`, `lib/view/common/update_gate.dart`, `lib/core/copy/guard_copy.dart` (all new), plus call sites `lib/view/home/home_screen.dart`, `lib/view/wallet/wallet_detail_screen.dart`, `lib/view/rates/rates_screen.dart`, `lib/view/payment/payment_home_screen.dart`, `lib/view/wallet/add_money_screen.dart`.
- **Reads only:** `OGO/lib/core/guards/*`, `HomeController`, `lib/view/home/widgets/home_verify_sheet.dart`, `MockSwitches`, route constants.
- **Creates:** `GuardedAction`, `Requirement`, `ZlMoneyGuard.can/ensure`, `ZlMoneyNav.startSend/startConvert/startAddMoney/startGetAccount`, `ZlRemoteConfig`, `ZlDeviceIntegrity` (mock-backed impl), `ZlUpdateGate`.
- **Integrator lines:** register `ConfigRepository` mock in `data_module.dart`; `Get.put` for `ZlRemoteConfig`, `ZlDeviceIntegrity`, `ZlMoneyGuard` in `app_module.dart`; wrap the router child with `ZlUpdateGate` in `main.dart`.
- **Depends on:** C0. Wait until the verifiers are done with `lib/view/payment`.
- **Done means:** analyze clean; with KYC unverified, Send from Home, Wallet detail, Rates and a Payment tab channel all show the same verify sheet; `disabledChannels = {alipay}` disables the Alipay row; `forceUpdate = on` shows the blocking screen on launch and on resume; `deviceIntegrity = compromised` blocks send with a banner while balances stay visible; the section 5.4 money-route grep finds no direct pushes outside `lib/view/payment/` and `ZlMoneyNav`.

#### C6 · Money pipeline: step-up, idempotency, minor units, payee repository · P0

- **Goal:** S5 (PIN path), S7, the `Money` part of S13, `PayeeRepository` (S10 data side), BVN parameter on `createAccountDetails` (S18), `deposit` marked mock only.
- **Owns:** `lib/core/security/zl_step_up.dart` (new), `lib/design/widgets/zl_pin_sheet.dart` (new), `lib/core/services/zl_money_intent.dart` (new), `lib/core/data/payee_repository.dart` (new), `lib/core/copy/step_up_copy.dart` (new), `lib/model/common/money.dart`, `lib/core/format/money_format.dart`, `lib/model/payment/payment_result.dart`, `lib/core/data/wallet_repository.dart`, `lib/core/data/mock_ledger.dart`, `lib/core/services/payment/payment_service.dart`, `lib/controller/payment/payment_controller.dart`, `lib/view/payment/payment_pin_screen.dart`, `lib/view/payment/payment_success_screen.dart`, `lib/view/payment/payment_failed_screen.dart`, `lib/controller/wallet/convert_controller.dart`, `lib/view/wallet/convert_screen.dart`, `lib/controller/wallet/add_money_controller.dart`, `lib/core/router/payment_module.dart`, `lib/core/router/wallet_module.dart`.
- **Reads only:** `ZlKeypad` (C4 owns), `MockSwitches`, `ZlApiException`, `OGO/lib/core/services/wallet/*`, `CORE/net/idempotency_key.dart`.
- **Creates:**
  - `TransactionAuth` (`PinAuth`, library-private constructors) and `ZlStepUp.authorise(context, request)`.
  - `ZlMoneyIntent.keyFor(fingerprint)`, `settle`, `keepForRetry`.
  - `Money.minor`, `Money.parse(String, Currency)`, `amount` kept as a display getter so rows and formats outside this chunk compile.
  - `WalletRepository.send/convert` taking `TransactionAuth` and `String idempotencyKey`; `transferByKey(String key)`; `createAccountDetails(currency, {String? bvn})`.
  - `PaymentStatus` gains `pending`, `pinLocked`, `rateLimited`, `stepUpRequired`.
  - `PayeeRepository.resolve(...)` mock using `PaymentDirectory` and `MockSwitches.payeeName`; `PaymentController` exposes `payeeCheck` and `isFirstPayment` for C7.
- **Integrator lines:** register `PayeeRepository` mock in `data_module.dart`.
- **Depends on:** C0. Wait until the verifiers are done with `lib/view/payment`.
- **Done means:** analyze clean; a `send` call without `TransactionAuth` does not compile; `sendOutcome = timeoutAfterCommit` shows a pending state, then success, with exactly one new ledger entry; after a failure, editing the amount and resubmitting uses a new key (visible in the debug switches screen's last-key readout or mock ledger); wrong PIN shows attempts left; `pinLockAfter = 2` ends the session through `MockLatency.onSessionEnd`; convert with `stepUpRequired` asks for the PIN sheet; NGN 0.1 + 0.2 style sums show exact kobo values.

#### C7 · Validation and payee safety UX · P0 (IBAN and crypto P1)

- **Goal:** S13 validators, S10 review screen, BVN fix.
- **Owns:** `lib/core/validation/zl_validation.dart`, `zl_bvn.dart`, `zl_nuban.dart`, `zl_iban.dart`, `zl_cny_payout.dart` (all new, under `lib/core/validation/`), `lib/core/copy/payment_safety_copy.dart` (new), `lib/view/payment/recipient_details_screen.dart`, `lib/view/payment/payment_review_screen.dart`, `lib/controller/wallet/account_request_controller.dart`, `lib/view/wallet/get_account_screen.dart`, `lib/controller/wallet/wallet_controller.dart`.
- **Reads only:** `PaymentController` and `PayeeRepository` (C6), `WalletRepository` (C6), `lib/model/payment/*`, `lib/model/wallet/wallet.dart`.
- **Creates:** validators returning `ZlValidation`; review screen payee confirmation and first payment warning.
- **Integrator lines:** none.
- **Depends on:** C6.
- **Done means:** analyze clean; 10-digit BVN cannot submit and an 11-digit BVN reaches the mock repository; a NUBAN with a wrong check digit shows an inline error before lookup; `payeeName = mismatch` blocks continue on review; first payment to a new recipient shows the warning, a saved recipient with history does not.

#### C8 · Device list on mocks · P1 (buildable now)

- **Goal:** S8 client side.
- **Owns:** `lib/core/data/device_repository.dart`, `lib/model/account/trusted_device.dart`, `lib/controller/account/devices_controller.dart`, `lib/view/account/devices_screen.dart`, `lib/core/copy/device_copy.dart` (all new), `lib/core/router/account_routes.dart`, `lib/core/router/account_module.dart`.
- **Reads only:** `ZlSecureStore` (device id), `MockSwitches`, `lib/view/account/widgets/account_pin_pad.dart`, `lib/design/widgets/*`.
- **Creates:** `DeviceRepository` (`list`, `revoke(id, pin)`, `revokeOthers(pin)`), `AccountRoutes.devices`.
- **Integrator lines:** register `DeviceRepository` mock in `data_module.dart`.
- **Depends on:** C0 (C1 for the device id; can stub with a constant until C1 lands, then switch).
- **Done means:** analyze clean; `/account/security/devices` lists the current device first with a badge and two mock others; revoking asks for the PIN and removes the row; revoking the current device is not offered.

#### C9 · Security CI script · P0

- **Goal:** section 5.4 as `tool/security_check.sh` plus `tool/build_release.sh` with `--obfuscate --split-debug-info`.
- **Owns:** `tool/security_check.sh` (new), `tool/build_release.sh` (new), `tool/security_allowlist.txt` (new), `analysis_options.yaml`.
- **Reads only:** everything.
- **Depends on:** C0 to C8 merged (the script must pass on the result).
- **Done means:** `bash tool/security_check.sh` exits 0 on main; introducing a `Clipboard.setData` in a view, a `print(`, or a direct `context.push(WalletRoutes.convert)` from a view each makes it exit non-zero.

### 9.4 Order

```
Wave 1: C0, C1                    (parallel)
Wave 2: C2 (C0,C1)  C4 (C1)  C5 (C0)  C6 (C0)  C8 (C0)   (parallel; C2, C5, C6 wait for the device verifiers)
Wave 3: C3 (C1,C2,C8)  C7 (C6)    (parallel)
Wave 4: C9 (all)
```

Phase B (API client, real repositories) and Phase C (pinning, biometric signing, integrity package, crash SDK) are not chunked yet: they need the backend contract in section 3.21 agreed first.
