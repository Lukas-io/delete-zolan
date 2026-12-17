---
kind: Ask
priority: high
side: business
area: business
sources: asks A38; gaps BZ2, BZ50, S75
---

# [Backend] Business forms: option lists and field errors

## Kind

Ask

## What we want

The option lists on the Business forms (company type, industry, annual turnover, source of income, monthly volume, payouts per month, address proof type, ID type, gender, document slots) and the owner rules (minimum and maximum age, ownership bounds) come from the server. Errors on the forms say which field and why.

## Where

Business onboarding sheets, Business information, Business address, Team > Add team member, KYB owners.

## Why

Lists and rules live in the app, so a change needs an app release. Field errors are local.

## How it's used and what it touches

Each sheet shows the options in order. Errors show under the field. Connects with issue 11 and issue 52.

## Preferred delivery

Display-ready option lists in display order. Errors that name the field, with a short message we show as-is.
