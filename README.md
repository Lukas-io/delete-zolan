# Zolan mobile

The Zolan app for sending money across Africa, Asia and the world, and for holding, converting and withdrawing USDT and USDC. Built in Flutter, following the OgoDrop app's structure, design system and motion.

Design: [Zolan Mobile App on Figma](https://www.figma.com/design/KTepKfYfRIr86OEwPXNzGT/Zolan-Mobile-App)

## Run it

```sh
flutter pub get
flutter run
```

iOS bundle id and Android application id are both `com.zolan.mobile`. The app is portrait only.

## Data

There is no backend yet. Every repository in `lib/core/data` is an abstract interface with a `Mock*` implementation that keeps state in memory and adds a short delay, so balances, conversions, payments and transactions behave like the real thing for one app session. Swap each mock for an API-backed implementation in its module's `bind()` when the API is ready. Screens and controllers do not change.

To see the error states with mock data:

- PIN: six digits. The mock checks the stored PIN: `123456` until you set your own at signup. Wrong PINs count towards a lockout that signs you out.
- Security cases (expired or revoked session, forced update, maintenance, disabled channels, device integrity, capture): tap the small dot on the left edge in debug builds to open the security switches.
- OTP: `0000` and `000000` fail.
- Login: the password `wrong` fails.
- Signup: `exists@zolan.app` is an email that is already taken.

The mock session resets on every launch, so the app always opens on onboarding.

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
| `lib/core/copy/` | Every user-facing string |
| `lib/core/format/` | Money and date formatting |
| `lib/design/theme/` | `ZlPalette`, `ZlType`, `ZlShadows` theme extensions and spacing, radius and size constants. Read them with `context.colors` and `context.type` |
| `lib/design/motion/` | Duration and curve tokens (`ZlMotion`) and animation primitives (`.zlEnter`, `ZlHandoff`, `ZlReveal`, `ZlPressScale`, `ZlHaptics`) |
| `lib/design/widgets/` | Shared `Zl*` widgets: buttons, fields, PIN keypad, sheets, toasts, list rows, wallet cards, transaction rows |
| `assets/` | Cabinet Grotesk fonts, SVG icons, flags and per-flow images |

Flows: `auth`, `home`, `wallet`, `rates`, `payment`, `account`.

### Adding a screen

1. Add the path to `lib/core/router/<flow>_routes.dart`.
2. Add the `GoRoute` in `<flow>_module.dart`. Screens that cover the tab bar use `parentNavigatorKey: rootNavigatorKey`.
3. Register any new controller in that module's `bind()` with `Get.lazyPut(..., fenix: true)`.
4. Put the screen in `lib/view/<flow>/` and its strings in `lib/core/copy/<flow>_copy.dart`.

## Conventions

- Strings come from the design. Do not invent copy.
- Durations and curves come from `ZlMotion`, never inline numbers. Every animation respects reduced motion.
- Colors, type and spacing come from the theme. No hard-coded hex values in views.
- Absolute `package:zolan/...` imports only.
- No code comments. Names and small widgets carry the meaning.
- `flutter analyze` must be clean before a change goes in.
