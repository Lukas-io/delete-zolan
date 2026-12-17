---
kind: Ask
priority: high
side: both
area: wallets
sources: old drafts 19, 47; asks A19; gaps S6, S66, F4
---

# [Backend] Wallets for a brand new user

## Kind

Ask

## What we want

A new user has their wallets ready as soon as they see Home. The app also gets the list of wallet currencies (names, symbol, decimals, which ones are stablecoins, which is the default to convert into and to fund with), including the yuan wallet.

## Where

Home, Wallets, Convert.

## Why

The app shows wallets straight away but the server gives a new user none (#0021, #0022). CNY is not a wallet currency in the account calls (F4). The currency list is served by the app itself today. We have also never seen an account item, because the test user has no wallet.

## How it's used and what it touches

Home and Wallets draw the cards in the order given. Connects with issue 37, issue 38 and issue 39.

## Preferred delivery

Everything the wallets screen shows in one response, already in display order, with display-ready amounts formatted per currency and a stable id per wallet.

## Evidence

Calls #0021, #0022, #0027, #0168.

## Open questions

1. Please send an example response for each kind of account (the field list).
2. What is in `pending`, and when does an account leave it?
3. Does a new user get any wallet by default? Is CNY a wallet currency?
