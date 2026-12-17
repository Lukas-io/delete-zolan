---
kind: Ask
priority: high
side: both
area: wallets
sources: asks A26; gaps S104, S91, E2
---

# [Backend] Saved bank accounts

## Kind

Ask

## What we want

The user can see, add and delete saved bank accounts for withdrawals, and pick from the banks supported in their country. Adding a bank account asks for the PIN when the rules say so.

## Where

Account > Bank accounts, Wallets > Withdraw > Select bank account > Add your bank account.

## Why

The list of banks works from `GET /paystack/banks` (280 banks, #0091). `GET /kora/banks` answers 500 (issue 18). Nothing saves a bank account for withdrawals or checks the PIN for it, so the app uses a mock.

## How it's used and what it touches

The user adds an account, sees the holder name (issue 44), and later picks it on Withdraw. Connects with issue 03, issue 07 and issue 44.

## Preferred delivery

The banks per country, display-ready and in display order, and the user's list with a stable id per item so a list can update in place.
