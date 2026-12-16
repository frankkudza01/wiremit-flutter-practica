import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/debug/debug_flags.dart';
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

final walletAdapterProvider = Provider<WalletAdapter>(
  (ref) => PlatformWalletAdapter(),
);

class DashboardController extends AsyncNotifier<Dashboard> {
  @override
  Future<Dashboard> build() {
    return ref.watch(dashboardRepositoryProvider).load();
  }

  Future<void> refresh() async {
    if (DebugFlags.failRefresh) throw DashboardLoadException();
    final next = await AsyncValue.guard(
      () => ref.read(dashboardRepositoryProvider).load(),
    );
    if (next.hasError) throw next.error!;
    state = next;
  }
}

final dashboardProvider = AsyncNotifierProvider<DashboardController, Dashboard>(
  DashboardController.new,
);

class OnboardingState {
  const OnboardingState({
    required this.walletProvisioned,
    required this.documentUploaded,
    required this.livenessPassed,
    this.documentName,
  });

  final bool walletProvisioned;
  final bool documentUploaded;
  final bool livenessPassed;
  final String? documentName;

  bool get identityVerified => documentUploaded && livenessPassed;
}

class OnboardingNotifier extends AsyncNotifier<OnboardingState> {
  @override
  Future<OnboardingState> build() => _load();

  Future<OnboardingState> _load() async {
    final prefs = ref.read(appPrefsProvider);
    return OnboardingState(
      walletProvisioned: await prefs.isWalletProvisioned(),
      documentUploaded: await prefs.isDocumentUploaded(),
      livenessPassed: await prefs.isLivenessPassed(),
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
}

final onboardingProvider =
    AsyncNotifierProvider<OnboardingNotifier, OnboardingState>(
  OnboardingNotifier.new,
);
