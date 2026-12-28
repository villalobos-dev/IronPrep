import 'package:flutter/material.dart';

/// App palette, taken from the colours of competition weight plates on iron.
///
/// Widgets should read `Theme.of(context).colorScheme` first. Use these
/// constants directly only for the tupper states, which Material has no role for.
abstract final class AppColors {
  // Surfaces, from the back of the screen to the front.
  static const ironDeep = Color(0xFF0E1012);
  static const iron = Color(0xFF14171A);
  static const steelLow = Color(0xFF191D21);
  static const steel = Color(0xFF1E2327);
  static const steelRaised = Color(0xFF2A3035);
  static const steelTop = Color(0xFF32383E);
  static const outline = Color(0xFF7D878F);
  static const outlineSoft = Color(0xFF3A4248);

  // Text.
  static const chalk = Color(0xFFF2EFE8);
  static const chalkMuted = Color(0xFFB4BBC0);

  // Plates.
  static const plateYellow = Color(0xFFF5C518);
  static const plateGreen = Color(0xFF5FC98B);
  static const plateBlue = Color(0xFF7DB7FF);
  static const plateRed = Color(0xFFFF7A6E);

  // Dark plates: quiet backgrounds, each with its light text colour.
  static const yellowDark = Color(0xFF473A08);
  static const onYellowDark = Color(0xFFFFE08A);
  static const greenDark = Color(0xFF1F4A33);
  static const onGreenDark = Color(0xFFB5F0CD);
  static const blueDark = Color(0xFF1D3F66);
  static const onBlueDark = Color(0xFFD0E4FF);
  static const redDark = Color(0xFF5C1F1A);
  static const onRedDark = Color(0xFFFFDAD5);

  // Tupper states.
  static const fresh = plateGreen;
  static const frozen = plateBlue;
  static const expiring = plateYellow;
}
