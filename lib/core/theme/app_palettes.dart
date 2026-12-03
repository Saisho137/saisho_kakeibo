import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_tokens.dart';

/// One version (light or dark) of an [AppPalette]: the background and
/// text that Material's [ColorScheme] takes, the seed of its other roles
/// (switches, dialogs, menus) and the app's own [tokens].
@immutable
class PaletteScheme {
  const new({
    required this.seed,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.tokens,
    this.variant = DynamicSchemeVariant.tonalSpot,
  });

  final Color seed;
  final DynamicSchemeVariant variant;

  /// The background of every screen.
  final Color surface;
  final Color onSurface;

  /// Secondary text.
  final Color onSurfaceVariant;
  final AppTokens tokens;
}

/// The app's color themes, named after traditional Japanese colors, as the
/// Kakeibo itself. Income stays green and expenses red in all of them, so
/// the accents live away from both: ink, indigo, wisteria and gold.
abstract final class AppPalettes {
  static PaletteScheme of(AppPalette palette, Brightness brightness) =>
      switch ((palette, brightness)) {
        (AppPalette.sumi, Brightness.light) => sumiLight,
        (AppPalette.sumi, Brightness.dark) => sumiDark,
        (AppPalette.ai, Brightness.light) => aiLight,
        (AppPalette.ai, Brightness.dark) => aiDark,
        (AppPalette.fuji, Brightness.light) => fujiLight,
        (AppPalette.fuji, Brightness.dark) => fujiDark,
        (AppPalette.urushi, Brightness.light) => urushiLight,
        (AppPalette.urushi, Brightness.dark) => urushiDark,
      };

  /// Sumi (ink): quiet bars of the background's own color and a black
  /// Balance; only the data has color.
  static const PaletteScheme sumiLight = PaletteScheme(
    seed: Color(0xFF1F1F1C),
    variant: DynamicSchemeVariant.monochrome,
    surface: Color(0xFFFAFAF8),
    onSurface: Color(0xFF1A1A18),
    onSurfaceVariant: Color(0xFF62615C),
    tokens: AppTokens(
      bar: Color(0xFFFAFAF8),
      onBar: Color(0xFF1A1A18),
      mark: Color(0xFF1A1A18),
      brand: Color(0xFF1F1F1C),
      onBrand: Color(0xFFFFFFFF),
      brandLine: Color(0xFF1F1F1C),
      income: Color(0xFF1B6B44),
      incomeAccent: Color(0xFF2E9963),
      expense: Color(0xFFA9332A),
      expenseAccent: Color(0xFFDE5244),
      transfer: Color(0xFF5E5D59),
      neutral: Color(0xFFE2E1DC),
    ),
  );

  static const PaletteScheme sumiDark = PaletteScheme(
    seed: Color(0xFF1F1F1C),
    variant: DynamicSchemeVariant.monochrome,
    surface: Color(0xFF0F0F0E),
    onSurface: Color(0xFFEDEDE9),
    onSurfaceVariant: Color(0xFFA3A29C),
    tokens: AppTokens(
      bar: Color(0xFF0F0F0E),
      onBar: Color(0xFFEDEDE9),
      mark: Color(0xFFEDEDE9),
      brand: Color(0xFFEDEDE9),
      onBrand: Color(0xFF141413),
      brandLine: Color(0xFFEDEDE9),
      income: Color(0xFF6AD39A),
      incomeAccent: Color(0xFF6AD39A),
      expense: Color(0xFFFF8B7E),
      expenseAccent: Color(0xFFFF8B7E),
      transfer: Color(0xFFA9A8A2),
      neutral: Color(0xFF2C2C29),
    ),
  );

  /// Ai (indigo): the indigo of Japanese dyeing on the bars and the
  /// Balance, over a neutral paper.
  static const PaletteScheme aiLight = PaletteScheme(
    seed: Color(0xFF263870),
    surface: Color(0xFFF5F4EF),
    onSurface: Color(0xFF191C27),
    onSurfaceVariant: Color(0xFF585C6A),
    tokens: AppTokens(
      bar: Color(0xFF263870),
      onBar: Color(0xFFFFFFFF),
      mark: Color(0xFFFFFFFF),
      brand: Color(0xFF263870),
      onBrand: Color(0xFFFFFFFF),
      brandLine: Color(0xFF263870),
      income: Color(0xFF156B49),
      incomeAccent: Color(0xFF2A9468),
      expense: Color(0xFFA73827),
      expenseAccent: Color(0xFFDE5640),
      transfer: Color(0xFF555A69),
      neutral: Color(0xFFD8D6CE),
    ),
  );

