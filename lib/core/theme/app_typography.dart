import 'package:material_ui/material_ui.dart';

/// Manrope, bundled as an asset so it works offline.
///
/// It is a variable font. Flutter maps `FontWeight` to its `wght` axis, so
/// styles must not set `fontVariations` for the weight: a fixed axis value
/// would override later `copyWith(fontWeight: ...)` calls.
abstract final class AppTypography {
  static const String fontFamily = 'Manrope';

  /// Courgette, bundled too: the app's name in the Home bar.
  static const String wordmarkFamily = 'Courgette';

  /// Manrope's 1 is narrower than its other digits. With figures of one
  /// width, amounts line up in columns and do not shift as they change.
  static const TextStyle _regular = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Amounts, titles and the keypad: Manrope looks thin at Material's
  /// weights for them.
  static const TextStyle _strong = TextStyle(
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// What the theme changes in Material's text styles.
  static const TextTheme textTheme = TextTheme(
    displayLarge: _regular,
    displayMedium: _regular,
    displaySmall: _strong,
    headlineLarge: _regular,
    headlineMedium: _regular,
    headlineSmall: _strong,
    titleLarge: _strong,
    titleMedium: _strong,
    titleSmall: _strong,
    bodyLarge: _regular,
    bodyMedium: _regular,
    bodySmall: _regular,
    labelLarge: _regular,
    labelMedium: _regular,
    labelSmall: _regular,
  );
}
