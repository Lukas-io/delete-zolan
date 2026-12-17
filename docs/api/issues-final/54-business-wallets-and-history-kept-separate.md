---
kind: Ask
priority: high
side: business
area: business
sources: asks A37; gaps BZ40
---

# [Backend] Business wallets and history kept separate

## Kind

Ask

## What we want

A business sees its own wallets and its own transaction history, not the personal ones.

## Where

Business Home, Wallets, Transactions, Send.

## Why

Nothing in the requests says which account is meant, so the app cannot tell them apart.

## How it's used and what it touches

Connects with issue 36, issue 40 and issue 53.

## Preferred delivery

The app tells the server which account is active, and every list is scoped to it.
