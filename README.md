# Zolan mobile

The Zolan app for sending money across Africa, Asia and the world, and for holding, converting and withdrawing USDT and USDC. Built in Flutter, following the OgoDrop app's structure, design system and motion.

Design: [Zolan Mobile App on Figma](https://www.figma.com/design/KTepKfYfRIr86OEwPXNzGT/Zolan-Mobile-App)

## Run it

```sh
flutter pub get
flutter run
```

App ids follow the Firebase project `zolan-technologies`: debug builds are `com.zolan.staging`, release and profile builds are `com.zolan` (iOS bundle id and Android application id alike; the Android namespace stays `com.zolan.mobile`). Firebase config lives in `ios/Runner/GoogleService-Info.plist` (staging only so far) and `android/app/google-services.json` (both ids); Firebase itself is not wired in yet. The app is portrait only.

## Data

There is no backend yet. Every repository in `lib/core/data` is an abstract interface with a `Mock*` implementation that keeps state in memory and adds a short delay, so balances, conversions, payments and transactions behave like the real thing for one app session. All of them are registered in one place, `ZlData.register()` in `lib/core/data/data_module.dart`. Screens and controllers only see the interfaces, so they do not change when the API arrives.

To see the error states with mock data:

- PIN: six digits. The mock checks the stored PIN: `123456` until you set your own at signup. Wrong PINs count towards a lockout that signs you out.
- Security cases (expired or revoked session, forced update, maintenance, disabled channels, device integrity, capture): tap the small dot on the left edge in debug builds to open the security switches.
- OTP: `0000` and `000000` fail.
- Login: the password `wrong` fails.
- Signup: `exists@zolan.app` is an email that is already taken.

The mock session resets on every launch, so the app always opens on onboarding.

## Going live

1. Write an API-backed implementation of each interface in `lib/core/data` and register it in `data_module.dart` when `ZlEnv.usesMocks` is false. Errors map to `ZlApiException` and its `ZlErrorCode`s, which every screen already handles.
2. Set `ZlEnv.hasLiveDataLayer` to `true` in `lib/core/config/zl_env.dart`. Until then a release build shows the startup error screen instead of running on mocks.
3. Run against the server with `--dart-define=USE_MOCKS=false --dart-define=BASE_URL=https://... --dart-define=PINS=<spki hashes>`.
4. Release builds go through `tool/build_release.sh` (see Security).

## Switches

Behaviour that may change is kept behind one constant each:

| Switch | File | Does |
|---|---|---|
| `ZlLocale.mode` | `lib/core/locale/zl_locale.dart` | `device` formats and types numbers and dates in the phone's locale. `fixed` uses `en_US` everywhere |
| `ZlIntegrityPolicy.selected` | `lib/core/security/zl_integrity_policy.dart` | What happens on a rooted or jailbroken device: `reportOnly`, `warn`, `blockMoneyActions` or `signOut` |
| `ZlLockPolicy.lockTimeout` | `lib/core/security/zl_app_lock.dart` | Time in the background before the app asks for the PIN again (60 s). Biometric unlock is opt in from Security |
| `ZlSmsAutofill.isEnabled` | `lib/core/services/zl_sms_autofill.dart` | Android SMS code autofill with the User Consent prompt |

## Security

The plan, threat model and what each part protects are in `docs/SECURITY.md`. In short: sessions end in one place (`ZlSessionHub`) and wipe tokens, user state (`ZlUserScope`) and temp files; money actions pass `ZlMoneyGuard` before navigation and again at submit; sends are previewed by the server, idempotent and resume after a crash; sensitive screens hide from screenshots and the app switcher; every text field has a sensitivity that sets keyboard suggestions.

- `bash tool/security_check.sh` runs analyze and the static checks (banned APIs outside their wrappers, raw inputs and money routes in views, cleartext URLs, lockfile, osv-scanner and gitleaks when installed). CI should run it on every change.
- `bash tool/build_release.sh appbundle|apk|ipa` builds an obfuscated release and refuses mocks, an http `BASE_URL`, missing `PINS` or missing Android signing (`ZOLAN_KEYSTORE_PATH`, `ZOLAN_KEYSTORE_PASSWORD`, `ZOLAN_KEY_ALIAS`, `ZOLAN_KEY_PASSWORD`).
- The Flutter version is pinned in `.fvmrc`.

## Structure

Layer first, with one folder per flow inside each layer:

| Path | Holds |
|---|---|
| `lib/main.dart`, `lib/initialize.dart` | Boot, storage init, module binding, `MaterialApp.router` |
| `lib/controller/<flow>/` | GetX controllers. State only, repositories come in through the constructor |
| `lib/model/<flow>/` | Immutable models and enums. `Currency`, `Money`, `PaymentChannel` and `LoadState` live in `model/common` |
| `lib/view/<flow>/` | Screens, plus `widgets/` for widgets only that flow uses |
| `lib/view/shell/` | The four-tab shell: Home, Rates, Payment, Account |
| `lib/core/data/` | Repository interfaces and mock implementations |
| `lib/core/router/` | `<flow>_routes.dart` (path constants) and `<flow>_module.dart` (routes and `bind()`) per flow |
| `lib/l10n/` | Every user-facing string (app_en.arb, generated ZlStrings) |
| `lib/core/format/` | Money, date and amount entry formatting, all through `ZlLocale` |
| `lib/core/security/`, `lib/core/guards/` | Secure storage, session hub, app lock, biometrics, capture shield, clipboard, temp files, money guard |
| `lib/core/validation/` | Format checks for BVN, NUBAN, IBAN and CNY payouts |
| `lib/design/theme/` | `ZlPalette`, `ZlType`, `ZlShadows` theme extensions and spacing, radius and size constants. Read them with `context.colors` and `context.type` |
| `lib/design/motion/` | Duration and curve tokens (`ZlMotion`) and animation primitives (`.zlEnter`, `ZlHandoff`, `ZlReveal`, `ZlPressScale`, `ZlHaptics`) |
| `lib/design/widgets/` | Shared `Zl*` widgets: buttons, fields, PIN keypad, sheets, toasts, list rows, wallet cards, transaction rows |
| `assets/` | Cabinet Grotesk fonts, SVG icons, flags and per-flow images |

Flows: `auth`, `home`, `wallet`, `rates`, `payment`, `account`.

### Adding a screen

1. Add the path to `lib/core/router/<flow>_routes.dart`.
2. Add the `GoRoute` in `<flow>_module.dart`. Screens that cover the tab bar use `parentNavigatorKey: rootNavigatorKey`.
3. Controllers live only while their route is open: wrap the route in `ZlFlowRoute<T>` (or `ZlFlowScope<T>` for sheets), passing flow input from path or query params. App-lifetime controllers (session, home, wallets, rates, account tab) are registered in the module's `bind()` with `Get.lazyPut(..., fenix: true)`.
4. Put the screen in `lib/view/<flow>/` and its strings in `lib/l10n/app_en.arb`.

## Conventions

- Strings come from the design. Do not invent copy.
- Durations and curves come from `ZlMotion`, never inline numbers. Every animation respects reduced motion.
- Colors, type and spacing come from the theme. No hard-coded hex values in views.
- Absolute `package:zolan/...` imports only.
- No code comments. Names and small widgets carry the meaning.
- Loaders and pull to refresh are adaptive (`ZlSpinner`, `ZlPullRefresh`), so each platform gets its native look.
- Text inputs use the shared `Zl*` fields with a `ZlFieldSensitivity`. Money navigation goes through `ZlMoneyNav`.
- `flutter analyze` and `bash tool/security_check.sh` must be clean before a change goes in.
