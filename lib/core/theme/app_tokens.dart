import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Design tokens that Material's [ColorScheme] does not cover.
///
/// Widgets read them with `context.tokens` instead of hard-coding values,
/// so every palette, light and dark, stays consistent. The palettes live
/// in `AppPalettes`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const new({
    required this.bar,
    required this.onBar,
    required this.mark,
    required this.brand,
    required this.onBrand,
    required this.brandLine,
    required this.income,
    required this.incomeAccent,
    required this.expense,
    required this.expenseAccent,
    required this.transfer,
    required this.neutral,
    this.iconGlyph = const Color(0xFFFFFFFF),
    this.iconGlyphDark = const Color(0xDE000000),
    this.radius = 16,
    this.radiusSmall = 8,
    this.donutRingWidth = 36,
    this.pillarBorderWidth = 8,
    this.pillarBorderHitWidth = 32,
  });

  /// The app bars: a solid color, or the background itself in a quiet
  /// palette.
  final Color bar;

  /// Text and icons on [bar].
  final Color onBar;

  /// The app's name in the Home bar.
  final Color mark;

  /// The palette's accent: the Balance, the amount box and Save (RF-17).
  final Color brand;

  /// Text and icons on [brand], readable on their own (4.5:1).
  final Color onBrand;

  /// Brand lines on the background: the Balance grip and the outlines of
  /// the keypad and the category tiles. The [brand] itself, or a deeper
  /// shade where it would not stand out from the background.
  final Color brandLine;

  /// Income totals and text.
  final Color income;

  /// Livelier [income] for graphics, such as the Income ring (3:1).
  final Color incomeAccent;

  /// Expense totals and text.
  final Color expense;

  /// Livelier [expense] for graphics, such as the Expense ring (3:1).
  final Color expenseAccent;

  /// Transfer totals.
  final Color transfer;

  /// "No pillar" border and the empty donut ring.
  final Color neutral;

  /// Glyph drawn on a category or account color circle.
  final Color iconGlyph;

  /// Glyph on a light circle (amber, orange…), where [iconGlyph] would not
  /// stand out.
  final Color iconGlyphDark;

  /// Minimum contrast of a glyph on its circle (WCAG, for graphics).
  static const double minGlyphContrast = 3;

  /// Minimum contrast of normal text (WCAG AA).
  static const double minTextContrast = 4.5;

  /// The glyph that reads on [background]: [iconGlyph] when it contrasts
  /// enough, [iconGlyphDark] otherwise (accessibility).
  Color glyphOn(Color background) =>
      contrast(iconGlyph, background) >= minGlyphContrast
      ? iconGlyph
      : iconGlyphDark;

  /// [color], moved toward black or white (whichever contrasts more with
  /// [on]) just enough to reach the graphics contrast on it
  /// (accessibility): a line icon in a category's color. Text in that
  /// color asks [minTextContrast] as [min].
  ///
  /// It takes at most [_readableSteps] steps: on a mid-gray surface, such
  /// as one halfway through the light-to-dark theme animation, no color
  /// may reach [min], and it then settles for the extreme.
  static Color readable(
    Color color, {
    required Color on,
    double min = minGlyphContrast,
  }) {
    final target = contrast(Colors.black, on) >= contrast(Colors.white, on)
        ? Colors.black
        : Colors.white;
    var result = color;
    for (var step = 1; step <= _readableSteps; step++) {
      if (contrast(result, on) >= min) break;
      result = Color.lerp(color, target, step / _readableSteps)!;
    }
    return result;
  }

  static const int _readableSteps = 10;

  /// WCAG contrast ratio of two opaque colors, from 1 to 21.
  static double contrast(Color a, Color b) {
    final (la, lb) = (a.computeLuminance(), b.computeLuminance());
    final (light, dark) = la >= lb ? (la, lb) : (lb, la);
    return (light + 0.05) / (dark + 0.05);
  }

  final double radius;
  final double radiusSmall;

  /// Thickness of the donut's category ring.
  final double donutRingWidth;

  /// Thickness of the pillar border drawn outside the category ring.
  final double pillarBorderWidth;

  /// Touch area of the pillar border, wider than the visible border.
  final double pillarBorderHitWidth;

  @override
  AppTokens copyWith({
    Color? bar,
    Color? onBar,
    Color? mark,
    Color? brand,
    Color? onBrand,
    Color? brandLine,
    Color? income,
    Color? incomeAccent,
    Color? expense,
    Color? expenseAccent,
    Color? transfer,
    Color? neutral,
    Color? iconGlyph,
    Color? iconGlyphDark,
    double? radius,
    double? radiusSmall,
    double? donutRingWidth,
    double? pillarBorderWidth,
    double? pillarBorderHitWidth,
  }) {
    return AppTokens(
      bar: bar ?? this.bar,
      onBar: onBar ?? this.onBar,
      mark: mark ?? this.mark,
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      brandLine: brandLine ?? this.brandLine,
      income: income ?? this.income,
      incomeAccent: incomeAccent ?? this.incomeAccent,
      expense: expense ?? this.expense,
      expenseAccent: expenseAccent ?? this.expenseAccent,
      transfer: transfer ?? this.transfer,
      neutral: neutral ?? this.neutral,
      iconGlyph: iconGlyph ?? this.iconGlyph,
      iconGlyphDark: iconGlyphDark ?? this.iconGlyphDark,
      radius: radius ?? this.radius,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      donutRingWidth: donutRingWidth ?? this.donutRingWidth,
      pillarBorderWidth: pillarBorderWidth ?? this.pillarBorderWidth,
      pillarBorderHitWidth: pillarBorderHitWidth ?? this.pillarBorderHitWidth,
    );
  }

  /// Blends two palettes: the theme animation of a palette or mode change.
  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    return AppTokens(
      bar: c(bar, other.bar),
      onBar: c(onBar, other.onBar),
      mark: c(mark, other.mark),
      brand: c(brand, other.brand),
      onBrand: c(onBrand, other.onBrand),
      brandLine: c(brandLine, other.brandLine),
      income: c(income, other.income),
      incomeAccent: c(incomeAccent, other.incomeAccent),
      expense: c(expense, other.expense),
      expenseAccent: c(expenseAccent, other.expenseAccent),
      transfer: c(transfer, other.transfer),
      neutral: c(neutral, other.neutral),
      iconGlyph: c(iconGlyph, other.iconGlyph),
      iconGlyphDark: c(iconGlyphDark, other.iconGlyphDark),
      radius: d(radius, other.radius),
      radiusSmall: d(radiusSmall, other.radiusSmall),
      donutRingWidth: d(donutRingWidth, other.donutRingWidth),
      pillarBorderWidth: d(pillarBorderWidth, other.pillarBorderWidth),
      pillarBorderHitWidth: d(pillarBorderHitWidth, other.pillarBorderHitWidth),
    );
  }
}
