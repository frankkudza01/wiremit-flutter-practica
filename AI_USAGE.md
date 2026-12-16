# AI usage

AI coding assistants were used during parts of this practical for boilerplate and test scaffolding, and all code was reviewed, edited, and verified locally and in CI.

## What was assisted

- Initial scaffolding for `AppPrefs` implementations, DTO mappers, and `EncryptedCaptureStore` AES-GCM framing.
- Drafting repetitive widget test setups for money formatting, document validation, liveness timing, 360 px / 200% scale checks, and `StatusChip` goldens.
- Spotting fixed-height constraints that overflowed under 200% text scale.

## What I changed and verified

- Replaced deprecated `SemanticsService.announce` with `SemanticsService.sendAnnouncement` so `flutter analyze` passes with zero infos.
- Fixed back-stack navigation in `DocumentScreen` and `LivenessScreen` (`pushReplacementNamed`) so completed flows return cleanly to the hub.
- Fixed `FakeAsync` test hangs in `EncryptedCaptureStore` and `review_and_encryption_test.dart`, and fixed `RenderFlex` overflows in `VirtualCardPreview`, `CardDetailsScreen`, and `WalletButton`.
- Verified all 47 app tests, 2 `wm_ui` tests, and `flutter analyze` locally and through GitHub Actions CI before merging each branch.
