---
kind: Ask
priority: high
side: personal
area: wallets
sources: old drafts 32; asks A21; gaps S15, S36
---

# [Backend] GBP and EUR accounts and account terms

## Kind

Ask

## What we want

The user can ask for a pound or euro account and see their account details. The request sheet shows the account types per currency (for example ACH and wire for dollars), the maintenance fee, the transaction fee range and whether a currency is available or "Coming soon".

## Where

Wallets > Get account (Request for GBP account, Request for EUR account), Account details.

## Why

Every currency list the server gives names only naira, dollar and yuan. The terms are written in the app.

## How it's used and what it touches

The user reads the terms and requests the account. Connects with issue 36 and issue 33.

## Preferred delivery

Display-ready terms per currency, and a request status that changes over time and reaches the phone without a refresh.

## Evidence

Calls #0042, #0063, #0164, #0167, #0169.

## Open questions

1. Does the account provision call accept GBP and EUR? If not, is it planned, and when?
2. Which account details come back for each (sort code, IBAN, account number, account name, bank name)?
3. Which KYC tier is needed? Are GBP and EUR for both Individual and Business?
4. What can the user do with a GBP or EUR balance: add money, convert, send?
