import 'package:flutter/material.dart';

import 'app_sizes.dart';

/// Styles for ready-made Material components.
///
/// Yellow marks what is selected and green marks what is done, so a ticked
/// checkbox is green and the current tab is yellow.
abstract final class ComponentThemes {
  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSizes.radius),
  );

  static ThemeData apply(ThemeData theme) {
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return theme.copyWith(
      navigationBarTheme: _navigationBar(colors, text),
      segmentedButtonTheme: _segmentedButton(colors, text),
      chipTheme: _chip(colors, text),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) &&
                  !states.contains(WidgetState.disabled)
              ? colors.secondary
              : null,
        ),
        checkColor: WidgetStatePropertyAll(colors.onSecondary),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: theme.inputDecorationTheme,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.buttonHeight),
          shape: _shape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        showDragHandle: true,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: colors.surfaceContainerHighest,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static NavigationBarThemeData _navigationBar(
    ColorScheme colors,
    TextTheme text,
  ) {
    Color color(Set<WidgetState> states) =>
        states.contains(WidgetState.selected)
        ? colors.primary
        : colors.onSurfaceVariant;

    return NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: color(states)),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelLarge!.copyWith(color: color(states)),
      ),
    );
  }

  static SegmentedButtonThemeData _segmentedButton(
    ColorScheme colors,
    TextTheme text,
  ) {
    return SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(64, AppSizes.buttonHeight),
        shape: _shape,
        textStyle: text.labelLarge,
        foregroundColor: colors.onSurface,
        selectedBackgroundColor: colors.primaryContainer,
        selectedForegroundColor: colors.onPrimaryContainer,
      ),
    );
  }

  static ChipThemeData _chip(ColorScheme colors, TextTheme text) {
    return ChipThemeData(
      backgroundColor: colors.surfaceContainer,
      selectedColor: colors.primaryContainer,
      checkmarkColor: colors.onPrimaryContainer,
      shape: _shape,
      side: BorderSide(color: colors.outline),
      labelStyle: text.labelLarge!.copyWith(color: colors.onSurface),
      secondaryLabelStyle: text.labelLarge!.copyWith(
        color: colors.onPrimaryContainer,
      ),
    );
  }
}
