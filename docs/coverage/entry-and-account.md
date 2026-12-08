# Frame coverage: entry flows and Account (Personal and shared)

Audit of design frames against the app, 2026-12-08. Status is one of: matches, fixed (a mismatch found in this pass and corrected), gap (needs a design, number from the Needed designs table in docs/REBUILD.md).

Frame files live in the local export folders 3350_649, 3350_651, 3364_2932, 3361_1703, 3430_7847 and 2fa. Names below are the file names without the extension.

## Onboarding (3350_649)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3570_28006 | Launch screen, brand blue with logo | ios/Runner/Base.lproj/LaunchScreen.storyboard | matches |
| 3570_28022 | Personal slide Asia, Create account, Log in | lib/view/auth/onboarding_screen.dart, slide 1 of Personal | matches |
| 3570_28048 | Personal slide Send money globally | onboarding_screen.dart, slide 2 | matches |
| 3570_28075 | Personal slide Across Africa | onboarding_screen.dart, slide 3 | matches |
| 3582_32652 | Personal slide Stablecoins | onboarding_screen.dart, slide 4 | matches |
| 3846_109324 | Account type picker, nothing selected | lib/view/auth/account_type_screen.dart, unselected | matches |
| 3847_152664 | Picker, Individual selected with KYC note | account_type_screen.dart, Individual selected | matches |
| 3774_75477 | Create account sheet (Apple, Google, Email) | lib/view/auth/widgets/account_entry_sheet.dart, createAccount | matches |
| 3856_153676 | Welcome back sheet, labels "Login with ..." | account_entry_sheet.dart, logIn (labels were "Continue with ...", now "Login with ...") | fixed |
| 3801_77513 | Launch screen (Business section) | LaunchScreen.storyboard | matches |
| 3801_77529 | Business slide Pay suppliers anywhere, Open business | onboarding_screen.dart, Business slide 1 | matches |
| 3801_77558 | Business slide See your rate before you pay | onboarding_screen.dart, Business slide 2 | matches |
| 3801_77587 | Business slide Get paid in USD, GBP, and EUR | onboarding_screen.dart, Business slide 3 (art rebuilt, N132) | matches |
| 3801_77614 | Business slide Your team, your approvals | onboarding_screen.dart, Business slide 4 | matches |
| 3869_153766 | Picker, nothing selected (Business section) | account_type_screen.dart, unselected | matches |
| 3847_152891 | Picker, Business Account selected with KYB notes | account_type_screen.dart, Business selected | matches |
| 3801_77642 | Create account sheet (Business section) | account_entry_sheet.dart, createAccount | matches |
| 3804_77756 | Welcome back sheet (Business section) | account_entry_sheet.dart, logIn | fixed |

The "Switch to Zolan Business" and "Switch to Zolan Individual" links in the slide text are drawn on some frames only; the segmented Personal and Business control that every frame draws does that job (N16).

## Login (3350_651)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3351_1270 | Email and password empty, Log in disabled | lib/view/auth/login_screen.dart, empty | matches |
| 3369_2417 | Email filled and focused | login_screen.dart, typing | matches |
| 3369_2468 | Both filled, Log in enabled | login_screen.dart, ready | matches |
| 3369_2311 | Passcode, empty boxes, Face ID key | lib/view/auth/login_pin_screen.dart, empty | matches |
| 3369_2595 | Passcode, first box focused | login_pin_screen.dart, focus | matches |
| 3369_2519 | Passcode, one digit | login_pin_screen.dart, typing | matches |
| 3604_33128 | Passcode, six digits | login_pin_screen.dart, complete | matches |
| 3526_13913 | Passcode wrong, red boxes | login_pin_screen.dart, pinError with shake | matches |
| 3734_58074 | Face ID prompt (system) | lib/core/security/zl_biometrics.dart, system prompt | matches |
| 3734_58790 | Face ID success (system) | zl_biometrics.dart | matches |
| 3734_58871 | Face not recognized, try again (system) | zl_biometrics.dart, falls back to the passcode | matches |
| 3734_58959 | Face not recognized, cancel (system) | zl_biometrics.dart | matches |

