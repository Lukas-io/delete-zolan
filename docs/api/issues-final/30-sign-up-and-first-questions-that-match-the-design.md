---
kind: Ask
priority: high
side: both
area: auth
sources: old drafts 16, 17, 18; asks A12; gaps B1, B2, B3, B4, B5, BZ30
---

# [Backend] Sign up and first questions that match the design

## Kind

Ask

## What we want

Sign up collects what the design asks for, in the order the design asks it. The server knows if the user is Individual or Business, and takes the first-time questions the design shows.

## Where

Onboarding > Account type, Sign up (email, code, details, password, PIN) and the first questions (what do you want to do on Zolan, how did you hear about Zolan, country).

## Why

The design checks the email first and collects details later. The server takes everything in one call (email, names, phone, password, `businessName`) and only then emails the code (#0013, #0014, #0017, #0018). Onboarding requires `country`, `referralSource` and at least one `primaryInterests` value (#0035, #0037, #0038, #0041). The design's Create Account (Personal) has no business name, referral or interests step. The Business details step has no matching place. It is not clear how the server tells Individual from Business (issue 73).

## How it's used and what it touches

The user moves page by page and each page is saved before the next. Connects with issue 29, issue 58 and issue 27.

## Preferred delivery

Steps that can be saved one at a time, the option lists for the first questions served with display-ready labels, and errors that say which field is wrong.

## Evidence

The seven allowed `primaryInterests` values (#0037): `buy_rmb_with_ngn`, `best_rmb_rates`, `pay_alipay`, `pay_wechat`, `pay_china_bank`, `pay_suppliers_from_wallet`, `pay_suppliers_fast`.

## Open questions

1. Is a personal account possible without `businessName`? If it stays required, can it be set later?
2. Is there a way to verify the email before the other fields are collected (an email-only first step)? If not, confirm the order is register, then verify-email.
3. May `referralSource` and `primaryInterests` be skipped or defaulted? What are they used for? Does `hasOnboarded` gate anything else?
4. What format should `country` have (ISO code or full name), and is it the country of residence, of the business, or of nationality? The server accepted both `NG` and `Nigeria`.
5. Is `referralSource` a fixed list or free text (maximum length)? Can the seven `primaryInterests` values be read from the server?
