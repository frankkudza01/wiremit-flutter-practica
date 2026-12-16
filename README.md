# Wiremit Flutter Practical

Flutter prototype for the Wiremit take-home brief: customer dashboard, adding a virtual card to Apple Wallet / Google Wallet, and a three-step identity verification flow (document capture, liveness check, review and submit). Everything is mocked locally with no backend.

## Running and testing

```bash
flutter pub get
(cd packages/wm_ui && flutter pub get)

flutter analyze
(cd packages/wm_ui && flutter analyze)

flutter test
(cd packages/wm_ui && flutter test)

flutter run -d chrome   # or an Android/iOS emulator or device
```

Regenerate the `StatusChip` goldens if you change chip styling:

```bash
flutter test --update-goldens test/golden/status_chip_golden_test.dart
```

On Android and iOS, onboarding flags and the AES-GCM capture key live in `flutter_secure_storage`. On Linux and web the app uses `MemoryAppPrefs` and `MemoryKeyVault` so it runs without `libsecret`.

### Environments tested

- Linux test runner (`flutter test`), including 360 x 640 px small-screen widget tests at 200% text scale (`test/a11y_scale_test.dart`) and light/dark golden tests (`test/golden/status_chip_golden_test.dart`).
- GitHub Actions `ubuntu-latest` CI running `flutter analyze` and `flutter test` on both the app and `packages/wm_ui`.

### Wallet platform guidelines

- **Apple Wallet (iOS)**: Uses "Add to Apple Wallet", 8 px corner radius, black fill in light mode and white fill in dark mode per Apple's Add to Apple Wallet button guidelines. Once added, the CTA is replaced with an "In Apple Wallet" status card.
- **Google Wallet (Android)**: Uses "Add to Google Wallet", pill radius, and black fill per Google Wallet brand guidelines, replaced with "In Google Wallet" once added.
- **Card masking**: PAN and CVV are masked by default on `CardDetailsScreen`. "Show details" prompts for device biometrics/passcode, reveals the details for 30 seconds, and immediately re-masks via `WidgetsBindingObserver` when the app leaves `AppLifecycleState.resumed` (app switcher or background). Card numbers are never logged.

### Debug switches

In debug builds (`kDebugMode`), open **Component gallery** from the dashboard to toggle:

- **Fail dashboard load** (`DebugFlags.failDashboard`): throws before parsing `assets/mock/dashboard.json` so you can test the dashboard error state and retry button.
- **Fail liveness check** (`DebugFlags.failLiveness`): stops poses from completing in `LivenessSession`, forcing a per-check timeout into `LivenessFailedScreen`.
- **Theme override**: use the `AppBar` menu on the dashboard to switch between System, Light, and Dark modes (persisted via `shared_preferences`).

## Architecture and state management

The repo is split into a local UI package (`packages/wm_ui`) and feature folders under `lib/`:

- `packages/wm_ui`: design tokens (`WmColors` theme extension) and shared widgets (`WmButton`, `WmPrimaryButton`, `WmSecondaryButton`, `WalletButton`, `StatusChip`, `StepIndicator`, `SegmentedControl`, `CameraFrame`, `CodeInput`, `AmountText`, `CardTile`, `ListRow`).
- `lib/core`: palettes, typography (`Poppins` with tabular figures), money formatting, injectable `Clock`, debug flags, and `EncryptedCaptureStore`.
- `lib/data`: `AppPrefs` interface with `SecureAppPrefs` and `MemoryAppPrefs`.
- `lib/features`: `dashboard`, `wallet`, `verification`, and `debug` (component gallery).
- `lib/wallet`: `WalletAdapter` interface and mocked platform implementation.

### Why Riverpod

I used `flutter_riverpod` (`Provider`, `FutureProvider`, `AsyncNotifierProvider`) instead of `flutter_bloc` or raw `ChangeNotifier`:

- Both the dashboard fixture and onboarding storage are async. `AsyncValue.when` maps loading, error, and data directly without extra event/state classes.
- Widget tests can swap `appPrefsProvider`, `dashboardRepositoryProvider`, `walletAdapterProvider`, and `captureStoreProvider` inside `ProviderScope(overrides: [...])` with no global teardown.
- Core logic stays plain Dart. `LivenessSession` takes an injectable `Clock` and `Random` and exposes a `Stream<LivenessView>` with zero Riverpod dependency.

## Packages

| Package | What it does | Why it is here | Cost of removing it |
| --- | --- | --- | --- |
| `wm_ui` (local path) | Shared UI components and `WmColors` tokens | Keeps design primitives isolated from app state | Medium: move widgets back into `lib/` and lose package-level tests |
| `material_ui` | Material widget re-export used by app and `wm_ui` | Keeps Material imports consistent across packages | Low: mechanical replace with `package:flutter/material.dart` |
| `flutter_riverpod` | DI and async state management | Clean `AsyncValue` states and test overrides | High: rewrite state wiring across screens and tests |
| `shared_preferences` | Simple key-value storage | Remembers System / Light / Dark theme choice | Low: theme selection resets on restart |
| `camera` | Back/front camera preview and photo capture | Document shutter and front-camera liveness preview | High: requires custom CameraX and AVFoundation channels |
| `file_picker` | Native file picker | JPG, PNG, PDF upload fallback and file upload option | Medium: requires platform channels for SAF and UIDocumentPicker |
| `permission_handler` | Camera permission status, request, and OS settings | Supports explain-first permission flow and permanently denied recovery | Medium: platform-specific permission boilerplate |
| `local_auth` | Biometric / device passcode prompt | Gates revealing card details and wallet provisioning | Medium: custom MethodChannel per platform |
| `flutter_secure_storage` | Keychain / EncryptedSharedPreferences | Stores onboarding flags and the 256-bit AES-GCM key | High: custom Keystore and Keychain channels |
| `cryptography` | Pure-Dart AES-GCM 256-bit encryption | Encrypts captured ID files before writing to disk | High: custom authenticated crypto is risky and unnecessary |