All login frames draw a support chat icon top right: signed out users cannot reach support (N15, gap, not counted per frame). The passcode screen draws a Face ID key but nothing enables it in Security (N13, N201). The new one-time offer after the first sign in (Extra states, Mobbin backed) turns it on.

## Forgot password (3364_2932)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3364_3338 | Forgot Password, email, Request OTP | lib/view/auth/forgot_email_screen.dart, including the inline "This email is invalid" | matches |
| 3366_1506 | Verify your email, six boxes, Resend | lib/view/auth/forgot_otp_screen.dart, including red boxes | matches |
| 3364_3288 | Enter new password, Minimum of 8 characters | lib/view/auth/forgot_new_password_screen.dart (server errors were a toast, now inline under Confirm Password) | fixed |
| 3589_32698 | New password created successfully | lib/view/auth/forgot_success_screen.dart, body reads for the password (the frame repeats the PIN sentence, N12) | matches |

## Create account, Personal (3361_1703)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3403_4762 | Nationality, Select Country sheet | lib/view/auth/signup/signup_nationality_step.dart | matches |
| 3363_2632 | Enter your email address, keyboard, inline email errors | signup_email_step.dart, inline errors, taken email also inline | matches |
| 3363_2753 | Verify your email, Resend, Invalid code | signup_otp_step.dart, boxes red plus the "Invalid code" pill as drawn | matches |
| 3450_5287 | Personal details, country code sheet, phone error | signup_details_step.dart, inline phone error | matches |
| 3540_18286 | Create password, rule chips | signup_password_step.dart (server rejection was a toast, now inline under Confirm Password) | fixed |
| 3540_18364 | Create a new PIN | signup_pin_step.dart | matches |
| 3540_18499 | Confirm your PIN | signup_pin_confirm_step.dart (a refused PIN was a toast, now inline under the boxes with a shake) | fixed |
| 3543_23614 | PIN created successfully | lib/view/auth/signup_success_screen.dart | matches |
| 3998_171785 | Enable notifications, Skip now | lib/view/auth/signup_notifications_screen.dart | matches |
| 3722_48986 | Account created successfully sheet | signup_success_screen.dart | matches |