  static const PaletteScheme aiDark = PaletteScheme(
    seed: Color(0xFF263870),
    surface: Color(0xFF111320),
    onSurface: Color(0xFFE4E6EE),
    onSurfaceVariant: Color(0xFFA2A6B6),
    tokens: AppTokens(
      bar: Color(0xFF1A1E31),
      onBar: Color(0xFFE4E6F0),
      mark: Color(0xFFE4E6F0),
      brand: Color(0xFF9AAEF0),
      onBrand: Color(0xFF111633),
      brandLine: Color(0xFF9AAEF0),
      income: Color(0xFF62CFA0),
      incomeAccent: Color(0xFF62CFA0),
      expense: Color(0xFFFF8E7A),
      expenseAccent: Color(0xFFFF8E7A),
      transfer: Color(0xFFA5A9BA),
      neutral: Color(0xFF30354A),
    ),
  );

  /// Fuji (wisteria): a violet, the color of today's neobanks.
  static const PaletteScheme fujiLight = PaletteScheme(
    seed: Color(0xFF4C3B9E),
    surface: Color(0xFFF7F6FA),
    onSurface: Color(0xFF1B1828),
    onSurfaceVariant: Color(0xFF5E5A70),
    tokens: AppTokens(
      bar: Color(0xFF4C3B9E),
      onBar: Color(0xFFFFFFFF),
      mark: Color(0xFFFFFFFF),
      brand: Color(0xFF4C3B9E),
      onBrand: Color(0xFFFFFFFF),
      brandLine: Color(0xFF4C3B9E),
      income: Color(0xFF146B4B),
      incomeAccent: Color(0xFF22966A),
      expense: Color(0xFFA93333),
      expenseAccent: Color(0xFFDD5252),
      transfer: Color(0xFF5A566D),
      neutral: Color(0xFFDCD9E6),
    ),
  );

  static const PaletteScheme fujiDark = PaletteScheme(
    seed: Color(0xFF4C3B9E),
    surface: Color(0xFF131119),
    onSurface: Color(0xFFE8E5F0),
    onSurfaceVariant: Color(0xFFA7A2B8),
    tokens: AppTokens(
      bar: Color(0xFF1D1A2A),
      onBar: Color(0xFFE8E5F2),
      mark: Color(0xFFE8E5F2),
      brand: Color(0xFFB6A8F5),
      onBrand: Color(0xFF1D1440),
      brandLine: Color(0xFFB6A8F5),
      income: Color(0xFF66D1A2),
      incomeAccent: Color(0xFF66D1A2),
      expense: Color(0xFFFF8F87),
      expenseAccent: Color(0xFFFF8F87),
      transfer: Color(0xFFAAA6BC),
      neutral: Color(0xFF35304A),
    ),
  );

  /// Urushi (lacquer): black bars with a gold name, as makie; the gold
  /// carries dark ink.
  static const PaletteScheme urushiLight = PaletteScheme(
    seed: Color(0xFFDDA840),
    surface: Color(0xFFF8F6F1),
    onSurface: Color(0xFF1E1B18),
    onSurfaceVariant: Color(0xFF5F5950),
    tokens: AppTokens(
      bar: Color(0xFF1E1B18),
      onBar: Color(0xFFF3EBDD),
      mark: Color(0xFFE2B04E),
      brand: Color(0xFFDDA840),
      onBrand: Color(0xFF1E1B18),
      // The gold itself hardly stands out on the light background.
      brandLine: Color(0xFFA87A1F),
      income: Color(0xFF1C6A42),
      incomeAccent: Color(0xFF2C9460),
      expense: Color(0xFFA93427),
      expenseAccent: Color(0xFFD9503E),
      transfer: Color(0xFF5E584E),
      neutral: Color(0xFFDEDAD0),
    ),
  );

  static const PaletteScheme urushiDark = PaletteScheme(
    seed: Color(0xFFDDA840),
    surface: Color(0xFF121110),
    onSurface: Color(0xFFEEE6D8),
    onSurfaceVariant: Color(0xFFA89F92),
    tokens: AppTokens(
      bar: Color(0xFF1C1A17),
      onBar: Color(0xFFEEE6D8),
      mark: Color(0xFFE2B04E),
      brand: Color(0xFFE2B04E),
      onBrand: Color(0xFF1A1408),
      brandLine: Color(0xFFE2B04E),
      income: Color(0xFF72CF98),
      incomeAccent: Color(0xFF72CF98),
      expense: Color(0xFFFF8C78),
      expenseAccent: Color(0xFFFF8C78),
      transfer: Color(0xFFB3AA9C),
      neutral: Color(0xFF37332D),
    ),
  );
}
