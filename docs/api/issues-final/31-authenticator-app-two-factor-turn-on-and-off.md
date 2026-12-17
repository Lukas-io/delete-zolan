---
kind: Ask
priority: high
side: both
area: auth
sources: asks A13; gaps S21, S55
---

# [Backend] Authenticator app two-factor: turn on and off

## Kind

Ask

## What we want

The user can set up two-factor with an authenticator app, confirm it with a six digit code, and turn it off again.

## Where

Account > Security > Two-factor, including Deactivate.

## Why

Email two-factor works (`PATCH /user/security/two-factor`, flag `emailTwoFactorEnabled`). The authenticator option is a mock today, so a user cannot actually protect their account with it (S21, S55).

## How it's used and what it touches

The app shows the setup code or QR, asks for a code to confirm, then shows the new state. Turning it off asks for the password or PIN. Connects with issue 04.

## Preferred delivery

Everything the setup screen shows in one response (what to scan and what to type by hand). A clear on or off state after each change.
