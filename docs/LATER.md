# Later

Work that is planned but not started. Each item lists what it needs, where it plugs in, and the tasks to do it. Nothing here is wired into the app yet.

## Info popovers and menus

Short explanations on tap (for example an "i" next to Fees or Today's rate) and a "more" menu on list rows. Ported from OgoDrop's `OgInfoTip`, `OgPopover` and `OgPopupMenu` (`lib/design/widgets/`).

- [ ] Port `ZlPopover` (anchored, arrow, dismiss on tap outside and on scroll, reduced motion fade) into `lib/design/widgets/`.
- [ ] Build `ZlInfoTip` on it (an "i" glyph that opens a short text popover) and `ZlPopupMenu` (anchored menu with rows and a destructive style).
- [ ] Use the native menu on iOS where it fits (pull down style) and the Material menu on Android.
- [ ] Copy for each tip comes from design; add it to `lib/l10n/app_en.arb`.
- [ ] Candidates: payment amount rows (rate, fees, amount we'll send), convert quote, transaction rows, recipient rows (replace the more sheet only if design agrees).

Effort: medium to large. Needs design for where tips appear.

## Save to Photos

Save a receipt image or a crypto deposit QR code to the photo library. Ported from OgoDrop's `MediaSaver` (`lib/core/services/media_saver.dart`).

- [ ] Add the `gal` package and the iOS `NSPhotoLibraryAddUsageDescription` string; Android needs no permission on API 29 and up.
- [ ] `ZlMediaSaver.saveImage(bytes)` returning a result (saved, denied, failed) with a toast per result, behind the capture shield rules (only user initiated, never automatic).
- [ ] Render the receipt to an image from the transaction detail (minimal data, the same masking as the shared receipt text).
- [ ] Add "Save to Photos" next to Share on the transaction detail and the deposit address QR.

Effort: small. Adds one package and a photos permission prompt.

## Deep links

Links such as `https://usezolan.com/pay/<id>` that open the app on a specific screen. Ported from OgoDrop's `DeepLink`, `PendingLink` and `SessionExpiry` (`lib/core/router/`).

- [ ] Decide the link set with backend and product (payment requests, referral, KYC return, password reset).
- [ ] Universal Links (apple-app-site-association on usezolan.com) and Android App Links (assetlinks.json), plus the entitlements and intent filters.
- [ ] GoRouter routes for each link; a pending link store that holds the link through splash, sign in and the PIN, then pushes it on a normal stack (never break the stack).
- [ ] Every link destination that moves money goes through `ZlMoneyGuard` and the review screen; a link never skips review or the PIN.
- [ ] Reject links whose host is not usezolan.com.

Effort: large. Only worth it when payment request links are planned.
