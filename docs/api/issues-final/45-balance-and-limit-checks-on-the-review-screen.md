---
kind: Ask
priority: high
side: both
area: send
sources: asks A28; gaps S67
verified: no
---

# [Backend] Balance and limit checks on the review screen

Unverified: this could not be fully checked against the live server (it needs a funded or tier 2 test user, or a real request body).

## Kind

Ask

## What we want

Before the user confirms a convert, withdrawal or payment, the server says if the balance covers it, the payout currency's decimals, and which proof the user needs to provide.

## Where

Convert, Withdraw > Amount, Send > Review.

## Why

The app checks the balance itself. This has not been checked against a funded account.

## How it's used and what it touches

The Continue button turns off with a reason when the balance is short. Connects with issue 07, issue 08, issue 10 and issue 33.

## Preferred delivery

Part of the same answer the review screen already shows, display-ready.
