# [Backend] KYB: tier 3 or /kyc/submit, and design fields with no home

- Kind: Question
- Labels: backend, question
- Gap ids: B6, F2
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a business verification flow ("Complete your KYB"). The server has two candidates for it: `/kyc/tier-3/*` and `POST /kyc/submit`. They do not match the design, and some design fields have no field on the server. We need to know which one KYB is, and what to send.

## Where

- Endpoint: `POST /api/v1/kyc/submit`, `/api/v1/kyc/tier-3/*`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

An empty body to `POST /kyc/submit` to read the required fields (#0175). We never called the `/kyc/tier-3/*` writes. `GET /kyc/tier-3` answered with `canStart` false for a user at tier `NONE` (#0094).

## What came back

`POST /kyc/submit` wants these (#0175, grouped):

| Group | Fields |
|---|---|
| Business | registered name, trading name, `rcNumber`, `tinNumber`, `businessType` (six values), `industry` (fifteen values), `businessDescription`, `businessEmail` |
| Money | `monthlyVolume` (five bands), `sourceOfFunds` (six values) |
| Address | `streetAddress`, `city`, `state`, `postalCode`, `country` |
| Documents | `cacCertificateUrl`, `utilityBillUrl`, `memartUrl` |
| People and consent | `representatives`, `pepDeclaration`, `termsDeclaration`, `phoneVerified` |

`/kyc/tier-3/*` has `start`, `business`, `business/verify`, `documents`, `people`, `declaration` and `submit`. Their bodies are unknown.

## What we expected

Which of the two is KYB, and the field list. What the new design collects:

| Design step | Design label | Server home |
|---|---|---|
| Checklist | "Business information", "Business Address", "Business Document", "Team" | tier 3 steps, if that is KYB |
| Business information | "Company Type" | `businessType`, or CAC `company_type` (two different lists, six and five values) |
| | "Industry" | `industry` |
| | "Annual Turnover" | none |
| | "Primary Source of Income" | `sourceOfFunds` |
| | "Monthly transaction volume" | `monthlyVolume` |
| | "Expected number of payouts per month" | none |
| Address | "Enter your business address" | address fields |
| Document | "Upload business document" with "Choose File" (one file) | three files on `/kyc/submit` |
| Team | "Who owns or controls this business?" with "Gender" | `representatives` or `/kyc/tier-3/people`. No known gender field. |

The server wants things the design does not ask for: trading name, `rcNumber`, `tinNumber`, `businessDescription`, `businessEmail`, the two extra documents, and the three declarations.

## Why it matters for the app

Home (Business) and KYB. Blocks the flow: the app cannot build the screens until the field list is settled, and cannot submit with fields missing.

## Proof

Calls #0094, #0096, #0175. Full requests and responses: docs/api/log/

## What we need from backend

1. Is KYB `/kyc/tier-3/*`, `POST /kyc/submit`, or both in order? What does each unlock?
2. Does tier 3 need tier 1 first (`canStart` was false at tier `NONE`)?
3. The request body for each `/kyc/tier-3/*` step.
4. Where do "Annual Turnover" and "Expected number of payouts per month" go? Add fields, or drop them from the design?
5. Which server fields are optional, so the design can leave them out (trading name, RC number, TIN, description, business email, utility bill, memorandum)? Are the declarations (PEP, terms) required?
6. The design has one document upload. Does the server accept one, or does it need all three?
7. Is there a `gender` field for owners?
8. "Company Type": which list is right, `businessType` or the CAC `company_type`? The design's own option list is not in the export, so we will match it to yours.
9. Is the owner and director list ("Who owns or controls this business?") the same as the team (see draft 28)?

See also draft 20 (what `/kyc/submit` is for) and draft 27 (what a Business account is).
