import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_palettes.dart';
import 'package:saisho_kakeibo/core/theme/app_theme.dart';
import 'package:saisho_kakeibo/core/theme/app_tokens.dart';

void main() {
  final sumi = AppPalettes.sumiLight.tokens;
  final ai = AppPalettes.aiDark.tokens;

  group('AppTheme', () {
    test('every palette exposes its tokens, light and dark', () {
      for (final palette in AppPalette.values) {
        for (final brightness in Brightness.values) {
          final scheme = AppPalettes.of(palette, brightness);
          final theme = AppTheme.of(palette, brightness);
          expect(theme.extension<AppTokens>(), scheme.tokens);
          expect(theme.colorScheme.brightness, brightness);
          expect(theme.colorScheme.surface, scheme.surface);
          expect(theme.scaffoldBackgroundColor, scheme.surface);
          expect(theme.colorScheme.onSurface, scheme.onSurface);
          expect(theme.appBarTheme.backgroundColor, scheme.tokens.bar);
          expect(theme.appBarTheme.foregroundColor, scheme.tokens.onBar);
        }
      }
    });

    test('Sumi is the default palette', () {
      expect(const AppSettings().palette, AppPalette.sumi);
      expect(AppTheme.light().extension<AppTokens>(), sumi);
      expect(
        AppTheme.dark().extension<AppTokens>(),
        AppPalettes.sumiDark.tokens,
      );
    });

    test('a palette or mode change animates briefly', () {
      expect(
        AppTheme.animation.duration,
        lessThanOrEqualTo(const Duration(milliseconds: 300)),
      );
      expect(AppTheme.animation.curve, Curves.easeOutCubic);
    });

    test('the palettes differ from one another', () {
      final brands = {
        for (final palette in AppPalette.values)
          AppPalettes.of(palette, Brightness.light).tokens.brand,
      };
      expect(brands, hasLength(AppPalette.values.length));
    });
  });

  group('AppTokens', () {
    test('lerp blends two palettes', () {
      final mid = sumi.lerp(ai, 0.5);

      expect(mid.bar, Color.lerp(sumi.bar, ai.bar, 0.5));
      expect(mid.brand, Color.lerp(sumi.brand, ai.brand, 0.5));
      expect(mid.income, Color.lerp(sumi.income, ai.income, 0.5));
      expect(mid.neutral, Color.lerp(sumi.neutral, ai.neutral, 0.5));
      expect(mid.donutRingWidth, sumi.donutRingWidth);
      expect(sumi.lerp(ai, 1).mark, ai.mark);
    });

    test('lerp with null keeps the tokens', () {
      expect(sumi.lerp(null, 0.5), sumi);
    });

    test('copyWith replaces only the given tokens', () {
      final copy = sumi.copyWith(
        neutral: const Color(0xFF000000),
        brandLine: const Color(0xFF123456),
        pillarBorderHitWidth: 40,
      );

      expect(copy.neutral, const Color(0xFF000000));
      expect(copy.brandLine, const Color(0xFF123456));
      expect(copy.pillarBorderHitWidth, 40);
      expect(copy.income, sumi.income);
      expect(copy.donutRingWidth, sumi.donutRingWidth);
      expect(sumi.copyWith().radius, sumi.radius);
    });

    test('the pillar border hit area is wider than the border', () {
      for (final palette in AppPalette.values) {
        for (final brightness in Brightness.values) {
          final tokens = AppPalettes.of(palette, brightness).tokens;
          expect(
            tokens.pillarBorderHitWidth,
            greaterThan(tokens.pillarBorderWidth),
          );
        }
      }
    });
  });
}
