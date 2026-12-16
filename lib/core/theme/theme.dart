import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/palette.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/core/theme/typography.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _theme(AppPalette.light, Brightness.light);

  static ThemeData dark() => _theme(AppPalette.dark, Brightness.dark);

  static ThemeData _theme(AppPalette colors, Brightness brightness) {
    final onPrimary = brightness == Brightness.light
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF062015);
    final onError = brightness == Brightness.light
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF2A0C08);

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.radius12),
    );

    ButtonStyle filledStyle() {
      return FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: onPrimary,
        disabledBackgroundColor: colors.border,
        disabledForegroundColor: colors.textSecondary,
        minimumSize: const Size.fromHeight(AppTokens.touchTarget),
        textStyle: AppTypography.button,
        shape: shape,
        animationDuration: AppTokens.motion,
      ).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.border;
          if (states.contains(WidgetState.pressed)) {
            return colors.primaryPressed;
          }
          return colors.primary;
        }),
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.family,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      dividerColor: colors.border,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: onPrimary,
        secondary: colors.primary,
        onSecondary: onPrimary,
        error: colors.error,
        onError: onError,
        surface: colors.surface,
        onSurface: colors.textPrimary,
      ),
      extensions: [
        colors,
        WmColors(
          primary: colors.primary,
          onPrimary: onPrimary,
          primaryPressed: colors.primaryPressed,
          background: colors.background,
          surface: colors.surface,
          textPrimary: colors.textPrimary,
          textSecondary: colors.textSecondary,
          border: colors.border,
          success: colors.success,
          warning: colors.warning,
          error: colors.error,
          touchTarget: AppTokens.touchTarget,
          buttonHeight: AppTokens.buttonHeight,
          radiusPill: AppTokens.radiusPill,
          radius8: AppTokens.radius8,
          radius12: AppTokens.radius12,
          gap: AppTokens.space4,
        ),
      ],
      textTheme: TextTheme(
        displayLarge: AppTypography.display.copyWith(color: colors.textPrimary),
        titleLarge: AppTypography.title.copyWith(color: colors.textPrimary),
        titleMedium: AppTypography.heading.copyWith(color: colors.textPrimary),
        bodyLarge: AppTypography.body.copyWith(color: colors.textPrimary),
        bodyMedium: AppTypography.body.copyWith(color: colors.textSecondary),
        bodySmall: AppTypography.caption.copyWith(color: colors.textSecondary),
        labelLarge: AppTypography.button,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle:
            AppTypography.heading.copyWith(color: colors.textPrimary),
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size.fromHeight(AppTokens.touchTarget),
          textStyle: AppTypography.button,
          side: BorderSide(color: colors.primary),
          shape: shape,
          animationDuration: AppTokens.motion,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return colors.surface;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.border,
      ),
      dividerTheme:
          DividerThemeData(color: colors.border, thickness: 1, space: 1),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
