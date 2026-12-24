import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/theme/app_theme.dart';
import 'package:saisho_kakeibo/core/theme/app_typography.dart';

double _width(TextStyle style, [String text = 'Balance 4.250.000']) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  setUpAll(() async {
    final bytes = File('assets/fonts/manrope/Manrope.ttf').readAsBytesSync();
    final loader = FontLoader(AppTypography.fontFamily)
      ..addFont(Future.syncValue(ByteData.sublistView(bytes)));
    await loader.load();
  });

  group('AppTypography', () {
    test('themes use Manrope', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        expect(theme.textTheme.bodyMedium?.fontFamily, 'Manrope');
        expect(theme.primaryTextTheme.titleLarge?.fontFamily, 'Manrope');
      }
    });

    // Guards the variable font: a fixed `wght` axis in the theme would make
    // `copyWith(fontWeight: ...)` render at the theme's weight.
    test('copyWith(fontWeight) changes the rendered weight', () {
      final body = AppTheme.light().textTheme.bodyMedium!;

      expect(body.fontVariations, isNull);
      expect(
        _width(body.copyWith(fontWeight: FontWeight.w700)),
        greaterThan(_width(body)),
      );
    });

    test('every style has figures of one width, so amounts line up', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        final t = theme.textTheme;
        for (final style in [
          t.displayLarge,
          t.displayMedium,
          t.displaySmall,
          t.headlineLarge,
          t.headlineMedium,
          t.headlineSmall,
          t.titleLarge,
          t.titleMedium,
          t.titleSmall,
          t.bodyLarge,
          t.bodyMedium,
          t.bodySmall,
          t.labelLarge,
          t.labelMedium,
          t.labelSmall,
        ]) {
          expect(_width(style!, '111.111'), _width(style, '888.888'));
        }
      }
    });

    test('amounts, titles and the keypad are semibold', () {
      final t = AppTheme.light().textTheme;
      for (final style in [
        t.displaySmall,
        t.headlineSmall,
        t.titleLarge,
        t.titleMedium,
        t.titleSmall,
      ]) {
        expect(style?.fontWeight, FontWeight.w600);
      }
    });
  });
}
