# Decisions log

- **2026-12-15**: Put shared widgets (`WmButton`, `StatusChip`, `StepIndicator`, `SegmentedControl`, `CameraFrame`, `CodeInput`, `WalletButton`, `AmountText`, `CardTile`, `ListRow`) in a local `packages/wm_ui` package so UI primitives stay decoupled from Riverpod and feature models.
- **2026-12-15**: Chose `flutter_riverpod` over `flutter_bloc` because dashboard and onboarding data are async reads and `ProviderScope(overrides: [...])` keeps widget tests simple.
- **2026-12-15**: Used `MemoryAppPrefs` on Linux/web so the app and tests run locally without `libsecret`, while Android/iOS persist to `flutter_secure_storage`.
- **2026-12-16**: Built `LivenessSession` as a pure Dart class with an injectable `Clock` and `Random` so hold, timeout, and debug failure tests run deterministically in milliseconds.
- **2026-12-16**: Switched `LivenessScreen` from `SemanticsService.announce` (deprecated in Flutter 3.35+) to `SemanticsService.sendAnnouncement(View.of(context), ...)` after `flutter analyze` flagged it.
- **2026-12-16**: Changed `DocumentScreen` and `LivenessScreen` forward transitions from `pushNamed` to `pushReplacementNamed` so finishing or cancelling returns cleanly to `VerificationHubScreen` instead of leaving old steps on the stack.
- **2026-12-16**: Hit `FakeAsync` timeouts in widget tests when `EncryptedCaptureStore` used async `Directory.create` / `File.writeAsBytes`; switched temp capture file writes to sync file I/O while keeping async AES-GCM encryption and `KeyVault` reads.
- **2026-12-16**: Dropped the fixed `AspectRatio(1.586)` on `VirtualCardPreview` and fixed 48 px heights in `SegmentedControl`, `WalletButton`, and `CodeInput` after 360 px / 200% text-scale tests caught `RenderFlex` overflows.
- **2026-12-16**: Added `WidgetsBindingObserver` to `CardDetailsScreen` so revealed PAN/CVV re-mask immediately when the app leaves `resumed` (app switcher), in addition to the 30-second auto-hide timer.
