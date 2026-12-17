---
kind: Ask
priority: high
side: both
area: account
sources: asks A16; gaps S99, S74
---

# [Backend] What the user is allowed to do, with the reason

## Kind

Ask

## What we want

For each money action (send, convert, add money, create account, withdraw, add recipient, add bank account, export statement), the server tells the app if it is allowed now, and if not, why. It also says whether verification is complete and whether to show the verify card.

## Where

Home (verify card and action buttons), Send, Convert, Withdraw, Add money.

## Why

The app guesses from the verification level and local switches. `GET /kyc/limits` and the tier fields on the profile give part of it, but nothing says allowed or not per action with a reason. The server only refuses once the user is already in the flow (403 `KYC_TIER_REQUIRED`).

## How it's used and what it touches

Buttons are enabled or disabled up front, with a notice that explains the reason and what to do. Connects with issue 01, issue 34 and issue 59.

## Preferred delivery

One answer for the whole app that says allowed or not per action, with a reason and a short message, and how long it can be trusted.
