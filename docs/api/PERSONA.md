# Persona

One test customer. Every call in the log that needs an account is made as this person.

## Adaeze Okonkwo

| Field | Value |
|---|---|
| Who | Owner of a small Lagos shop that imports phone accessories and pays suppliers in China |
| First name | Adaeze |
| Last name | Okonkwo |
| Business name | Ada Imports |
| Country | Nigeria |
| Email | `adaimports1116@fldubai.com` (disposable inbox on mail.tm, read with `tool/api/inbox.py`) |
| Phone | `+2348000000117` (toll-free range, so no stranger is texted; it cannot receive codes) |
| Password, PIN | in `.session.json`, never in the log |
| User id | `cmwixuhfm00020xpk5ocdmwmq` |
| Username the server gave her | `adaimports101` (email alias `adaimports101@zolan.com`) |

## What she wants to do

1. Create an account and verify it.
2. Set a transaction PIN.
3. See her balances and get account details to add naira.
4. Convert naira to dollars.
5. Pay a supplier in China.
6. Send money to a Nigerian bank account.

## State

| Date | What changed | Call |
|---|---|---|
| 2026-11-16 | Persona written | |
| 2026-11-16 | First registration with `adaeze.okonkwo1116@sharklasers.com` and phone `+2348000000116`. That inbox dropped the email body, so the code was never read. This account stays unverified on staging. | #0016 |
| 2026-11-16 | Registered again with the mail.tm inbox | #0017 |
| 2026-11-16 | Email verified, signed in | #0018 |
| 2026-11-16 | Onboarding completed (country NG, referral "friend", interests: pay suppliers fast, buy RMB with NGN) | #0038 |
| 2026-11-16 | Transaction PIN set (6 digits) | #0039 |
| 2026-11-16 | Still: no KYC (tier NONE), no accounts, no money | #0041, #0021 |
| 2026-11-16 | Middle name set to Ngozi; PIN and password changed, then password reset (current values are in the session file) | #0184, #0193, #0197, #0208 |
| 2026-11-16 | China sender details saved; one Alipay beneficiary (Wei Zhang) kept | #0221, #0232 |
| 2026-11-16 | Ends logged in, two factor on | #0247, #0248 |
| 2026-11-16 | Edge pass: duplicate email and phone registration, unknown-email login, dropped-signup recovery, long and odd profile input, cross-account access, paging limits, idempotency. Middle name left as Ngozi. | #0257 to #0301 |

## Second account: the product owner, for real identity verification

Adaeze is made up, so she cannot pass an identity check. With their consent, a second staging account is registered in the product owner's own name, so the KYC flow can be walked. Tools pick this account with `ZOLAN_PERSONA=wisdom`.

| Field | Value |
|---|---|
| Name | Wisdom Iyamu |
| Business name | Wisdom Iyamu Ventures |
| Email | `zolantest1116b@fldubai.com` (disposable inbox) |
| Phone, NIN | their own; kept only in the local session file and masked as `[private]` in every log |
| User id | `cmwiz6no2000o0xpkk5jygyxa` |

| Date | What changed | Call |
|---|---|---|
| 2026-11-16 | Registered, email verified, onboarded, PIN set | #0249 to #0252 |
| 2026-11-16 | Tier 1 verification session created (Dojah, test mode). Status `CREATED`; waiting for the widget (face step) to be completed by a person. | #0254, #0255 |
