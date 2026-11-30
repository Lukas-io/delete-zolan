# [Backend] Kenya payouts: how does a user join the waitlist?

- Kind: Question
- Labels: backend, question
- Gap ids: none (BACKEND-MAP section 2)
- Status: draft (not filed)

## Kind

Question

## Summary

The Rates screen in the new design says payouts to Kenya are coming soon and offers to join a waitlist. We found no endpoint to record that. Is there one planned, or should the app only show the message?

## Where

- Endpoint: none found
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Nothing sent. The spec has no waitlist, interest or notify path. The nearest country data is `GET /transfer/supported-countries` (#0034), which has no status field.

## What came back

Not applicable. There is no call to make.

## What we expected

A decision. Either an endpoint that stores the user's interest by country (for example `POST /transfer/waitlist` with `countryIsoCode`) and returns success, or an answer that the waitlist is handled outside the API.

A `status` or `comingSoon` flag on each country in `/transfer/supported-countries` would also let the app stop hard coding Kenya (see draft 36).

## Why it matters for the app

Rates, Kenya screen. Minor. The app can show the message with no waitlist action.

## Proof

Spec review and call #0034. No call proves it because no endpoint exists.

Full requests and responses: docs/api/log/

## What we need from backend

1. A decision: is there a waitlist endpoint, and what are its fields?
2. An answer: how does the app learn that a corridor is coming soon rather than live?
