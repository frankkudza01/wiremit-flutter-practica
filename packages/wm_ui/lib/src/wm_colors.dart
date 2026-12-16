import 'package:material_ui/material_ui.dart';

class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryPressed,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.touchTarget,
    required this.buttonHeight,
    required this.radiusPill,
    required this.radius8,
    required this.radius12,
    required this.gap,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryPressed;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final double touchTarget;
  final double buttonHeight;
  final double radiusPill;
  final double radius8;
  final double radius12;
  final double gap;

  static WmColors of(BuildContext context) {
    final colors = Theme.of(context).extension<WmColors>();
    assert(colors != null, 'Theme is missing WmColors');
    return colors!;
  }

  @override
  WmColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryPressed,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
    double? touchTarget,
    double? buttonHeight,
    double? radiusPill,
    double? radius8,
    double? radius12,
    double? gap,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      touchTarget: touchTarget ?? this.touchTarget,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      radiusPill: radiusPill ?? this.radiusPill,
      radius8: radius8 ?? this.radius8,
      radius12: radius12 ?? this.radius12,
      gap: gap ?? this.gap,
    );
  }

  @override
  WmColors lerp(ThemeExtension<WmColors>? other, double t) {
    if (other is! WmColors) return this;
    return WmColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      touchTarget: touchTarget + (other.touchTarget - touchTarget) * t,
      buttonHeight: buttonHeight + (other.buttonHeight - buttonHeight) * t,
      radiusPill: radiusPill + (other.radiusPill - radiusPill) * t,
      radius8: radius8 + (other.radius8 - radius8) * t,
      radius12: radius12 + (other.radius12 - radius12) * t,
      gap: gap + (other.gap - gap) * t,
    );
  }
}
