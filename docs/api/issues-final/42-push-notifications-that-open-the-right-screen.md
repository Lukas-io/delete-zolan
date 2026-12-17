---
kind: Ask
priority: high
side: both
area: account
sources: old drafts 13; asks A25; gaps S16
---

# [Backend] Push notifications that open the right screen

## Kind

Ask

## What we want

The user receives a push when something happens (deposit landed, payment status, verification result) and tapping it opens the right screen.

## Where

Any screen, then the matching target: Transaction detail, KYC, Notifications.

## Why

The phone registers for pushes after sign in and unregisters on sign out, but we found no way for the server to hold the phone's push id or to send to it (S16). A tap opens the notifications list because the app is not told where to go. Is it planned, and how does the app tell the server about the phone?

## How it's used and what it touches

Connects with issue 06, issue 41, issue 56.

## Preferred delivery

Each push says which screen it opens and which item it is about. Sign out stops pushes to that phone.
