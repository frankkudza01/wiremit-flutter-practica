# Wiremit Flutter Practical

A Flutter remittance and onboarding prototype covering the customer dashboard, virtual card wallet provisioning, and a three-step identity verification flow (document capture, guided liveness, and review/submit). All network data is local and mocked; no backend is required.

## Run and Test

```bash
# 1. Install dependencies
flutter pub get
(cd packages/wm_ui && flutter pub get)

# 2. Static analysis
flutter analyze
(cd packages/wm_ui && flutter analyze)

# 3. Run unit, widget, and golden tests
flutter test
(cd packages/wm_ui && flutter test)

# 4. Run the app
flutter run -d chrome      # or an Android/iOS emulator or device
```

To regenerate the `StatusChip` light and dark goldens after intentional visual changes:

```bash
flutter test --update-goldens test/golden/status_chip_golden_test.dart
```

On Android and iOS, onboarding flags and the AES-GCM capture key are stored in `flutter_secure_storage`. On Linux and web, the app falls back to `MemoryAppPrefs` and `MemoryKeyVault` so it runs cleanly without `libsecret`.

### Environments Tested

- Linux Flutter test runner (`flutter test`) including 360 × 640 px small-screen viewport tests at 200% text scale (`test/a11y_scale_test.dart`) and light/dark golden tests (`test/golden/status_chip_golden_test.dart`).
- GitHub Actions `ubuntu-latest` CI pipeline running `flutter analyze` and `flutter test` across both the app and `packages/wm_ui`.

### Wallet Platform Guidelines

- **Apple Wallet (iOS)**: Uses the `Add to Apple Wallet` wording with an 8 px corner radius, black button surface in light mode and white button surface in dark mode per Apple's Add to Apple Wallet button guidelines, and hides the CTA once provisioned (`In Apple Wallet`).
- **Google Wallet (Android)**: Uses the `Add to Google Wallet` wording with a full pill radius and black surface per Google Wallet brand guidelines, and replaces the CTA with an `In Google Wallet` status card once provisioned.
- **Card security**: PAN and CVV are masked by default on `CardDetailsScreen`, require device biometric/passcode confirmation to reveal, auto-hide after 30 seconds, and immediately re-mask via `WidgetsBindingObserver` whenever the app leaves `AppLifecycleState.resumed` (app switcher / background). Card numbers are never logged.

### Debug Switches

In debug builds (`kDebugMode`), the dashboard shows a **Component gallery** row at the bottom of the header section. Opening it gives access to:

- **Fail dashboard load** (`DebugFlags.failDashboard`) — forces `MockDashboardRepository.load()` to throw before parsing `assets/mock/dashboard.json` so the dashboard error state can be inspected on device.
- **Fail liveness check** (`DebugFlags.failLiveness`) — prevents holds from completing in `LivenessSession`, triggering the per-check timeout and opening `LivenessFailedScreen` with advice and retry.
- **Theme override** — the `AppBar` overflow menu on the dashboard switches between System, Light, and Dark modes and persists the choice in `shared_preferences`.

## Architecture and State Management

The project is split into a standalone design-system package (`packages/wm_ui`) and a feature-oriented app (`lib/`):

- `packages/wm_ui` — reusable primitives (`WmButton`, `WmPrimaryButton`, `WmSecondaryButton`, `WalletButton`, `StatusChip`, `StepIndicator`, `SegmentedControl`, `CameraFrame`, `CodeInput`, `AmountText`, `ListRow`) themed via a `ThemeExtension` (`WmColors`).
- `lib/core` — theme tokens, WCAG-checked light/dark palettes, typography (`Poppins` with tabular figures), money formatting, injectable `Clock`, debug flags, and `EncryptedCaptureStore`.
- `lib/data` — `AppPrefs` interface with `SecureAppPrefs` and `MemoryAppPrefs`.
- `lib/features` — `dashboard`, `wallet`, `verification`, and `debug` (component gallery).
- `lib/wallet` — `WalletAdapter` abstraction for Apple Wallet / Google Wallet provisioning.

### Why Riverpod

I chose `flutter_riverpod` (`Provider`, `FutureProvider`, and `AsyncNotifierProvider`) over `flutter_bloc` and raw `ChangeNotifier`:

