---
kind: Ask
priority: high
side: both
area: account
sources: old drafts 13; asks A24; gaps S2, S40
---

# [Backend] Notifications list and unread count

## Kind

Ask

## What we want

The notifications screen shows the user's notifications in the right tab (For you, General), they can mark all as read, and Home shows the unread count.

## Where

Home > Notifications and the Home bell.

## Why

The app builds this from transaction data today. We found no notifications endpoint (S2), and no way to know which tab a notification belongs in (S40). Is it planned, named differently, or not coming?

## How it's used and what it touches

Opening a row goes to what it is about. Connects with issue 42 and issue 68.

## Preferred delivery

Paged, newest first, with a stable id per item and the tab each belongs to. The unread count updates without a refresh.
