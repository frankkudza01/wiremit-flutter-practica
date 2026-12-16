import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/data/app_prefs.dart';
import 'package:wiremit_app/features/dashboard/dashboard_screen.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';
import 'package:wiremit_app/providers.dart';

import '../fakes/memory_app_prefs.dart';

void main() {
  testWidgets('dashboard displays error state when repository fails',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPrefsProvider.overrideWithValue(MemoryAppPrefs()),
          dashboardRepositoryProvider.overrideWithValue(_FailingDashboard()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not load dashboard'), findsOneWidget);
    expect(find.textContaining('network offline'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('dashboard reflects not started, in review, and verified states',
      (tester) async {
    for (final entry in {
      IdentityStatus.notStarted: 'Verify your identity',
      IdentityStatus.inReview: 'Identity in review',
      IdentityStatus.verified: 'Identity verified',
    }.entries) {
      final prefs = MemoryAppPrefs();
      await prefs.setIdentityStatus(entry.key);

      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(entry.key),
          overrides: [
            appPrefsProvider.overrideWithValue(prefs),
            dashboardRepositoryProvider.overrideWithValue(_StaticDashboard()),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(entry.value), findsOneWidget);
    }
  });
}

class _FailingDashboard implements DashboardRepository {
  @override
  Future<Dashboard> load() async {
    throw StateError('network offline');
  }
}

class _StaticDashboard implements DashboardRepository {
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
      activity: const [],
    );
  }
}
