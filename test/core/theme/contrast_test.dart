import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/icons/icon_catalog.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_theme.dart';
import 'package:saisho_kakeibo/core/theme/app_tokens.dart';

/// The app's own colors stay readable in every palette, light and dark
/// (accessibility): the money colors and the ink on the bars and on the
/// brand are text (4.5:1, WCAG AA); the icon glyphs, the brand lines and
/// the rings are graphics (3:1).
void main() {
  final themes = [
    for (final palette in AppPalette.values)
      for (final brightness in Brightness.values)
        (palette, AppTheme.of(palette, brightness)),
  ];
  for (final (palette, theme) in themes) {
    final tokens = theme.extension<AppTokens>()!;
    final scheme = theme.colorScheme;
    group('${palette.name} ${theme.brightness.name} theme', () {
      for (final (name, color) in [
        ('income', tokens.income),
        ('expense', tokens.expense),
        ('transfer', tokens.transfer),
      ]) {
        for (final (surfaceName, surface) in [
          ('surface', scheme.surface),
          ('surfaceContainerHighest', scheme.surfaceContainerHighest),
        ]) {
          test('$name text on $surfaceName', () {
            expect(
              AppTokens.contrast(color, surface),
              greaterThanOrEqualTo(4.5),
            );
          });
        }
      }

      test('the Expense, Transfer and Income rings', () {
        for (final color in [
          tokens.incomeAccent,
          tokens.expenseAccent,
          tokens.transfer,
        ]) {
          expect(
            AppTokens.contrast(color, scheme.surface),
            greaterThanOrEqualTo(AppTokens.minGlyphContrast),
            reason: '$color',
          );
        }
      });

      test('line icons and their text in any palette color', () {
        for (final color in IconCatalog.palette) {
          expect(
            AppTokens.contrast(
              AppTokens.readable(color, on: scheme.surface),
              scheme.surface,
            ),
            greaterThanOrEqualTo(AppTokens.minGlyphContrast),
          );
          expect(
            AppTokens.contrast(
              AppTokens.readable(
                color,
                on: scheme.surface,
                min: AppTokens.minTextContrast,
              ),
              scheme.surface,
            ),
            greaterThanOrEqualTo(AppTokens.minTextContrast),
          );
        }
      });

      test('ink on the bars and on the brand color', () {
        expect(
          AppTokens.contrast(tokens.onBar, tokens.bar),
          greaterThanOrEqualTo(AppTokens.minTextContrast),
        );
        expect(
          AppTokens.contrast(tokens.onBrand, tokens.brand),
          greaterThanOrEqualTo(AppTokens.minTextContrast),
        );
        // The app's name is large text: 3:1.
        expect(
          AppTokens.contrast(tokens.mark, tokens.bar),
          greaterThanOrEqualTo(AppTokens.minGlyphContrast),
        );
      });

      test('the brand lines and the brand stand out from the screen', () {
        expect(
          AppTokens.contrast(tokens.brandLine, scheme.surface),
          greaterThanOrEqualTo(AppTokens.minGlyphContrast),
        );
      });

      test('Material primary reads as text on the surface', () {
        expect(
          AppTokens.contrast(scheme.primary, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
    });
  }

  test('readable ends on any surface, mid-gray ones too', () {
    // A theme animation crosses every gray between the light and dark
    // backgrounds; on those no color reaches 3:1, which once froze the app
    // (ANR).
    const purple = Color(0xFF8E24AA);
    for (var t = 0.0; t <= 1; t += 0.05) {
      final surface = Color.lerp(
        AppTheme.light().colorScheme.surface,
        AppTheme.dark().colorScheme.surface,
        t,
      )!;
      final result = AppTokens.readable(purple, on: surface);
      expect(
        AppTokens.contrast(result, surface),
        greaterThanOrEqualTo(
          AppTokens.contrast(
            purple,
            surface,
          ).clamp(0, AppTokens.minGlyphContrast),
        ),
      );
    }
    // The extreme when nothing reaches the contrast.
    expect(
      AppTokens.readable(purple, on: const Color(0xFF777777), min: 21),
      Colors.black,
    );
  });

  test('readable keeps a color that already contrasts', () {
    const indigo = Color(0xFF3949AB);
    expect(AppTokens.readable(indigo, on: Colors.white), indigo);
    expect(
      AppTokens.readable(const Color(0xFFFFB300), on: Colors.white),
      isNot(const Color(0xFFFFB300)),
    );
  });

  test('icon glyphs on every palette color and the neutral one', () {
    for (final (_, theme) in themes) {
      final tokens = theme.extension<AppTokens>()!;
      for (final color in [...IconCatalog.palette, tokens.neutral]) {
        expect(
          AppTokens.contrast(tokens.glyphOn(color), color),
          greaterThanOrEqualTo(AppTokens.minGlyphContrast),
          reason: '$color',
        );
      }
    }
    final tokens = AppTheme.light().extension<AppTokens>()!;
    expect(tokens.glyphOn(const Color(0xFF3949AB)), Colors.white);
    expect(tokens.glyphOn(const Color(0xFFFFB300)), tokens.iconGlyphDark);
  });
}
