# [Backend] Tier 1 completed call: who confirms the result, and does test mode ever confirm?

- Kind: Question
- Labels: backend, question
- Gap ids: E19, F7, T2
- Status: draft (not filed)

## Kind

Question

## Summary

`POST .../completed` returned `200` for a session where the Dojah widget never ran. The tier was not granted, so nothing is bypassed. We need to know what moves a session from `PROCESSING` to verified: a job that asks Dojah, a webhook from Dojah, or staff. And on staging, in Dojah test mode, does that ever happen without a camera.

## Where

- Endpoint: `POST /api/v1/kyc/tier-1/sessions/{referenceId}/completed`, `GET /api/v1/kyc/tier-1`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

With the owner's go-ahead we started a tier 1 session (#0254) and called completed without running the widget (#0305). Then we polled the state (#0306, #0309):

```http
POST /api/v1/kyc/tier-1/sessions/{referenceId}/completed
Authorization: Bearer [redacted]
```

```http
GET /api/v1/kyc/tier-1
```

## What came back

Completed, `200` (#0305):

```json
{ "success": true, "message": "Tier 1 verification submitted for confirmation.", "data": { "tier": "NONE", "tierActivatedAt": null, "verification": { "status": "PROCESSING", "providerStatus": "WidgetCompleted" } } }
```

Polls (#0306, #0309), tier still `NONE`, `canRetry` still true, status still `PROCESSING`. Before the call the status was `CREATED` and `providerStatus` null (#0255).

## What we expected

An answer to which party confirms the result and when. If the server trusts the app, say so. If a job or webhook decides, how long it takes and what the final statuses are (verified, failed, and the reason shown to the user).

## Why it matters for the app

Add money, every wallet, Convert, Withdraw, Payout. Blocks the flow: no tier means no wallets, accounts or money on staging, and we cannot do the face step from a terminal. The app also needs to know how long to show a waiting screen.

## Proof

Calls #0254, #0255, #0305, #0306, #0309. See also draft 15.

Full requests and responses: docs/api/log/

## What we need from backend

1. An answer: what confirms tier 1 after `completed`? A Dojah webhook, a polling job, or staff?
2. An answer: in staging test mode, does `PROCESSING` ever turn into verified without a person at a camera? If not, how do we approve a test user (draft 15)?
3. The final status values and the failure reasons.
