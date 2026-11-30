# [Backend] The personal KYC questionnaire in the new design has no endpoint

- Kind: Question
- Labels: backend, question
- Gap ids: S8
- Status: draft (not filed)

## Kind

Question

## Summary

The new design (Figma, 2026-11-30) has a long personal KYC form after the Dojah step. We found no endpoint that names any of its fields. `POST /kyc/draft` takes a free `data` object and might hold them. Where do these answers go, and what are the field names?

## Where

- Endpoint: `POST /api/v1/kyc/draft`, `GET /api/v1/kyc/draft`, `POST /api/v1/uploads/signature`
- Server: staging (`zolan-api-production.up.railway.app`)
- Test user: staging test account (no real customer)

## What we sent

An empty body to read the required fields (#0174):

```http
POST /api/v1/kyc/draft
```

```json
{}
```

## What came back

`400` (#0174):

```json
{ "success": false, "message": "Validation failed", "errors": [ { "field": "data", "message": "Invalid input: expected record, received undefined" }, { "field": "currentStep", "message": "Invalid input: expected number, received undefined" } ] }
```

So the server takes any object in `data` and a step number. The only other related field is the business enum on `POST /kyc/submit` (#0175), which is not for personal users.

## What we expected

The field names and allowed values for the form below, or a decision that the form is not coming. What the new design asks, with its own labels:

| Section | Design label |
|---|---|
| Personal and Employment Information | "Employment Status", "Nationality", "Monthly Income" |
| Source of Funds | a yes or no with an amount, and "How do you receive these funds?" |
| Source of Funds Documents | an upload |
| Source of Wealth | "Source of Wealth", "Primary Source of Wealth", "Years Earning from Primary Source" |
| Intended use | "Intended Use of Zolan", "Primary Purpose of Using Zolan" |
| Volume | "Expected Monthly Transaction Volume", "Average Transaction Amount", "Expected Transaction Frequency" |
| Counterparties | "Who Are You Transacting For?", "Who Do You Usually Send Funds To?", "Primary Transfer Purpose" |

Close but not the same: onboarding `primaryInterests` (a fixed list of seven), China `recipientRelationship` (#0230) and `paymentPurpose` (#0124).

## Why it matters for the app

Home (Personal), Verify your account. Blocks the flow if the form is required for a tier. Workaround exists if it is not: skip it.

## Proof

Calls #0174, #0175. Full requests and responses: docs/api/log/

## What we need from backend

1. Is this form required, and for which tier (tier 1, tier 2, or later)?
2. Where do the answers go: `POST /kyc/draft` with a `data` object? If yes, the keys, types and allowed values for each label above.
3. What is `currentStep` (a number from where to where)?
4. Source of Funds Documents: `POST /uploads/signature` gives a signed upload (#0145). Which call says that the uploaded file belongs to this user's KYC?
5. Does anything else in the flow need the user to confirm the answers (a submit call)?

See also draft 20 for the Dojah step and the order of KYC steps.
