import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_palettes.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The color themes side by side, each as a small preview of the Home in
/// the current mode (light or dark): its bar, its Balance and its income
/// and expense colors. Tapping one calls [onSelected].
class PalettePicker extends StatelessWidget {
  const new({required this.selected, required this.onSelected, super.key});

  final AppPalette selected;
  final ValueChanged<AppPalette> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          for (final palette in AppPalette.values)
            Expanded(
              child: _PaletteCard(
                key: ValueKey('palette-${palette.name}'),
                palette: palette,
                selected: palette == selected,
                onTap: () => onSelected(palette),
              ),
            ),
        ],
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const new({
    required this.palette,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = context.textTheme;
    final radius = BorderRadius.circular(context.tokens.radiusSmall + 4);
    final (name, hint) = switch (palette) {
      AppPalette.sumi => (l10n.paletteSumi, l10n.paletteSumiHint),
      AppPalette.ai => (l10n.paletteAi, l10n.paletteAiHint),
      AppPalette.fuji => (l10n.paletteFuji, l10n.paletteFujiHint),
      AppPalette.urushi => (l10n.paletteUrushi, l10n.paletteUrushiHint),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: '$name, $hint',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: _duration,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected ? colors.onSurface : colors.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: AnimatedScale(
                duration: _duration,
                curve: Curves.easeOutCubic,
                scale: selected ? 1 : 0.96,
                child: _Preview(
                  scheme: AppPalettes.of(palette, Theme.of(context).brightness),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A Home in miniature: the bar with the name, the Balance and the
/// income and expense rings.
class _Preview extends StatelessWidget {
  const new({required this.scheme});

  final PaletteScheme scheme;

  @override
  Widget build(BuildContext context) {
    final tokens = scheme.tokens;
    Widget ring(Color color) => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radiusSmall),
      child: ColoredBox(
        color: scheme.surface,
        child: SizedBox(
          height: 72,
          child: Column(
            children: [
              ColoredBox(
                color: tokens.bar,
                child: SizedBox(
                  height: 18,
                  child: Align(
                    alignment: const Alignment(-0.7, 0),
                    child: Container(
                      width: 24,
                      height: 3,
                      decoration: BoxDecoration(
                        color: tokens.mark,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              // The quiet bars of Sumi, set apart from the screen.
              if (tokens.bar == scheme.surface)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.2),
                ),
              const Spacer(),
              Container(
                width: 36,
                height: 10,
                decoration: BoxDecoration(
                  color: tokens.brand,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ring(tokens.expenseAccent),
                  ring(tokens.incomeAccent),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
