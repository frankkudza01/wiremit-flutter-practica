import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:wiremit_app/features/wallet/card_details_screen.dart';
import 'package:wiremit_app/features/wallet/wallet_flow_screen.dart';
import 'package:wiremit_app/providers.dart';
import 'package:wiremit_app/wallet/wallet_adapter.dart';

import '../fakes/memory_app_prefs.dart';

void main() {
  testWidgets('wallet code flow requires 6 digits and terms before provisioning',
      (tester) async {
    final prefs = MemoryAppPrefs();
    final adapter = _FakeWalletAdapter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(prefs),
          dashboardRepositoryProvider.overrideWithValue(_WalletDashboard()),
          walletAdapterProvider.overrideWithValue(adapter),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: WalletFlowScreen(confirmDevice: () async => true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = find.byType(WalletButton);

    // Tapping before code and terms does not provision.
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(adapter.calls, 0);

    // Partial code + terms still stays disabled.
    await tester.enterText(find.byType(TextField), '12a3');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    expect(adapter.calls, 0);

    // Full 6-digit code enables provisioning and marks onboarding complete.
    await tester.enterText(find.byType(TextField), '482910');
    await tester.pump();
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(adapter.calls, 1);
    expect(find.text('Card added to Google Wallet'), findsOneWidget);
    expect(await prefs.isWalletProvisioned(), isTrue);
  });

  testWidgets('code 000000 fails three times and offers settings',
      (tester) async {
    var openedSettings = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
          dashboardRepositoryProvider.overrideWithValue(_WalletDashboard()),
          walletAdapterProvider.overrideWithValue(_FakeWalletAdapter()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: WalletFlowScreen(
            confirmDevice: () async => true,
            openSettings: () async {
              openedSettings = true;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final button = find.byType(WalletButton);
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }

    expect(find.text('Could not verify your card'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pump();
    expect(openedSettings, isTrue);
  });

  testWidgets('card details reveals for 30s and hides on app switcher',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
          dashboardRepositoryProvider.overrideWithValue(_WalletDashboard()),
          walletAdapterProvider.overrideWithValue(_FakeWalletAdapter()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: CardDetailsScreen(confirmDevice: () async => true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('•••• •••• •••• 4417'), findsOneWidget);

    await tester.tap(find.text('Show details'));
    await tester.pump();
    expect(find.text('4532 8910 3304 4417'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('•••• •••• •••• 4417'), findsOneWidget);
  });
}

class _FakeWalletAdapter implements WalletAdapter {
  var calls = 0;

  @override
  String get walletLabel => 'Google Wallet';

  @override
  Future<WalletProvisionResult> provision(IssuedCard card) async {
    calls++;
    return WalletProvisionResult(
      success: true,
      walletName: walletLabel,
      message: 'Card •••• ${card.lastFour} is ready in $walletLabel.',
    );
  }
}

class _WalletDashboard implements DashboardRepository {
  @override
  Future<Dashboard> load() async {
    return const Dashboard(
      customer: Customer(firstName: 'Rudo', lastName: 'Moyo'),
      balance: Money(currency: 'USD', amount: 1240.50),
      card: IssuedCard(
        brand: 'Wiremit Visa',
        lastFour: '4417',
        expiryMonth: 8,
        expiryYear: 2029,
        holderName: 'RUDO MOYO',
      ),
      activity: [],
    );
  }
}
