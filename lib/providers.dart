import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/security/encrypted_capture_store.dart';
import 'data/app_prefs.dart';
import 'data/memory_app_prefs.dart';
import 'features/dashboard/data/mock_dashboard_repository.dart';
import 'features/dashboard/domain/dashboard.dart';
import 'features/dashboard/domain/dashboard_repository.dart';
import 'wallet/wallet_adapter.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => MockDashboardRepository(),
);

final appPrefsProvider = Provider<AppPrefs>((ref) {
  if (kIsWeb || Platform.isLinux) return MemoryAppPrefs();
  return SecureAppPrefs();
});

final captureStoreProvider = Provider<EncryptedCaptureStore>((ref) {
  final vault =
      (kIsWeb || Platform.isLinux) ? MemoryKeyVault() : SecureKeyVault();
  return EncryptedCaptureStore(vault: vault);
});

final walletAdapterProvider = Provider<WalletAdapter>(
  (ref) => PlatformWalletAdapter(),
);

final dashboardProvider = FutureProvider<Dashboard>((ref) {
  return ref.watch(dashboardRepositoryProvider).load();
});

class OnboardingState {
  const OnboardingState({
    required this.walletProvisioned,
    required this.documentUploaded,
    required this.livenessPassed,
    this.identityStatus = IdentityStatus.notStarted,
    this.balanceHidden = false,
    this.documentName,
  });

  final bool walletProvisioned;
  final bool documentUploaded;
  final bool livenessPassed;
  final IdentityStatus identityStatus;
  final bool balanceHidden;
  final String? documentName;

  bool get identityVerified => identityStatus == IdentityStatus.verified;
}

class OnboardingNotifier extends AsyncNotifier<OnboardingState> {
  @override
  Future<OnboardingState> build() => _load();

  Future<OnboardingState> _load() async {
    final prefs = ref.read(appPrefsProvider);
    final doc = await prefs.isDocumentUploaded();
    final live = await prefs.isLivenessPassed();
    final status = await prefs.getIdentityStatus();
    return OnboardingState(
      walletProvisioned: await prefs.isWalletProvisioned(),
      documentUploaded: doc,
      livenessPassed: live,
      identityStatus: status,
      balanceHidden: await prefs.isBalanceHidden(),
      documentName: await prefs.documentFileName(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _load());
  }

  Future<void> markWalletProvisioned() async {
    await ref.read(appPrefsProvider).setWalletProvisioned(true);
    await refresh();
  }

  Future<void> markDocumentUploaded(String fileName) async {
    await ref
        .read(appPrefsProvider)
        .setDocumentUploaded(true, fileName: fileName);
    await refresh();
  }

  Future<void> markLivenessPassed() async {
    await ref.read(appPrefsProvider).setLivenessPassed(true);
    await refresh();
  }

  Future<void> submitIdentity() async {
    await ref.read(captureStoreProvider).clear();
    await ref.read(appPrefsProvider).setIdentityStatus(IdentityStatus.inReview);
    await refresh();
  }

  Future<void> markIdentityVerified() async {
    await ref.read(captureStoreProvider).clear();
    await ref.read(appPrefsProvider).setIdentityStatus(IdentityStatus.verified);
    await refresh();
  }

  Future<void> abandonIdentity() async {
    await ref.read(captureStoreProvider).clear();
  }

  Future<void> toggleBalanceHidden() async {
    final current = state.valueOrNull?.balanceHidden ?? false;
    await ref.read(appPrefsProvider).setBalanceHidden(!current);
    await refresh();
  }
}

final onboardingProvider =
    AsyncNotifierProvider<OnboardingNotifier, OnboardingState>(
  OnboardingNotifier.new,
);
