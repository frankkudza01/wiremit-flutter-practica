import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  testWidgets('button, amount, code and chip', (tester) async {
    String code = '';
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [_colors]),
        home: Scaffold(
          body: Column(
            children: [
              WmButton(label: 'Continue', onPressed: () {}),
              const AmountText(text: 'USD 12.50', masked: true),
              CodeInput(onChanged: (value) => code = value),
              const StatusChip(status: WmStatus.pending),
              const StatusChip(status: WmStatus.paid),
              const StatusChip(status: WmStatus.failed),
              const StatusChip(status: WmStatus.cancelled),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('USD ••.••'), findsOneWidget);
    expect(find.text('pending'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12ab345678');
    await tester.pump();
    expect(code, '123456');
  });
}

const _colors = WmColors(
  primary: Color(0xFF146C43),
  onPrimary: Color(0xFFFFFFFF),
  primaryPressed: Color(0xFF0E5233),
  background: Color(0xFFF3F6F4),
  surface: Color(0xFFFFFFFF),
  textPrimary: Color(0xFF14261C),
  textSecondary: Color(0xFF3E5348),
  border: Color(0xFFD5DDD8),
  success: Color(0xFF146C43),
  warning: Color(0xFF8A4B08),
  error: Color(0xFFB42318),
  touchTarget: 48,
  buttonHeight: 52,
  radiusPill: 999,
  radius8: 8,
  radius12: 12,
  gap: 4,
);
