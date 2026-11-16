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
