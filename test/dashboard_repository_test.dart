import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/features/dashboard/data/mock_dashboard_repository.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => DebugFlags.failDashboard = false);

  test('loads Rudo Moyo and a thousand activity rows', () async {
    final dashboard = await MockDashboardRepository(wait: Duration.zero).load();

    expect(dashboard.customer.firstName, 'Rudo');
    expect(dashboard.customer.lastName, 'Moyo');
    expect(dashboard.balance.amount, 1240.50);
    expect(dashboard.balance.currency, 'USD');
    expect(dashboard.card.brand, 'Wiremit Visa');
    expect(dashboard.card.lastFour, '4417');
    expect(dashboard.card.expiryLabel, '08/29');
    expect(dashboard.activity, hasLength(1000));
    expect(dashboard.activity.first.status, ActivityStatus.pending);
  });

  test('debug switch fails the load before parsing', () {
    DebugFlags.failDashboard = true;
    expect(
      MockDashboardRepository(wait: Duration.zero).load(),
      throwsA(isA<DashboardLoadException>()),
    );
  });
}
