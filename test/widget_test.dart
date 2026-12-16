import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_app/app.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dashboard shows the loaded customer', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
          dashboardRepositoryProvider.overrideWithValue(_ReadyDashboard()),
        ],
        child: const WiremitApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Hi, Rudo'), findsOneWidget);
    expect(find.textContaining('USD 1,240.50'), findsOneWidget);
    expect(find.text('Verify your identity'), findsOneWidget);
    expect(find.text('Not in wallet'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();
    expect(find.textContaining('USD ••••••'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Component gallery'), 120);
    expect(find.text('Component gallery'), findsOneWidget);
  });
}

class _ReadyDashboard implements DashboardRepository {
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
