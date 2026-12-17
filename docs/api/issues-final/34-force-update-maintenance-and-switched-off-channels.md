---
kind: Ask
priority: high
side: both
area: account
sources: old drafts 44; asks A17; gaps S100
---

# [Backend] Force update, maintenance and switched-off channels

## Kind

Ask

## What we want

The app learns, at start and while it runs, whether this version is too old, whether the service is in maintenance, whether a notice should show, and which channels (bank, Alipay, WeChat, crypto, convert) are switched off.

## Where

App start, Home banner, Convert, Send.

## Why

Today these are local switches. We found no source for them (#0001). Without them the team cannot stop an old version or close a channel in an emergency.

## How it's used and what it touches

An old version sees a blocking update screen. A closed channel is greyed with a message. Connects with issue 33 and issue 57.

## Preferred delivery

One small answer the app can read at start and re-read every few minutes, with display-ready messages.

## Open questions

1. What should the app do today on a 503 or during a maintenance window?
