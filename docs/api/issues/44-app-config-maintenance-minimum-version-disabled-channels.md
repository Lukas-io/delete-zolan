# [Backend] App config: is there a source for maintenance mode, minimum version and disabled channels?

- Kind: Question
- Labels: backend, question
- Gap ids: none (BACKEND-MAP ConfigRepository)
- Status: draft (not filed)

## Kind

Question

## Summary

The app wants to read a small config at start: minimum supported app version (force update), a maintenance flag with a notice, and switches to turn off Convert or a payout channel. We found no endpoint for it. Is one planned, or should the app use a separate remote config service?

## Where

- Endpoint: none found. `GET /health` is outside `/api/v1`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Only `GET /health` exists as an unversioned call. We never found a config path in the 223 paths of the spec.

## What came back

`GET /health` (#0001):

```json
{ "status": "ok" }
```

It has no version, maintenance or channel fields.

## What we expected

A decision. Either a public `GET /api/v1/config` (or similar) with the fields below, or a statement that the app should use another service.

Fields we would read: `minSupportedVersion`, `updateUrl`, `isMaintenance`, `notice`, `isConvertDisabled`, `disabledChannels`.

## Why it matters for the app

App start, Convert and Payout guards. Workaround exists: ship with no config and a client side switch. Without it, the app cannot force an update or stop money flows during an outage.

## Proof

Call #0001. Nothing else in the spec.

Full requests and responses: docs/api/log/

## What we need from backend

1. A decision: is a config endpoint planned? If yes, the path, whether it needs a token, and the field list.
2. An answer: what should the app do on a `503` or a maintenance window today?
