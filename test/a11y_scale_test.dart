import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/clock.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/features/dashboard/dashboard_screen.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:wiremit_app/features/verification/camera_access.dart';
import 'package:wiremit_app/features/verification/document_screen.dart';
import 'package:wiremit_app/features/verification/liveness_failed_screen.dart';
import 'package:wiremit_app/features/verification/liveness_screen.dart';
import 'package:wiremit_app/features/verification/liveness_session.dart';
import 'package:wiremit_app/features/verification/review_screen.dart';
import 'package:wiremit_app/features/verification/submitted_screen.dart';
import 'package:wiremit_app/features/verification/verification_hub_screen.dart';
import 'package:wiremit_app/features/wallet/card_added_screen.dart';
import 'package:wiremit_app/features/wallet/card_details_screen.dart';
import 'package:wiremit_app/features/wallet/wallet_flow_screen.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  final screens = <String, Widget Function()>{
    'DashboardScreen': () => const DashboardScreen(),
    'VerificationHubScreen': () => const VerificationHubScreen(),
    'DocumentScreen': () => DocumentScreen(
          access: _DeniedCamera(),
          cameras: () async => <CameraDescription>[],
          pickFile: () async => null,
        ),
    'LivenessScreen': () => LivenessScreen(
          access: _DeniedCamera(),
          cameras: () async => <CameraDescription>[],
          session: LivenessSession(clock: _FixedClock(), random: Random(1)),
        ),
    'LivenessFailedScreen': () => const LivenessFailedScreen(),
    'ReviewScreen': () => const ReviewScreen(),
    'SubmittedScreen': () => const SubmittedScreen(),
    'CardDetailsScreen': () => const CardDetailsScreen(),
    'CardAddedScreen': () => const CardAddedScreen(
          walletLabel: 'Google Wallet',
          lastFour: '4417',
        ),
    'WalletFlowScreen': () => const WalletFlowScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} has no overflow at 360px and 200% text scale',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
            dashboardRepositoryProvider.overrideWithValue(_SampleDashboard()),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              theme: AppTheme.light(),
              home: entry.value(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('loading button uses static indicator when reduce motion is on',
      (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: WmPrimaryButton(
              label: 'Save',
              loading: true,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(indicator.value, isNotNull);
  });
}

class _FixedClock implements Clock {
  @override
  DateTime now() => DateTime.utc(2026, 12, 16);
}

class _DeniedCamera implements CameraAccess {
  @override
  Future<CameraGrant> current() async => CameraGrant.denied;

  @override
  Future<CameraGrant> request() async => CameraGrant.denied;

  @override
  Future<void> openSettings() async {}
}

class _SampleDashboard implements DashboardRepository {
  @override
  Future<Dashboard> load() async {
    return Dashboard(
      customer: const Customer(firstName: 'Rudo', lastName: 'Moyo'),
      balance: const Money(currency: 'USD', amount: 1240.50),
      card: const IssuedCard(
        brand: 'Wiremit Visa',
        lastFour: '4417',
        expiryMonth: 8,
        expiryYear: 2029,
        holderName: 'RUDO MOYO',
      ),
      activity: [
        Activity(
          id: 'act-1',
          name: 'Tendai Ncube',
          amount: -20,
          currency: 'USD',
          status: ActivityStatus.paid,
          occurredAt: DateTime.utc(2026, 12, 15),
        ),
      ],
    );
  }
}
