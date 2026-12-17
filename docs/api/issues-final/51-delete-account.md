---
kind: Ask
priority: high
side: both
area: account
sources: old drafts 13; asks A34; gaps S4
---

# [Backend] Delete account

## Kind

Ask

## What we want

The user can delete their account, with the list of reasons to choose from. If money or pending payments remain, the user is told which and why.

## Where

Account > Delete account.

## Why

The screen exists but we found no delete call. Closing an account with money in it must be refused with a clear reason. What does the server do with money and records on delete?

## How it's used and what it touches

The user picks a reason, enters the PIN and sees the result. Connects with issue 03 and issue 32.

## Preferred delivery

The list of reasons display-ready, and refusals with a short message and a code we can branch on.
