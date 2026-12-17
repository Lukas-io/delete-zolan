---
kind: Ask
priority: blocking
side: both
area: wallets
sources: asks A5; gaps S102
---

# [Backend] Deposits that land and show up

## Kind

Ask

## What we want

When a deposit arrives from the bank or the chain, the user sees the new transaction and the new balance without doing anything.

## Where

Wallets > Add money > "I have paid", then Home and Wallets.

## Why

The app polls after the user taps "I have paid". In the mock the deposit lands after a delay. Without a real signal the user stares at a spinner.

## How it's used and what it touches

The pending deposit turns into a completed one and the balance updates. Connects with issue 41 and issue 42 (a notification when it lands), issue 37 and issue 40.

## Preferred delivery

A status that changes over time (waiting, received, failed) and reaches the phone without a refresh, with a stable id per transaction so the list can update in place.

## Related

Issue 02 asks how to fund test users on staging.
