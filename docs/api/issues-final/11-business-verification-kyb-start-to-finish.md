---
kind: Ask
priority: blocking
side: business
area: business
sources: old drafts 20, 29; asks A9; gaps BZ1, BZ3, B6, F2
---

# [Backend] Business verification (KYB), start to finish

## Kind

Ask

## What we want

A business can submit its profile, address, owners and directors, and documents, and see its verification status. Owners should be able to be invited to verify themselves.

## Where

Business onboarding > Business information, Business address, Who owns or controls this business, Upload business document, and Account > Verification.

## Why

The design collects company type, industry, annual turnover, source of income, monthly volume, payouts per month, address and one document. The server has two candidates for KYB (the tier 3 steps and a long `POST /kyc/submit` form). Their bodies do not match the design, and there is no turnover or payouts field. No screen exists for inviting an owner.

## How it's used and what it touches

The app collects the answers over several pages and submits once. Connects with issue 55 (option lists and errors), issue 56 (the result) and issue 53.

## Preferred delivery

One agreed route for the business, with progress that can be saved and resumed. Display-ready status. Errors say which field and why.

## Evidence

Calls #0094, #0096, #0175. The server wants 25 fields on `POST /kyc/submit` (#0175).

## Open questions

1. Is KYB the tier 3 steps, `POST /kyc/submit`, or both in order? What does each unlock?
2. Does tier 3 need tier 1 first? (`canStart` was false at tier NONE, #0094.)
3. What is the request body of each tier 3 step?
4. Where do Annual Turnover and Expected payouts per month go? Add fields, or drop them from the design?
5. Which server fields are optional (trading name, RC number, TIN, description, business email, utility bill, memorandum)? Are the PEP and terms declarations required?
6. The design has one document upload. Does the server accept one, or does it need all three?
7. Is there a gender field for owners?
8. Company Type: is the right list `businessType` (six values) or the CAC `company_type` (five values)?
9. Is the owner and director list the same as the team? (See issue 52.)

## Related

Issue 73 (what a Business account is) decides where KYB lives.
