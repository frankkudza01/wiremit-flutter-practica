import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';

void main() {
  testWidgets('StatusChip golden in light mode', (tester) async {
    await _pumpChips(tester, AppTheme.light());
    await expectLater(
      find.byKey(const ValueKey('status_chip_sheet')),
      matchesGoldenFile('goldens/status_chip_light.png'),
    );
  });

  testWidgets('StatusChip golden in dark mode', (tester) async {
    await _pumpChips(tester, AppTheme.dark());
    await expectLater(
      find.byKey(const ValueKey('status_chip_sheet')),
      matchesGoldenFile('goldens/status_chip_dark.png'),
    );
  });
}

Future<void> _pumpChips(WidgetTester tester, ThemeData theme) async {
  tester.view.physicalSize = const Size(360, 140);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: Center(
          child: RepaintBoundary(
            key: const ValueKey('status_chip_sheet'),
            child: Container(
              color: theme.scaffoldBackgroundColor,
              padding: const EdgeInsets.all(16),
              child: const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusChip(status: WmStatus.pending),
                  StatusChip(status: WmStatus.paid),
                  StatusChip(status: WmStatus.active),
                  StatusChip(status: WmStatus.failed),
                  StatusChip(status: WmStatus.cancelled),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
