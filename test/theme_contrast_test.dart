import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/palette.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/typography.dart';

void main() {
  test('type scale matches the brief', () {
    expect(AppTypography.display.fontFamily, 'Poppins');
    expect(AppTypography.display.fontSize, 32);
    expect(AppTypography.display.height, 40 / 32);
    expect(AppTypography.display.fontWeight, FontWeight.w600);
    expect(
      AppTypography.display.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );

    expect(AppTypography.title.fontSize, 22);
    expect(AppTypography.title.height, 28 / 22);
    expect(AppTypography.title.fontWeight, FontWeight.w600);

    expect(AppTypography.heading.fontSize, 17);
    expect(AppTypography.heading.height, 24 / 17);
    expect(AppTypography.heading.fontWeight, FontWeight.w500);

    expect(AppTypography.body.fontSize, 15);
    expect(AppTypography.body.height, 22 / 15);
    expect(AppTypography.body.fontWeight, FontWeight.w400);

    expect(AppTypography.caption.fontSize, 13);
    expect(AppTypography.caption.height, 18 / 13);
    expect(AppTypography.caption.fontWeight, FontWeight.w400);

    expect(AppTypography.button.fontSize, 15);
    expect(AppTypography.button.height, 20 / 15);
    expect(AppTypography.button.fontWeight, FontWeight.w600);
  });

  test('light and dark text stays within WCAG AA', () {
    _check(AppPalette.light, AppTheme.light());
    _check(AppPalette.dark, AppTheme.dark());
  });
}

void _check(AppPalette colors, ThemeData theme) {
  final onPrimary = theme.colorScheme.onPrimary;

  // Body-sized text. 4.5:1.
  for (final bg in [colors.background, colors.surface]) {
    _expect(colors.textPrimary, bg, 4.5);
    _expect(colors.textSecondary, bg, 4.5);
    _expect(colors.success, bg, 4.5);
    _expect(colors.warning, bg, 4.5);
    _expect(colors.error, bg, 4.5);
  }

  _expect(onPrimary, colors.primary, 4.5);
  _expect(onPrimary, colors.primaryPressed, 4.5);
  _expect(theme.colorScheme.onError, colors.error, 4.5);

  // Display and title are large text. 3:1 is the floor.
  _expect(colors.textPrimary, colors.background, 3);
  _expect(colors.textPrimary, colors.surface, 3);
}

void _expect(Color fg, Color bg, double min) {
  expect(contrast(fg, bg), greaterThanOrEqualTo(min));
}

double contrast(Color fg, Color bg) {
  final hi = math.max(luminance(fg), luminance(bg));
  final lo = math.min(luminance(fg), luminance(bg));
  return (hi + 0.05) / (lo + 0.05);
}

double luminance(Color color) {
  double channel(double c) {
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
}