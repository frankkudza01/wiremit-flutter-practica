import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  test('theme uses Poppins', () {
    final theme = wmTheme();
    expect(theme.textTheme.bodyLarge?.fontFamily, WmTokens.fontFamily);
  });
}