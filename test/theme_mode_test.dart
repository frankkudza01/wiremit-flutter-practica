import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wiremit_app/core/theme/theme_mode.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme override is saved and restored', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);

    expect(await first.read(themeModeProvider.future), ThemeMode.system);
    await first.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
    expect(first.read(themeModeProvider).requireValue, ThemeMode.dark);

    final second = ProviderContainer();
    addTearDown(second.dispose);
    expect(await second.read(themeModeProvider.future), ThemeMode.dark);
  });
}
