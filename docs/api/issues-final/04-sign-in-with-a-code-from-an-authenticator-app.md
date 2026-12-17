---
kind: Ask
priority: blocking
side: both
area: auth
sources: asks A1; gaps S81, F3
---

# [Backend] Sign in with a code from an authenticator app

## Kind

Ask

## What we want

When a user has two-factor on with an authenticator app, signing in asks for a code and only opens the session once the code is right. A wrong code and too many tries get clear answers.

## Where

Login > password step, then Login > Code screen.

## Why

The email code path already works on the server: login answers that a code is needed and emails one (F3). Building that screen is app work, so it is not asked here. Authenticator users have no path. The server has no login answer that says an authenticator code is needed and no call that checks one (S81), so the app fakes the challenge.

## How it's used and what it touches

After the password the app shows the code screen, with a resend countdown. A right code opens Home. Connects with issue 31 (setting it up), issue 13 (session life) and issue 32 (wrong code, too many tries).

## Preferred delivery

The password step says clearly that a code is needed, which kind (email or authenticator), and how long until a resend. The code step returns the signed in session. Wrong code errors carry a short message to show as-is and a code we can branch on.
