---
kind: Ask
priority: high
side: business
area: business
sources: asks A39; gaps BZ5, BZ10
---

# [Backend] Telling the phone when verification finishes

## Kind

Ask

## What we want

The phone learns when business verification is done and the business bank account is created, or when it is rejected, with what to fix and how long it should take.

## Where

Verification completed, Account > Verification, Business Home.

## Why

The mock flips the state after a delay. Which step to fix and the estimated time are not served.

## How it's used and what it touches

Connects with issue 11, issue 42 and issue 53.

## Preferred delivery

A status that changes over time and reaches the phone without a refresh, plus a push. Display-ready reason and time.