- **Async state without boilerplate**: both `dashboardProvider` and `onboardingProvider` are inherently asynchronous (reading bundled JSON or secure storage). Riverpod's `AsyncValue.when` models loading, error, and data cleanly without writing separate event/state hierarchies.
- **First-class test overrides**: every widget test swaps `appPrefsProvider`, `dashboardRepositoryProvider`, `walletAdapterProvider`, or `captureStoreProvider` directly in `ProviderScope(overrides: [...])` with no global service locator cleanup.
- **Pure domain logic stays framework-free**: `LivenessSession` is plain Dart with an injectable `Clock` and `Random`, exposed as a `Stream<LivenessView>`. Riverpod sits at the app boundary instead of leaking into business rules.

See [DECISIONS.md](DECISIONS.md) for the full architecture decision log.

## Packages

| Package | What it does | Why it is here | Cost of removing it |
| --- | --- | --- | --- |
| `wm_ui` (local path) | Shared UI components and `WmColors` theme extension | Keeps tokens, buttons, chips, and inputs decoupled from app state | Medium — widgets would have to move back into `lib/` and lose package-level test isolation |
| `material_ui` | Material widget library re-export used across app and `wm_ui` | Single consistent Material import across workspace packages | Low — mechanical import swap to `package:flutter/material.dart` |
| `flutter_riverpod` | Dependency injection and async state management | Clean `AsyncValue` states and `ProviderScope` overrides in tests | High — requires replacing providers across screens and tests with `InheritedWidget` or `Bloc` |
| `shared_preferences` | Lightweight key-value storage | Persists the user's System / Light / Dark theme mode override | Low — theme choice would reset on cold start |
| `camera` | Live back and front camera preview and still capture | Powers document shutter capture and the front-camera liveness oval | High — would need custom platform channels for CameraX and AVFoundation |
| `file_picker` | Native document picker | Allows JPG, PNG, and PDF upload as a camera fallback or user preference | Medium — would need platform channels for Storage Access Framework / UIDocumentPicker |
| `permission_handler` | Runtime camera permission status, request, and OS settings link | Supports just-in-time permission explanation and permanently denied recovery | Medium — requires native permission boilerplate per platform |
| `local_auth` | Biometric / device passcode prompt | Confirms virtual card provisioning in the wallet flow | Medium — would lose native biometric/PIN gate or need custom MethodChannel code |
| `flutter_secure_storage` | Keychain / EncryptedSharedPreferences storage | Holds onboarding flags and the 256-bit AES-GCM capture key | High — keys would have to be managed via custom Keystore/Keychain channels |
| `cryptography` | Pure-Dart AES-GCM 256-bit authenticated encryption | Encrypts captured ID files before writing to disk | High — writing custom authenticated encryption is error-prone and unsafe |

## Privacy Note

Captured identity files are never written to disk in plaintext:

1. When a photo is taken or a file is uploaded in `DocumentScreen`, `EncryptedCaptureStore` generates a 256-bit `AesGcm` key on first use, stores it in `flutter_secure_storage` (`SecureKeyVault`), and writes `[12-byte nonce][16-byte MAC][ciphertext]` to a private temporary directory.
2. On submission (`ReviewScreen._submit`), `OnboardingNotifier.submitIdentity()` deletes all encrypted capture files before transitioning the dashboard status to **In review**.
3. If the user abandons the flow (back navigation or **Cancel and delete files**), `abandonIdentity()` immediately deletes any encrypted files on disk.
4. No captured images or liveness frames are transmitted to a server in this prototype.

## DevTools and Performance Note

- **1,000-row activity list**: `DashboardScreen` renders the header and activity feed in a single `CustomScrollView` with `SliverList.builder`, so only visible `TransactionTile` rows are built and laid out during fast flings rather than materialising all 1,000 items up front.
- **Liveness tick isolation**: `LivenessScreen` polls `LivenessSession.sync()` on a 100 ms timer and skips `setState` whenever `identical(previous, next)` holds, keeping frame rebuilds local to the liveness screen.
- **200% text scale audit**: Every screen was verified at 360 × 640 px with `TextScaler.linear(2.0)` (`test/a11y_scale_test.dart`), replacing fixed-height button/segment boxes with `minHeight` constraints and wrapping form screens in `SingleChildScrollView`.

