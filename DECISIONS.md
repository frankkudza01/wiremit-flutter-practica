# Architecture and Engineering Decisions

## 2026-12-16 — Local `wm_ui` Package for Design System Primitives

**Decision**: Keep reusable widgets (`WmButton`, `StatusChip`, `StepIndicator`, `SegmentedControl`, `CameraFrame`, `CodeInput`, `WalletButton`, `AmountText`, `CardTile`, `ListRow`) in `packages/wm_ui` with their own `WmColors` `ThemeExtension` and test suite.

**Why**: Forces clean boundaries—UI primitives cannot accidentally import Riverpod providers or feature models, and `flutter analyze` / `flutter test` verify the design system independently in CI.

## 2026-12-16 — Riverpod for App State and Dependency Injection

**Decision**: Use `flutter_riverpod` (`Provider`, `FutureProvider`, `AsyncNotifierProvider`) for dashboard loading, onboarding persistence, capture storage, and wallet adapter wiring.

**Why**: Async reads from mock assets and secure storage map directly to `AsyncValue`, and `ProviderScope(overrides: [...])` makes widget tests isolated and deterministic without a mutable singleton registry.

## 2026-12-16 — Pure-Dart `LivenessSession` with Injectable `Clock`

**Decision**: Model liveness as a pure Dart state machine (`LivenessSession`) emitting `LivenessView` snapshots over a broadcast stream, taking an injectable `Clock` and `Random`.

**Why**: Liveness timing (hold duration, per-check timeout, random check shuffling, debug failure switch) can be tested in milliseconds with a fake clock rather than flaky real-time delays.

## 2026-12-16 — AES-GCM Encryption and Immediate Deletion for Captures

**Decision**: Encrypt captured document bytes with `AesGcm.with256bits()` (`cryptography`) before writing to disk, store the 256-bit key in `flutter_secure_storage` (with an in-memory vault fallback on Linux/web), and delete all temporary encrypted files on submit or abandon.

**Why**: Keeps sensitive ID images off unencrypted storage and limits their lifetime to the active review session.

## 2026-12-16 — `SliverList.builder` and Skeletons on the Dashboard

**Decision**: Render the dashboard header and 1,000-row activity list inside one `CustomScrollView` using `SliverList.builder`, with `DashboardSkeleton` for loading and `RefreshIndicator` for pull-to-refresh.

**Why**: Avoids nested scrollables, lazily builds only visible transaction tiles for smooth 60 fps scrolling, and avoids full-screen spinners on load.

## 2026-12-16 — Card Reveal Lifecycle Masking and 30-Second Auto-Hide

**Decision**: Keep card PAN/CVV masked by default on `CardDetailsScreen`, require device biometrics/passcode to reveal, auto-hide after 30 seconds, and hook `WidgetsBindingObserver.didChangeAppLifecycleState` to re-mask immediately when leaving `resumed`.

**Why**: Prevents card details from lingering on screen or leaking into the OS app-switcher thumbnail.

## 2026-12-16 — Flexible Heights Over Rigid Boxes for 200% Text Scaling

**Decision**: Use `ConstrainedBox(minHeight: ...)` on buttons, segmented controls, code inputs, and the virtual card preview, and wrap form screens in `SingleChildScrollView`.

**Why**: Prevents `RenderFlex` overflows and text clipping at 200% text scale on 360 px wide screens while preserving the 48 px minimum touch target.
