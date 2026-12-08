# Rebuild to the new design

The app is being rebuilt to the new Figma design, starting 2026-11-30. Phases 0 to 4 followed design v2 (file `VlWYlPKdYjbJtlv4a0XWPS`). From 2026-12-01 the target is design v3 (file `uuxgNtq5PHFYq8BlUnXsPv`): Payout is renamed Send, Personal KYC is reworked (in-app ID verification with NIN, proof of address, declarations), the BVN step and the Convert timer are gone. We evolve the existing code: keep what is independent of the design, rebuild the rest, delete what conflicts. Shared and Personal come first; Business follows later and must be able to slot in.

Data stays on mocks. The backend is not wired in until the product owner says so, but every model and mock follows the real API recorded in [api/ENDPOINTS.md](api/ENDPOINTS.md) and [api/DESIGN-MAP.md](api/DESIGN-MAP.md), so that wiring it in later is a swap of repositories, not a rewrite.

## Decisions

| Topic | Decision |
|---|---|
| Existing code | Evolve it. Keep the design system, the security core, module based GoRouter and mock mode. |
| Scope order | Shared and Personal first, Business later. |
| Conflicting logic | Delete it. No old and new versions side by side. |
| PIN on money actions | One small policy decides which actions need the PIN (Payout yes; Convert and Withdraw switchable in one place). |
| Features the new design does not show | Comment them out (entry points and routes), keep the code: trusted devices, the biometrics toggle in Security, receipt sharing, QR upload for Alipay and WeChat (the Send frames draw it again and Share receipt on the success screen, both are back). |
| States the design does not draw | Do not build them. Record them in [design/NEEDED.md](design/NEEDED.md) for the designer. |

## Phases

| Phase | Scope | Status |
|---|---|---|
| 0a | Clean up: delete dead code, merge duplicates (filter sheets, verify sheets, format helpers, list screens), comment out off-design features, add the PIN policy, move toasts and user strings out of controllers. | done |
| 0b | State layer: models and mocks follow the API (KYC tiers, account type, six wallets with networks, quotes with server expiry), flow controllers live only while their flow is open, PaymentController split. | done |
| 1 | Entry: onboarding carousel, Individual or Business picker, sign up, login with passcode and Face ID, forgot password. | done (Personal) |
| 2 | Home, tab bar, wallets (request, BVN, account details, address and network), add money, transactions and filters, notifications. | done (Personal) |
| 3 | Convert, Withdraw, Payout (generic, Alipay, WeChat, other corridors as far as drawn), Rates and the waitlist. | done (Personal) |
| 4 | Personal KYC questionnaire, referrals, support, Account area (details, photo, address, beneficiaries, verification, security, bank accounts, notifications, statement, log out, delete). | done (Personal) |
| 5 | Design v3 on Personal: Send rename and Payment type, KYC rework, BVN step removed, timer removed, banner. | in progress |
| 6 | Business: carousel, sign up, KYB, home and wallets, account, business details, team members with roles. | planned |

## Latest design (file `LK3LLacuxoVVMxLmF965j9`, 2026-12-08)

Compared with v3: an Enable notifications step after PIN created in both sign up flows (built, it asks for push permission before the Account created sheet); two-factor authentication setup with an authenticator app (scan QR, enter code, enabled) in Personal and Business Account; a "No notification" empty state; a "The first deposit is free" add money sheet; Business transaction filters (Currency, Type, Date); the Business account picker moved into the Business onboarding section; the password rules list under Create password is gone; the loose "Pay suppliers anywhere" slide is gone.

## Push and crash reporting

Firebase project `zolan-technologies`. `ZlCrashReporter` (lib/core/services/zl_crash_reporter.dart) sends redacted crashes and `ZlLog` errors to Crashlytics, off in debug builds. `ZlPush` (lib/core/services/zl_push.dart) registers with Firebase Cloud Messaging after sign in, unregisters on sign out, shows a toast in the foreground and opens Notifications on tap. Server side is GAPS S16. iOS release builds need `ios/Firebase/prod/GoogleService-Info.plist` for `com.zolan`; the build stops with an error until it is added.

## TODOs in the code

Unfinished or deferred work is marked where it lives, with one line tagged comments. `grep -rn "TODO(" lib` lists them all.

| Tag | Meaning |
|---|---|
| `TODO(api)` | Mock behaviour or a model shape that changes when the real backend is wired in. |
| `TODO(design)` | Not drawn in the new design yet. Cite the id from [design/NEEDED.md](design/NEEDED.md) (N1, N2, ...). |
| `TODO(rebuild)` | Planned for a later phase of this rebuild. |
| `TODO(suggest)` | An improvement noticed but not made. |
| `TODO(off-design)` | A feature commented out until the design includes it. |

## Needed designs

Moved to [design/NEEDED.md](design/NEEDED.md), with the Mobbin backed extra states.

## Follow-ups from the final simulator pass (2026-12-01)

All Personal flows pass on the iOS simulator (mock data). Open items noticed but not changed:

- [x] Multi-select sheets in the KYC questionnaire close only by the X: the latest design draws the X only, kept.
- [x] "Account name" in Add bank account now comes from a name lookup (2026-12-08).
- [x] The stablecoin address now changes with the network (mock derives one address per network).
- [ ] The mock persona's name differs between wallet account details and Account (two seeds in the mock layer).
- [x] After the KYC questionnaire, Home went straight to verified: submitting now puts the level in review and the mock decides after a delay.
- [ ] Account rows use icons in grey circles; the frame draws plain blue outline icons.
- [x] KYC progress bar sits under the top bar, not inline beside the back arrow: now inline in the top bar, as drawn.

## Mock data

Fixed values the mock layer accepts or answers, so every drawn state stays reachable.

| Where | Value | Result |
|---|---|---|
| Two-factor setup and authenticator login | `123456` | Accepted. Any other code is refused with the wrong code error. |
| Sign up, login and reset codes | any 4 or 6 digits except `0000` and `000000` | Accepted. |
| Add bank account, name lookup | any account number | Returns the signed-in user's name. |
| Add bank account, name lookup | `0000000001` | Returns another holder (Chinedu Eze), so the name warning is shown. |
| Personal persona | any email except `finance@zolan.com` | Adaeze Okafor. |
| Business persona | `finance@zolan.com` | Ebube Ojima, Zolan.inc. |
