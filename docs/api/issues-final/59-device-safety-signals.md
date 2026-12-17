---
kind: Ask
priority: normal
side: both
area: auth
sources: asks A42; gaps S98
---

# [Backend] Device safety signals

## Kind

Ask

## What we want

The app tells the server if the phone looks unsafe (rooted, debugger, tampered app, emulator), and the server may restrict money actions or end the session. A new device waits a cooling off period before it is trusted.

## Where

After sign in, Send, Convert, Withdraw.

## Why

The app collects the signals but has nowhere to send them.

## How it's used and what it touches

The user sees a notice that explains what is restricted and for how long. Connects with issue 33 and issue 46.

## Preferred delivery

A clear answer about what is allowed on this device and until when, display-ready.
