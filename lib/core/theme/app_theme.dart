import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_palettes.dart';
import 'package:saisho_kakeibo/core/theme/app_typography.dart';

/// Light and dark themes of each [AppPalette]. The device setting picks
/// light or dark by default, and Sumi is the default palette.
///
/// Every screen has the palette's background, its bars carry its bar
/// color and the accent (`AppTokens.brand`) marks the Balance and the
/// entry. Material's other roles come from the palette's seed.
abstract final class AppTheme {
  static ThemeData light([AppPalette palette = AppPalette.sumi]) =>
      of(palette, Brightness.light);

  static ThemeData dark([AppPalette palette = AppPalette.sumi]) =>
      of(palette, Brightness.dark);

  /// How long a palette or mode change blends one theme into the other:
  /// brief, so it feels smooth without slowing anything down.
  static const AnimationStyle animation = AnimationStyle(
    duration: Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  static ThemeData of(AppPalette palette, Brightness brightness) {
    final scheme = AppPalettes.of(palette, brightness);
    final tokens = scheme.tokens;
    // Menus, dialogs and drawers: shades of the palette's own background
    // toward its text, so a seed like Urushi's gold does not tint them.
    Color shade(double t) => Color.lerp(scheme.surface, scheme.onSurface, t)!;
    final light = brightness == Brightness.light;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: scheme.seed,
          brightness: brightness,
          dynamicSchemeVariant: scheme.variant,
        ).copyWith(
          surface: scheme.surface,
          onSurface: scheme.onSurface,
          onSurfaceVariant: scheme.onSurfaceVariant,
          surfaceContainerLowest: light
              ? Colors.white
              : Color.lerp(scheme.surface, Colors.black, 0.3),
          surfaceContainerLow: shade(0.03),
          surfaceContainer: shade(0.05),
          surfaceContainerHigh: shade(0.08),
          surfaceContainerHighest: shade(0.11),
          // The selected segment of a choice, in the brand's hue.
          secondaryContainer: Color.alphaBlend(
            tokens.brandLine.withValues(alpha: 0.16),
            scheme.surface,
          ),
          onSecondaryContainer: scheme.onSurface,
        );
    final base = ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      extensions: [tokens],
    );
    final textTheme = base.textTheme;
    final ink = IconThemeData(color: tokens.onBar);
    return base.copyWith(
      // A prefix icon no taller than its text: otherwise it makes the
      // field taller and the text, aligned to the top, sits above it.
      inputDecorationTheme: const InputDecorationThemeData(
        prefixIconConstraints: BoxConstraints(minWidth: 48, minHeight: 24),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.bar,
        foregroundColor: tokens.onBar,
        surfaceTintColor: Colors.transparent,
        iconTheme: ink,
        actionsIconTheme: ink,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: tokens.onBar),
        toolbarTextStyle: textTheme.bodyMedium?.copyWith(color: tokens.onBar),
      ),
      // The tabs under a bar, on the bar's color too.
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.onBar,
        unselectedLabelColor: tokens.onBar.withValues(alpha: 0.8),
        indicatorColor: tokens.onBar,
        dividerColor: Colors.transparent,
        labelStyle: textTheme.titleSmall,
        unselectedLabelStyle: textTheme.titleSmall,
      ),
    );
  }
}
