import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/core/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final light = a.computeLuminance();
  final dark = b.computeLuminance();
  final (high, low) = light > dark ? (light, dark) : (dark, light);
  return (high + 0.05) / (low + 0.05);
}

void main() {
  test('text is readable on every surface (WCAG AA, 4.5:1)', () {
    final colors = AppTheme.dark.colorScheme;
    final surfaces = [
      colors.surface,
      colors.surfaceContainerLowest,
      colors.surfaceContainerLow,
      colors.surfaceContainer,
      colors.surfaceContainerHigh,
      colors.surfaceContainerHighest,
    ];
    final texts = [
      colors.onSurface,
      colors.onSurfaceVariant,
      colors.primary,
      colors.secondary,
      colors.tertiary,
      colors.error,
    ];

    for (final surface in surfaces) {
      for (final text in texts) {
        expect(
          _contrast(text, surface),
          greaterThanOrEqualTo(4.5),
          reason: '$text on $surface',
        );
      }
    }
  });

  test('text is readable on every filled colour (WCAG AA, 4.5:1)', () {
    final c = AppTheme.dark.colorScheme;
    final pairs = [
      (c.onPrimary, c.primary),
      (c.onSecondary, c.secondary),
      (c.onTertiary, c.tertiary),
      (c.onError, c.error),
      (c.onPrimaryContainer, c.primaryContainer),
      (c.onSecondaryContainer, c.secondaryContainer),
      (c.onTertiaryContainer, c.tertiaryContainer),
      (c.onErrorContainer, c.errorContainer),
      (c.onInverseSurface, c.inverseSurface),
      (c.inversePrimary, c.inverseSurface),
      (c.primary, c.primaryContainer),
    ];

    for (final (text, background) in pairs) {
      expect(
        _contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '$text on $background',
      );
    }
  });

  test('component text styles have their own font size', () {
    final theme = AppTheme.dark;

    expect(theme.appBarTheme.titleTextStyle!.fontSize, 28);
    expect(theme.dialogTheme.titleTextStyle!.fontSize, 24);
    expect(theme.filledButtonTheme.style!.textStyle!.resolve({})!.fontSize, 22);
    expect(theme.chipTheme.labelStyle!.fontSize, 14);
  });
}
