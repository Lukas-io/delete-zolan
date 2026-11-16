---
name: Backend report
about: Something the mobile team found while calling the API (a bug, a gap between the API and the app, a question, or a docs problem)
title: "[Backend] "
labels: backend
---

## Kind

<!-- Keep one: Bug · Gap · Question · Docs -->

## Summary

<!-- One or two sentences. What is wrong or unclear, in plain words. -->

## Where

- Endpoint: `METHOD /api/v1/...`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: <!-- email or user id of the test account, never a real customer -->

## What we sent

```http
METHOD /api/v1/...
```

```json
{}
```

## What came back

<!-- Status code and body. Remove tokens, passwords, PINs and ID numbers. -->

```json
{}
```

## What we expected

<!-- The behaviour that would let the app work, or the question we need answered. -->

## Why it matters for the app

<!-- Which screen or flow is blocked or affected, and how badly: Blocks the flow · Workaround exists · Minor. -->

## Proof

<!-- Call numbers from docs/api/log (for example #0076, #0081). Every call is logged there with its full request and response. -->

## What we need from backend

<!-- Keep one or more: a fix · the field list · a decision · an answer. -->
