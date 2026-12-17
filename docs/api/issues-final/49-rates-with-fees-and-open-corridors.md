---
kind: Ask
priority: high
side: both
area: rates
sources: old drafts 36; asks A32; gaps S60, S61, M6, E1
---

# [Backend] Rates with fees and open corridors

## Kind

Ask

## What we want

The Rates screens show current rates, the fee for each pay currency, which corridors are open, how the money can be received (bank transfer, Alipay, WeChat Pay), and the Global, Africa and Asia grouping.

## Where

Rates, Rates calculator, Select their currency.

## Why

The fee schedule and the live flag are served by the mock. The Africa and Asia tabs have no source, some rates are weeks old and the fx quote call always crashes (issue 17).

## How it's used and what it touches

The user enters an amount and sees fee, net and received amount. Connects with issue 08, issue 10, issue 39 and issue 66.

## Preferred delivery

Display-ready rates and fees formatted per currency, in the order the screen shows them, with the time the rate was taken.

## Evidence

Calls #0031, #0033, #0034.

## Open questions

1. Is there a region field on rates, countries or currencies? If not, should the app group them itself?
2. Is there a popular or recent list from the server, or is that the app's?
3. Is there a field for a country that is listed but not live yet?
4. Are the rates meant to be about six weeks old for some pairs, and how often do they refresh?