## Account (3430_7847)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3772_60364 | Account landing, top rows | lib/view/account/account_home_screen.dart | matches |
| 3527_9666 | Account landing, full list with Switch and Log out | account_home_screen.dart (Switch rows open the Log out sheet, N140) | matches |
| 3538_15407 | Personal details | lib/view/account/personal_details_screen.dart | matches |
| 3788_73531 | Choose Photo sheet | lib/view/account/widgets/photo_sheet.dart | matches |
| 3740_71254 | Change house address (empty, focus, filled with bill) | lib/view/account/edit_address_screen.dart (postal code error now inline from the mock) | fixed |
| 3740_71330 | Next of Kin form | lib/view/account/edit_next_of_kin_screen.dart (email and phone errors now inline from the mock) | fixed |
| 3524_12722 | No Beneficiary empty state | lib/view/account/beneficiaries_screen.dart (copy typo "recipent" fixed) | fixed |
| 3524_12867 | Beneficiaries list, Add to beneficiary | beneficiaries_screen.dart | matches |
| 3538_15989 | More sheet, Remove recipient | beneficiaries_screen.dart (sub line typo "receipt" fixed to "recipient") | fixed |
| 3944_268096 | Account verification: Verified, Verified, Under review | lib/view/account/account_verification_screen.dart, reloads on open | matches |
| 3944_268176 | Account verification: all Verified | account_verification_screen.dart | matches |
| 3772_61169 | Security list with Log in with PIN and Log in with Face ID switches | lib/view/account/security_screen.dart: the two switch rows are not built (Face ID switch stays commented out per the owner, PIN switch undefined) | gap N201 |
| 3773_64193 | Change Password | lib/view/account/change_password_screen.dart | matches |
| 3773_64195 | Change PIN: current, new, confirm | lib/view/account/change_pin_screen.dart | matches |
| 3990_170048 | Two-factor Authentication intro, Activate 2FA | lib/view/account/two_factor/two_factor_intro_screen.dart (Security row label now "Two-factor Authentication") | matches |
| 3990_170132 | Scan this QR code, key, Continue | lib/view/account/two_factor/two_factor_scan_screen.dart | matches |
| 3992_170718 | Enter your authenticator code | lib/view/account/two_factor/authenticator_code_view.dart, shared with the new login challenge | matches |
| 3991_170358 | Two-factor authentication enabled! | lib/view/account/two_factor/two_factor_done_screen.dart | matches |
| 3992_170478 | Intro with Deactivate 2FA | two_factor_intro_screen.dart, enabled (now asks to confirm first, Mobbin backed) | matches |
| 3773_74852 | No bank account | lib/view/account/bank_accounts_screen.dart, empty | matches |
| 3773_75330 | Bank account list | bank_accounts_screen.dart | matches |
| 3789_74241 | Bank account sheet, Remove bank account | bank_accounts_screen.dart, detail sheet | matches |
| 3772_61784 | Notifications, three switches off | lib/view/account/notification_settings_screen.dart | matches |
| 3988_169516 | Notifications, three switches on | notification_settings_screen.dart | matches |
| 3772_62138 | Account activity | lib/view/account/account_activity_screen.dart | matches |
| 3772_62154 | Statement of Account, empty dates | lib/view/account/statement_screen.dart | matches |
| 3772_62170 | Statement of Account, dates filled | statement_screen.dart | matches |
| 3772_62186 | Transactions | lib/view/home/transactions_screen.dart (Home agent) | matches |
| 3773_62901 | Support | lib/view/account/support_screen.dart | matches |
| 3773_62921 | Terms and Conditions | lib/view/account/legal_sheet.dart, a sheet with two rows stands in (N54) | gap N54 |
| 3773_62934 | Log out? sheet | lib/view/account/logout_sheet.dart | matches |
| 3773_63681 | Delete account, reasons | lib/view/account/delete_account_screen.dart | matches |
| 3773_63702 | Delete account, Others selected | delete_account_screen.dart | matches |
| 3773_63724 | Delete account, Others with text, Continue | delete_account_screen.dart | matches |
| 3773_63746 | Delete account? sheet, empty | delete_account_screen.dart, confirm sheet | matches |
| 3773_63784 | Delete account? sheet, "delete" typed | delete_account_screen.dart, confirm sheet | matches |

Notification settings: the frame draws three switches (Email, Both SMS and Email with the monthly charge, SMS); the app builds the same three from the mock, so the PRD review note is already met.

## Two-factor (2fa)

| Frame | Shows | App file and state | Status |
|---|---|---|---|
| 3974_164336 | Older intro with three rows (authenticator, Email address, Enter Verification code) and chevrons | the Account frames 3990_170048 and 3992_170478 draw two rows without chevrons and are built (N202) | gap N202 |

## Additions from this pass

| Addition | State |
|---|---|
| Login two-factor challenge | Built: mock login returns a challenge when the profile has authenticator 2FA on, login pushes /login/code (the shared code screen with the shake), the mock checks the code (GAPS S81) |
| Deactivate 2FA confirmation | Built from a Mobbin reference |
| Face ID enable offer | Built from a Mobbin reference, once per device after the first successful sign in, behind ZlLockPolicy.offersBiometricAfterSignIn |
| Address change sends level 2 back to review | Built, the mock decides (GAPS S80), Account verification shows Under review and a toast appears (N203) |
| Inline field errors | Forgot new password, sign up password and PIN, address, Next of Kin, login code |
