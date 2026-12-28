import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_sizes.dart';
import 'component_themes.dart';

/// The app's only theme. IronPrep is always dark.
abstract final class AppTheme {
  static const _bodyFont = 'Barlow';
  static const _displayFont = 'BarlowCondensed';

  /// Every role our components use is set: Flutter fills a missing one with a strong accent or
  /// the background colour, which breaks components added later.
  static const _colors = ColorScheme.dark(
    primary: AppColors.plateYellow,
    onPrimary: AppColors.iron,
    primaryContainer: AppColors.yellowDark,
    onPrimaryContainer: AppColors.onYellowDark,
    secondary: AppColors.plateGreen,
    onSecondary: AppColors.iron,
    secondaryContainer: AppColors.greenDark,
    onSecondaryContainer: AppColors.onGreenDark,
    tertiary: AppColors.plateBlue,
    onTertiary: AppColors.iron,
    tertiaryContainer: AppColors.blueDark,
    onTertiaryContainer: AppColors.onBlueDark,
    error: AppColors.plateRed,
    onError: AppColors.iron,
    errorContainer: AppColors.redDark,
    onErrorContainer: AppColors.onRedDark,
    surface: AppColors.iron,
    onSurface: AppColors.chalk,
    onSurfaceVariant: AppColors.chalkMuted,
    surfaceDim: AppColors.ironDeep,
    surfaceBright: AppColors.steelTop,
    surfaceContainerLowest: AppColors.ironDeep,
    surfaceContainerLow: AppColors.steelLow,
    surfaceContainer: AppColors.steel,
    surfaceContainerHigh: AppColors.steelRaised,
    surfaceContainerHighest: AppColors.steelTop,
    inverseSurface: AppColors.chalk,
    onInverseSurface: AppColors.iron,
    inversePrimary: AppColors.yellowDark,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineSoft,
  );

  static final ThemeData dark = ComponentThemes.apply(_build());

  static ThemeData _build() {
    final base = ThemeData(colorScheme: _colors, fontFamily: _bodyFont);
    // Flutter adds the font sizes only when a widget reads the theme. The
    // component styles below need them now, or they fall back to 14 px.
    final sizes = Typography.material2021().englishLike;
    final text = _textTheme(sizes.merge(base.textTheme));
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
    );
    const buttonSize = Size(64, AppSizes.buttonHeight);

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarThemeData(
        backgroundColor: AppColors.iron,
        titleTextStyle: text.headlineMedium,
        centerTitle: false,
        // Lines up the last icon with the page margin.
        actionsPadding: const EdgeInsets.only(right: 4),
      ),
      cardTheme: CardThemeData(
        color: AppColors.steel,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: shape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.steelRaised,
        shape: shape,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: shape,
          textStyle: text.titleLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: shape,
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: shape,
          textStyle: text.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.steelRaised,
        errorMaxLines: 3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
    );
  }

  /// Condensed type for numbers and titles, regular Barlow for reading.
  static TextTheme _textTheme(TextTheme base) {
    TextStyle display(TextStyle? style, FontWeight weight) => style!.copyWith(
      fontFamily: _displayFont,
      fontWeight: weight,
      letterSpacing: 0,
      // Digits of equal width, so a countdown does not move sideways.
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return base.copyWith(
      displayLarge: display(base.displayLarge, FontWeight.w700),
      displayMedium: display(base.displayMedium, FontWeight.w700),
      displaySmall: display(base.displaySmall, FontWeight.w700),
      headlineLarge: display(base.headlineLarge, FontWeight.w700),
      headlineMedium: display(base.headlineMedium, FontWeight.w700),
      headlineSmall: display(base.headlineSmall, FontWeight.w700),
      titleLarge: display(base.titleLarge, FontWeight.w600),
      titleMedium: base.titleMedium!.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall!.copyWith(fontWeight: FontWeight.w600),
      labelLarge: base.labelLarge!.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