## Privacy

Captured ID files are not written to disk in plaintext:

1. `DocumentScreen` passes captured bytes to `EncryptedCaptureStore`, which generates a 256-bit `AesGcm` key on first use, saves it in `flutter_secure_storage` (`SecureKeyVault`), and writes `[12-byte nonce][16-byte MAC][ciphertext]` to a temporary folder.
2. Submitting on `ReviewScreen` calls `OnboardingNotifier.submitIdentity()`, which deletes all encrypted capture files before setting the dashboard status to **In review**.
3. Leaving the flow (back navigation or **Cancel and delete files**) calls `abandonIdentity()` to delete any encrypted files immediately.
4. Nothing is uploaded to any server in this mock.

## DevTools and performance

- **1,000-row activity list**: `DashboardScreen` uses one `CustomScrollView` with `SliverList.builder` so only visible `TransactionTile` rows are built while scrolling.
- **Liveness tick scoping**: `LivenessScreen` syncs `LivenessSession` on a 100 ms timer and skips `setState` when `identical(previous, next)` is true.
- **Small-screen scaling**: Verified at 360 x 640 px and 200% text scale (`test/a11y_scale_test.dart`), replacing fixed 48 px heights with `minHeight` constraints and making form screens scrollable.

`StatusChip` light and dark golden snapshots:

![StatusChip light mode](test/golden/goldens/status_chip_light.png)
![StatusChip dark mode](test/golden/goldens/status_chip_dark.png)

To profile live frame times on a device or emulator, run `flutter run --profile`, open Flutter DevTools Performance, and scroll through the 1,000-item activity list.

## UX rationale (Task 7)

### Principles applied

- **Progressive disclosure**: Camera permission is explained inside the preview frame first and only requested after tapping "Use camera". File upload is always one tap away.
- **Hick's law and clear hierarchy**: Each verification screen focuses on one task and one primary CTA, with plain verbs ("Use camera", "Upload a file", "Submit verification").
- **Reversible actions**: `ReviewScreen` exposes direct Retake / Redo links, an explicit encryption and deletion note, and a consent checkbox before final submit.

### Trust in wallet and identity flows

- **Tabular numerals (`FontFeature.tabularFigures()`)** keep balances and transaction amounts aligned without horizontal jitter.
- **Honest status states**: The dashboard tracks **Not started**, **In review**, and **Verified** separately rather than faking instant approval.
- **Accessible feedback**: Liveness prompts announce via `SemanticsService.sendAnnouncement`, give haptic feedback on success, and step discretely when reduce motion is enabled.

### Palette and contrast

Light and dark palettes are checked automatically in `test/theme_contrast_test.dart` against WCAG AA (4.5:1 for body and status text, 3.0:1 for large display/title text):

- **Light**: primary `#146C43` (pressed `#0E5233`), background `#F3F6F4`, surface `#FFFFFF`, text primary `#14261C`, text secondary `#3E5348`, warning `#8A4B08`, error `#B42318`.
- **Dark**: primary `#3DDC97` (pressed `#2FBF80`), background `#101612`, surface `#1B2620`, text primary `#F4F7F5`, text secondary `#C9D5CE`, warning `#FFC56A`, error `#FFB4A8`.

### Two apps I admire

- **Wise**: Calm typography around amounts and fees, low visual clutter, and verification flows that read like a clear checklist. That influenced our flat bordered cards and three-step `VerificationHubScreen`.
- **Monzo**: Plain-English recovery when something goes wrong. Instead of vague error codes, denied permissions and failed checks explain what happened and offer the exact next step, which shaped our camera permission states and `LivenessFailedScreen`.

### One deliberate deviation from the wireframes

I kept `VirtualCardPreview` flexible (`ConstrainedBox(minHeight: 190)`) rather than locking it to a strict 1.586 credit-card `AspectRatio`, and used a muted forest-green palette with hairline borders instead of heavy card shadows. Under 200% text scaling on a 360 px screen, a locked aspect ratio clips the cardholder name and expiry row.

### Form vs function

When visual polish conflicted with legibility or resilience, function won:

- `SegmentedControl`, `WalletButton`, and `CodeInput` grow vertically under 200% text scale instead of clipping inside a fixed 48 px height.
- Loading buttons switch to a static progress arc and `LivenessScreen` drops smooth partial ring fills when `MediaQuery.disableAnimationsOf(context)` is true.
- Capture and wallet screens scroll on compact viewports so the primary button stays reachable.

## Assumptions and next steps

- **Assumptions**: `In review` is a local terminal state in this mock (no backend webhook flips it to `Verified`), and `CardDetailsScreen` reveals a static test PAN after biometric confirmation.
- **With more time**: Add a dedicated Profile tab with a debug toggle to simulate review approval, enable `FLAG_SECURE` on Android for `CardDetailsScreen`, and run integration tests on physical Android and iOS devices.

## Other docs

- [DECISIONS.md](DECISIONS.md): short dated log of decisions and changes of mind.
- [AI_USAGE.md](AI_USAGE.md): record of tooling used and manual changes made.
