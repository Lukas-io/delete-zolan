---
kind: Ask
priority: blocking
side: both
area: send
sources: asks A7; gaps S17, S68, M3, F1
---

# [Backend] Send a payment, start to finish

## Kind

Ask

## What we want

The user can pay someone abroad through each route the app offers: bank account, wallet, Alipay, WeChat and crypto. For each route the server tells the app what to ask for and what the limits and fees are.

## Where

Send > Currency > Recipient > Recipient details > Amount > Review > PIN > Success (or Failed).

## Why

The recipient form (country, recipient type, payment type, bank, account type, network, state) and the rules for account number length and format are kept in the app. The real payment could not be mapped from the server's answers, so no real payment can go out. The China flow also has extra steps (invoice, receipt) with no screen.

## How it's used and what it touches

Each choice on the form changes what the next screen asks. The review screen shows the fee, rate and total, then the PIN is entered. Connects with issue 03, issue 44, issue 45, issue 46, issue 48 and issue 49.

## Preferred delivery

Everything one screen needs in a single response, already in display order: which questions to ask for the chosen route, the options for each, the limits, and the rules for each answer, so the phone does not guess. Errors say which field is wrong.

## Related

Issue 09 asks for the field list of the transfer quote and recipient calls. Issue 20 covers the PIN length check on transfer.
