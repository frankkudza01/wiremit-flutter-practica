import 'package:material_ui/material_ui.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryPressed,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
  });

  final Color primary;
  final Color primaryPressed;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;

  static const light = AppPalette(
    primary: Color(0xFF146C43),
    primaryPressed: Color(0xFF0E5233),
    background: Color(0xFFF3F6F4),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF14261C),
    textSecondary: Color(0xFF3E5348),
    border: Color(0xFFD5DDD8),
    success: Color(0xFF146C43),
    warning: Color(0xFF8A4B08),
    error: Color(0xFFB42318),
  );

  static const dark = AppPalette(
    primary: Color(0xFF3DDC97),
    primaryPressed: Color(0xFF2FBF80),
    background: Color(0xFF101612),
    surface: Color(0xFF1B2620),
    textPrimary: Color(0xFFF4F7F5),
    textSecondary: Color(0xFFC9D5CE),
    border: Color(0xFF314038),
    success: Color(0xFF7DFFB2),
    warning: Color(0xFFFFC56A),
    error: Color(0xFFFFB4A8),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}