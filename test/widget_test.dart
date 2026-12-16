import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_app/app.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/features/dashboard/balance_visibility.dart';
import 'package:wiremit_app/features/dashboard/dashboard_states.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DebugFlags.failDashboard = false;
    DebugFlags.failRefresh = false;
  });

  testWidgets('dashboard shows the loaded customer', (tester) async {
    await _pumpApp(tester, _ReadyDashboard());

    expect(find.text('Hi, Rudo'), findsOneWidget);
    expect(find.textContaining('USD 1,240.50'), findsOneWidget);
    expect(find.text('Verify your identity'), findsOneWidget);
    expect(find.text('Add card to wallet'), findsOneWidget);
    expect(find.textContaining('Not in'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('hiding the balance is remembered', (tester) async {
    await _pumpApp(tester, _ReadyDashboard());

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pump();

    expect(find.textContaining('•'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(balanceHiddenKey), isTrue);
  });

  testWidgets('empty activity has its own state', (tester) async {
    await _pumpApp(tester, _ReadyDashboard(activity: const <Activity>[]));

    expect(find.text('No activity yet'), findsOneWidget);
  });

  testWidgets('a failed load offers retry', (tester) async {
    await _pumpApp(tester, _BrokenDashboard());

    expect(find.text('Could not load your dashboard'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.text('Could not load your dashboard'), findsOneWidget);
  });

  testWidgets('the first load uses a skeleton', (tester) async {
    await _pumpApp(tester, _PendingDashboard(), settle: false);

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('debug menu exposes both failure switches', (tester) async {
    await _pumpApp(tester, _ReadyDashboard());

    await tester.tap(find.byTooltip('Debug'));
    await tester.pumpAndSettle();

    expect(find.text('Fail dashboard load'), findsOneWidget);
    expect(find.text('Fail dashboard refresh'), findsOneWidget);
    expect(find.text('Component gallery'), findsOneWidget);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  DashboardRepository repository, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
        dashboardRepositoryProvider.overrideWithValue(repository),
      ],
      child: const WiremitApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

class _ReadyDashboard implements DashboardRepository {
  _ReadyDashboard({this.activity});

  final List<Activity>? activity;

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
      activity: activity ??
          [
            Activity.labelled(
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

class _BrokenDashboard implements DashboardRepository {
  @override
  Future<Dashboard> load() async => throw DashboardLoadException();
}

class _PendingDashboard implements DashboardRepository {
  @override
  Future<Dashboard> load() => Completer<Dashboard>().future;
}
