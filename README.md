# Wiremit Flutter practical

Dashboard, wallet card provisioning (mock adapter), and identity verification (document upload + mocked liveness). Mock data only — no backend.

## Run

```bash
flutter pub get
flutter test
flutter run -d chrome   # or an Android/iOS device or emulator
```

On **Android/iOS**, onboarding flags persist in secure storage. On **web/Linux**, in-memory prefs are used so the app runs without `libsecret`.

## Flows

1. **Dashboard** — balance and activity from `assets/mock/dashboard_seed.json`.
2. **Verify identity** — pick an ID file, then run the liveness mock (camera preview when available).
3. **Add card to wallet** — biometric confirm (when supported), then mock provision via `WalletAdapter`.

## Structure

- `packages/wm_ui` — design tokens, theme, shared widgets.
- `lib/data` — `DashboardRepository`, `AppPrefs`.
- `lib/wallet` — `WalletAdapter` + platform mock.
- `lib/features` — dashboard, verification, wallet screens.