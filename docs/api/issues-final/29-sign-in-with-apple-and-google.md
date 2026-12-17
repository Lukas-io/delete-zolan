---
kind: Ask
priority: high
side: both
area: auth
sources: asks A10; gaps S93
---

# [Backend] Sign in with Apple and Google

## Kind

Ask

## What we want

Users can sign in or sign up with Apple or Google.

## Where

Sign in sheet and Sign up.

## Why

Both buttons are drawn but do nothing. It is not defined what happens when the email already has a password account, or how a new Apple or Google user gives a phone number, PIN and account type.

## How it's used and what it touches

After the Apple or Google sheet the user either lands on Home or continues the missing sign up steps. Connects with issue 30 and issue 03.

## Preferred delivery

A clear answer after the identity check that says which steps the user still owes, and a normal signed in session when none.