Rendered `StatusChip` visual checks (light and dark):

![StatusChip light mode](test/golden/goldens/status_chip_light.png)
![StatusChip dark mode](test/golden/goldens/status_chip_dark.png)

To inspect live frame timings in Flutter DevTools on a connected emulator or device, run `flutter run --profile`, open DevTools Performance, and scroll the 1,000-row activity list to confirm steady frame build times under 16 ms.

## UX Rationale (Task 7)

### Core Principles

1. **Calm clarity over decoration**: Money movement and identity checks carry anxiety. Screens use a single primary action per step, plain verbs ("Use camera", "Upload a file", "Submit verification"), and generous whitespace.
2. **Progressive disclosure**: Camera permission is never requested on launch or screen entry; the user reads *why* the camera is needed first and can always choose file upload instead.
3. **Reversible before commitment**: The review screen gives direct **Retake** and **Redo** links, an explicit privacy note, and a consent checkbox before submission.

### Building Trust

- **Tabular numerals (`FontFeature.tabularFigures()`)** on `AmountText` and display balances keep digits aligned and prevent horizontal jitter.
- **Honest status states**: The dashboard distinguishes **Not started**, **In review**, and **Verified** instead of pretending verification is instant.
- **Accessible feedback**: Liveness prompts are announced via `SemanticsService.sendAnnouncement`, confirmed with subtle haptics, and switch to discrete per-step ring progress when reduce-motion is enabled.

### Palette and Contrast

Both themes are verified automatically in `test/theme_contrast_test.dart` against WCAG AA (≥ 4.5:1 for body and status text, ≥ 3.0:1 for large display/title text):

- **Light**: primary `#146C43` (pressed `#0E5233`), background `#F3F6F4`, surface `#FFFFFF`, primary text `#14261C`, secondary text `#3E5348`, warning `#8A4B08`, error `#B42318`.
- **Dark**: primary `#3DDC97` (pressed `#2FBF80`), background `#101612`, surface `#1B2620`, primary text `#F4F7F5`, secondary text `#C9D5CE`, warning `#FFC56A`, error `#FFB4A8`.

### Two Apps I Admire

- **Wise**: Sets the bar for calm cross-border finance. Balances and fees use clean typographic hierarchy with almost no visual noise, and verification steps read like a clear checklist rather than a bureaucratic form. That directly informed our flat hairline cards and three-step `VerificationHubScreen`.
- **Monzo**: Handles failure and recovery in plain English instead of generic error codes. When a check or permission fails, the screen tells you *what* happened and gives the next concrete action right away. That shaped our camera-denied states and `LivenessFailedScreen` lighting/framing advice.

### One Deliberate Deviation

Many consumer fintech apps lean on dark-blue or bright-neon gradients, floating cards with heavy drop shadows, and rigid credit-card aspect ratios. I deliberately chose a muted forest-green palette with flat 1 px bordered surfaces and a flexible `VirtualCardPreview` (`minHeight` instead of a locked `AspectRatio`) so the card stays legible and never clips when users enable 200% text scaling on 360 px phones.

### Form vs Function

Whenever visual polish competed with legibility or resilience, function won:

- Buttons, segmented controls, and `CodeInput` cells grow vertically under large font scales instead of truncating text inside a fixed 48 px box.
- `LivenessScreen` drops continuous ring interpolation when `MediaQuery.disableAnimationsOf(context)` is true, and loading buttons render a static indicator instead of spinning.
- Capture screens stay scrollable on compact viewports so the primary action is always reachable.

## Assumptions and What I Would Do Next

- **Assumptions**: Verification review (`In review`) is a terminal local state for this mock; no backend polling or webhook updates it to `Verified` automatically. The mock card reveals a static masked/test PAN on biometric confirmation for demonstration purposes.
- **With more time**: Add a dedicated Profile tab screen with language/notification preferences and a manual "Simulate verification approved" debug trigger, integrate `FLAG_SECURE` on Android for `CardDetailsScreen`, and add integration tests driving Flows A and B on a physical Android/iOS device.

## Additional Docs

- [DECISIONS.md](DECISIONS.md) — Key engineering trade-offs and architecture decisions.
- [AI_USAGE.md](AI_USAGE.md) — Transparent record of AI-assisted work and manual verification.
