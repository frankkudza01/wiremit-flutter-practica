# AI Usage Log

This file records where AI coding assistants were used during the project and what was reviewed, adjusted, or verified directly.

## Where AI Helped

- **Scaffolding and boilerplate**: Generated initial boilerplate for `AppPrefs` implementations, DTO mappers, `EncryptedCaptureStore` AES-GCM framing, and repetitive widget test setup.
- **Test expansion**: Drafted test cases for money formatting, document validation boundaries, liveness session pass/timeout/fail paths, 360 px / 200% text-scale layout checks, and `StatusChip` light/dark goldens.
- **Accessibility audit**: Helped locate fixed-height constraints (`SizedBox(height: touchTarget)`, rigid `AspectRatio` on `VirtualCardPreview`, non-scrollable columns) that caused overflows at 200% text scale.

## Manual Review and Adjustments

- **API and deprecation checks**: Replaced deprecated `SemanticsService.announce` with `SemanticsService.sendAnnouncement(View.of(context), ...)` so `flutter analyze` passes cleanly on current Flutter stable.
- **Navigation and lifecycle fixes**: Switched `DocumentScreen` and `LivenessScreen` progression to `pushReplacementNamed` so completing or cancelling verification returns to the expected hub/dashboard state without stale screens on the back stack.
- **FakeAsync / I/O determinism**: Adjusted `EncryptedCaptureStore` file operations and test setup so encryption and deletion tests run deterministically inside Flutter's `testWidgets` `FakeAsync` zone.
- **Design and UX rationale**: All palette contrast thresholds, component choices, and UX notes in `README.md` and `DECISIONS.md` reflect the actual implementation and verified test results.
- **CI verification**: Every feature branch was pushed via pull request and verified against `.github/workflows/ci.yml` (`flutter analyze` and `flutter test` for both the app and `packages/wm_ui`) before merging into `main`.
