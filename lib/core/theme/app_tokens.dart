import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Design tokens that Material's [ColorScheme] does not cover.
///
/// Widgets read them with `context.tokens` instead of hard-coding values,
/// so light and dark themes stay consistent.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const new({
    required this.brand,
    required this.onBrand,
    required this.onBrandOutline,
    required this.income,
    required this.incomeAccent,
    required this.expense,
    required this.expenseAccent,
    required this.transfer,
    required this.neutral,
    required this.iconGlyph,
    required this.iconGlyphDark,
    required this.radius,
    required this.radiusSmall,
    required this.donutRingWidth,
    required this.pillarBorderWidth,
    required this.pillarBorderHitWidth,
  });

  static const AppTokens light = AppTokens(
    brand: Color(0xFFE5A93B),
    onBrand: Color(0xFFFFFFFF),
    onBrandOutline: Color(0xFF875A06),
    income: Color(0xFF127033),
    incomeAccent: Color(0xFF2E9E4E),
    expense: Color(0xFFBF2626),
    expenseAccent: Color(0xFFE5484D),
    transfer: Color(0xFF6B6153),
    neutral: Color(0xFFCFC6B6),
    iconGlyph: Color(0xFFFFFFFF),
    iconGlyphDark: Color(0xDE000000),
    radius: 16,
    radiusSmall: 8,
    donutRingWidth: 36,
    pillarBorderWidth: 8,
    pillarBorderHitWidth: 32,
  );

  static const AppTokens dark = AppTokens(
    brand: Color(0xFFD99D33),
    onBrand: Color(0xFFFFFFFF),
    onBrandOutline: Color(0xFF875A06),
    income: Color(0xFF6FD08A),
    incomeAccent: Color(0xFF6FD08A),
    expense: Color(0xFFFF8A80),
    expenseAccent: Color(0xFFFF8A80),
    transfer: Color(0xFFC2B8A7),
    neutral: Color(0xFF5C5447),
    iconGlyph: Color(0xFFFFFFFF),
    iconGlyphDark: Color(0xDE000000),
    radius: 16,
    radiusSmall: 8,
    donutRingWidth: 36,
    pillarBorderWidth: 8,
    pillarBorderHitWidth: 32,
  );

  /// The app's amber-mustard: the bars and the Balance (RF-17).
  final Color brand;

  /// Text and icons on [brand]: white, which alone does not contrast
  /// enough with it, so they carry [onBrandShadows].
  final Color onBrand;

  /// The thin outline around [onBrand] that makes it readable: a deep
  /// amber of the brand's own hue, opaque, so it reads as a shade of the
  /// bar rather than a dark halo (a translucent black turned a murky
  /// olive on the amber).
  final Color onBrandOutline;

  /// A hairline outline of [onBrandOutline], drawn as shadows on eight
  /// sides: text and icons on [brand] use it. It is meant to be felt, not
  /// seen: the ink stands out from the amber without a visible border.
  List<Shadow> get onBrandShadows => [
    for (final (dx, dy) in _outlineOffsets)
      Shadow(
        color: onBrandOutline,
        offset: Offset(dx * _outlineWidth, dy * _outlineWidth),
        blurRadius: _outlineWidth,
      ),
  ];

  static const double _outlineWidth = 0.35;
  static const List<(double, double)> _outlineOffsets = [
    (-1, -1),
    (0, -1),
    (1, -1),
    (-1, 0),
    (1, 0),
    (-1, 1),
    (0, 1),
    (1, 1),
  ];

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
    Color? brand,
    Color? onBrand,
    Color? onBrandOutline,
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
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      onBrandOutline: onBrandOutline ?? this.onBrandOutline,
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

  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      onBrandOutline: Color.lerp(onBrandOutline, other.onBrandOutline, t)!,
      income: Color.lerp(income, other.income, t)!,
      incomeAccent: Color.lerp(incomeAccent, other.incomeAccent, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseAccent: Color.lerp(expenseAccent, other.expenseAccent, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      iconGlyph: Color.lerp(iconGlyph, other.iconGlyph, t)!,
      iconGlyphDark: Color.lerp(iconGlyphDark, other.iconGlyphDark, t)!,
      radius: lerpDouble(radius, other.radius, t)!,
      radiusSmall: lerpDouble(radiusSmall, other.radiusSmall, t)!,
      donutRingWidth: lerpDouble(donutRingWidth, other.donutRingWidth, t)!,
      pillarBorderWidth: lerpDouble(
        pillarBorderWidth,
        other.pillarBorderWidth,
        t,
      )!,
      pillarBorderHitWidth: lerpDouble(
        pillarBorderHitWidth,
        other.pillarBorderHitWidth,
        t,
      )!,
    );
  }
}
