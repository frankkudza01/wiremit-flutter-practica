import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_app/app.dart';
import 'package:wiremit_app/providers.dart';

import 'fakes/memory_app_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dashboard loads seed data', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPrefsProvider.overrideWithValue(MemoryAppPrefs())],
        child: const WiremitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hi, Tariro'), findsOneWidget);
    expect(find.textContaining('USD 1,248.50'), findsOneWidget);
    expect(find.text('Verify your identity'), findsOneWidget);
    expect(find.text('Add card to wallet'), findsOneWidget);
  });
}
