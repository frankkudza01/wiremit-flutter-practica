import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/src/tokens.dart';

ThemeData wmTheme() {
  const family = WmTokens.fontFamily;
  return ThemeData(
    useMaterial3: true,
    fontFamily: family,
    scaffoldBackgroundColor: WmTokens.background,
    colorScheme: const ColorScheme.light(
      primary: WmTokens.primary,
      onPrimary: WmTokens.onPrimary,
      surface: WmTokens.surface,
      onSurface: WmTokens.textPrimary,
      error: WmTokens.error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: WmTokens.background,
      foregroundColor: WmTokens.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: family,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: WmTokens.textPrimary,
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: family,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: WmTokens.textPrimary,
        height: 1.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: family,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: WmTokens.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: WmTokens.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: WmTokens.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: WmTokens.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: family,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: WmTokens.onPrimary,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: WmTokens.surfaceMuted,
      thickness: 1,
      space: 1,
    ),
  );
}
