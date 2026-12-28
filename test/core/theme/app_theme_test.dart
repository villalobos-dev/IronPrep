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
      colors.surfaceContainer,
      colors.surfaceContainerHigh,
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
    expect(
      _contrast(colors.onPrimary, colors.primary),
      greaterThanOrEqualTo(4.5),
    );
  });
}
