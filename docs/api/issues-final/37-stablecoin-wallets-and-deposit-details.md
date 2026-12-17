---
kind: Ask
priority: high
side: both
area: wallets
sources: old drafts 19; asks A20; gaps S5, S35
verified: no
---

# [Backend] Stablecoin wallets and deposit details

Unverified: this could not be fully checked against the live server (it needs a funded or tier 2 test user, or a real request body).

## Kind

Ask

## What we want

Users can hold and receive USDT and USDC. When adding money in a stablecoin the screen shows the supported networks (Solana, Polygon, Ethereum, Base, Sui, BNB Smart Chain), the address to pay to on the chosen network, the minimum deposit, the fee, the rate and how long it takes. The same choice of cash or stablecoin balance exists on payout.

## Where

Wallets > Add USDT or Add USDC > Select network, Send > Currency (Stablecoin group), Payout > Select balance.

## Why

The server names only NGN, USD and CNY as wallet currencies. USDT and USDC appear as codes only in the transfer reference data (#0031, #0033). The new design adds stablecoins, networks and a choice of balance on onboarding, payout and deposit, all answered by the mock.

## How it's used and what it touches

The user picks a network and sees the address to copy. Connects with issue 06, issue 36, issue 08.

## Preferred delivery

The networks, then everything the address screen shows for the chosen network in one response, with display-ready fee, rate and time.

## Open questions

1. Will USDT and USDC wallets exist? If yes, when, and under which currency codes?
