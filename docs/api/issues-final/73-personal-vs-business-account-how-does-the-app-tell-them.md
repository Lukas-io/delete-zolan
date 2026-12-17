---
kind: Question
priority: high
side: both
area: business
sources: old drafts 27; asks A9, A12, A35; gaps B5, F10
---

# [Backend] Personal vs Business account: how does the app tell them apart?

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) asks the user to pick "Individual" or "Business Account" first, and then shows two different apps (Personal and Business). We found no field, endpoint or role that records which one the user chose. We need to know what a Business account is on the server: a merchant, a normal user with a flag, or something else.

## Where

- Endpoint: `POST /api/v1/auth/register`, `POST /api/v1/auth/complete-onboarding`, `GET /api/v1/user/me`, and the `/merchant/*` and `/internal/merchants/{userId}/promote` paths
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

Register (#0013). It has `businessName` and no account type:

```http
POST /api/v1/auth/register
```

```json
{ "email": "[test email]", "firstName": "[name]", "lastName": "[name]", "businessName": "[name]", "phoneNumber": "[private]", "password": "[redacted]" }
```

Then `GET /user/me` (#0183). We made no `/merchant/*` call.

## What came back

`/user/me` (#0183, trimmed). Nothing in it says Individual or Business except `businessName`, and register requires that for everyone:

```json
{ "id": "[id]", "businessName": "[name]", "roles": ["USER"], "kycTier": "NONE", "hasOnboarded": true }
```

The same email cannot register twice (#0262), so one email cannot be both an Individual and a Business.

What the spec shows about merchants (read only, never called):

| Path | What it looks like |
|---|---|
| `/merchant/auth/sign-in`, `/merchant/auth/verify-otp`, `/merchant/auth/refresh` | A separate sign-in and token family. We found no `/merchant/auth/register`. |
| `/merchant/integration/keys`, `/merchant/integration/widget-sessions` | API keys and an embeddable widget with its own customers |
| `/merchant/dashboard/*`, `/merchant/details` | Overview, transactions, export, company details and logo |
| `POST /internal/merchants/{userId}/promote` | Staff only. A user becomes a merchant when Zolan staff promote them. |

The new design's Business account has KYB, a team with roles, and transfer approvals. None of that is under `/merchant/*`. It reads like a consumer style account with business features, not an API product for outside companies.

## What we expected

One clear answer to: what is a Business account on the server, and how does the app read and set it.

## Why it matters for the app

Onboarding, Create Account (Business), Home (Business), Account (Business), KYB and the team screens. Blocks the flow: the app cannot show the right experience, and cannot start KYB or the team screens, until it can tell the two account types apart. Also decides whether Business users sign in at `/auth/verify` or at `/merchant/auth/sign-in`.

## Proof

Calls #0013, #0183, #0262. The merchant paths come from the Swagger spec only. Full requests and responses: docs/api/log/

## What we need from backend

1. Is a Business account (a) a merchant, (b) a normal user with a flag or type, or (c) something else? If (a), how does a user become one without staff calling the promote path?
2. Which field holds the type (for example `accountType` on register or onboarding), what are its values, and does `/user/me` and the login response return it?
3. Can the type be changed later (the design's intro has "Switch to Zolan Business" and "Switch to Zolan Individual"), or is it fixed at sign up? Can one person hold both?
4. Which sign-in does a Business user use: `/auth/verify`, or `/merchant/auth/sign-in`?
5. Is `businessName` still required at register for an Individual (see issue 30)?
6. Where do KYB, team roles and approvals live for this type (see issues 52 and 11)?
