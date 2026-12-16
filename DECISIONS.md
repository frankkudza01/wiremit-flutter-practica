# Architecture and Engineering Decisions

## 1. Local `wm_ui` Package for Design System Primitives

**Decision**: Keep reusable widgets (`WmButton`, `StatusChip`, `StepIndicator`, `SegmentedControl`, `CameraFrame`, `CodeInput`, `WalletButton`, `AmountText`) in `packages/wm_ui` with their own `WmColors` `ThemeExtension` and test suite.

**Why**: Forces clean boundaries—UI primitives cannot accidentally import Riverpod providers or feature models, and `flutter analyze` / `flutter test` verify the design system independently in CI.

## 2. Riverpod for App State and Dependency Injection

**Decision**: Use `flutter_riverpod` (`Provider`, `FutureProvider`, `AsyncNotifierProvider`) for dashboard loading, onboarding persistence, capture storage, and wallet adapter wiring.

**Why**: Async reads from mock assets and secure storage map directly to `AsyncValue`, and `ProviderScope(overrides: [...])` makes widget tests isolated and deterministic without a mutable singleton registry.

## 3. Pure-Dart `LivenessSession` with Injectable `Clock`

**Decision**: Model liveness as a pure Dart state machine (`LivenessSession`) emitting `LivenessView` snapshots over a broadcast stream, taking an injectable `Clock` and `Random`.

**Why**: Liveness timing (hold duration, per-check timeout, random check shuffling, debug failure switch) can be tested in milliseconds with a fake clock rather than flaky real-time delays.

## 4. AES-GCM Encryption and Immediate Deletion for Captures

**Decision**: Encrypt captured document bytes with `AesGcm.with256bits()` (`cryptography`) before writing to disk, store the 256-bit key in `flutter_secure_storage` (with an in-memory vault fallback on Linux/web), and delete all temporary encrypted files on submit or abandon.

**Why**: Keeps sensitive ID images off unencrypted storage and limits their lifetime to the active review session.

## 5. `SliverList.builder` for Activity History

**Decision**: Render the dashboard header and 1,000-row activity list inside one `CustomScrollView` using `SliverList.builder`.

**Why**: Avoids nested scrollables and lazily builds only visible transaction tiles, keeping scroll performance smooth on low-end devices.

## 6. Flexible Heights Over Rigid Boxes for 200% Text Scaling

**Decision**: Use `ConstrainedBox(minHeight: ...)` on buttons, segmented controls, code inputs, and the virtual card preview, and wrap form screens in `SingleChildScrollView`.

**Why**: Prevents `RenderFlex` overflows and text clipping at 200% text scale on 360 px wide screens while preserving the 48 px minimum touch target.
