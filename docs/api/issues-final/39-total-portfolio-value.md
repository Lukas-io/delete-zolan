---
kind: Ask
priority: high
side: both
area: wallets
sources: asks A22; gaps S103
---

# [Backend] Total portfolio value

## Kind

Ask

## What we want

Home shows one total across all wallets in a single display currency, and a value per wallet.

## Where

Home.

## Why

The app adds the wallets up using its own rate table. `GET /account/portfolio-balance` exists per currency, but a total across currencies in one display currency is unproven (#0043 to #0045 are all zero).

## How it's used and what it touches

The big balance on Home. Connects with issue 36 and issue 49.

## Preferred delivery

Display-ready total and per wallet values, formatted per currency, using the same rates the user will get when converting.
