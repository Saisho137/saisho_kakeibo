import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/theme/app_tokens.dart';
import 'package:saisho_kakeibo/core/widgets/catalog_icon_avatar.dart';
import 'package:saisho_kakeibo/core/widgets/section_header.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/category_grid_cubit.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The categories of the quick entry, inside its form in the keypad's
/// place (RF-01): a search of categories, payees and debts (RF-08, RF-09),
/// then Debt payment across the whole row, the categories as outlined
/// tiles in their manual order, and a last tile that adds one.
class EntryCategoryGrid extends StatelessWidget {
  const new({
    required this.selectedId,
    required this.onCategory,
    required this.onPayee,
    required this.onDebt,
    required this.onDebtPayment,
    required this.onAdd,
    this.payingDebt = false,
    this.notice,
    super.key,
  });

  /// The form's category, outlined stronger.
  final int? selectedId;
  final ValueChanged<int> onCategory;
  final ValueChanged<int> onPayee;
  final ValueChanged<int> onDebt;

  /// The tile that records the payment of a debt (RF-09).
  final VoidCallback onDebtPayment;

  /// Picks only the category a debt's payment is for: no debts, payees nor
  /// loans.
  final bool payingDebt;
  final VoidCallback onAdd;

  /// Shown above the grid, such as "Choose a category to save".
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<CategoryGridCubit>().state;
    if (state.status != CategoryGridStatus.success) {
      return Center(
        child: state.status == CategoryGridStatus.failure
            ? Text(l10n.genericError)
            : const CircularProgressIndicator(),
      );
    }
    final categories = payingDebt
        ? state.visiblePaidCategories
        : state.visibleCategories;
    final payees = payingDebt ? const <Payee>[] : state.visiblePayees;
    final debts = payingDebt ? const <Debt>[] : state.visibleDebts;
    final debtPayment = payingDebt ? null : state.visibleDebtPayment;
    final notice = this.notice;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: TextField(
              onChanged: context.read<CategoryGridCubit>().queryChanged,
              decoration: InputDecoration(
                hintText: l10n.entrySearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
        ),
        if (notice != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(
                notice,
                textAlign: TextAlign.center,
                style: context.textTheme.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
        if (state.paymentCategory case final category?
            when debts.isNotEmpty) ...[
          SliverToBoxAdapter(child: SectionHeader(l10n.debtsTitle)),
          SliverList.list(
            children: [
              for (final debt in debts)
                ListTile(
                  leading: CatalogIconAvatar(
                    iconKey: debt.iconKey,
                    color: Color(debt.color),
                  ),
                  title: Text(debt.name),
                  subtitle: Text(category.name),
                  onTap: () => onDebt(debt.id),
                ),
            ],
          ),
        ],
        if (payees.isNotEmpty) ...[
          SliverToBoxAdapter(child: SectionHeader(l10n.entryEntities)),
          SliverList.list(
            children: [
              for (final payee in payees)
                ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(payee.name),
                  onTap: () => onPayee(payee.id),
                ),
            ],
          ),
        ],
        if (categories.isEmpty &&
            payees.isEmpty &&
            debts.isEmpty &&
            debtPayment == null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(l10n.entryNoMatches, textAlign: TextAlign.center),
            ),
          ),
        if (debtPayment != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: _DebtPaymentTile(
                category: debtPayment,
                onTap: onDebtPayment,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          sliver: SliverGrid(
            gridDelegate: _Tile.delegate(context),
            delegate: SliverChildListDelegate([
              for (final category in categories)
                _Tile(
                  key: ValueKey(category.id),
                  label: category.name,
                  color: Color(category.color),
                  selected: category.id == selectedId,
                  icon: CatalogIconAvatar(
                    iconKey: category.iconKey,
                    color: Color(category.color),
                    radius: _Tile.iconRadius,
                  ),
                  onTap: () => onCategory(category.id),
                ),
              if (state.query.trim().isEmpty)
                _Tile(
                  label: l10n.entryAddCategory,
                  color: context.colors.onSurfaceVariant,
                  icon: Icon(
                    Icons.add_circle_outline_rounded,
                    size: _Tile.iconRadius * 1.5,
                    color: context.colors.onSurfaceVariant,
                  ),
                  onTap: onAdd,
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

/// Debt payment, first and as wide as the grid: not one more category but
/// the way to pay a debt, whose payment then asks for its category.
class _DebtPaymentTile extends StatelessWidget {
  const new({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      child: Material(
        color: tokens.brand.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSmall),
          side: BorderSide(color: tokens.brandLine, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                CatalogIconAvatar(
                  iconKey: category.iconKey,
                  color: Color(category.color),
                  radius: _Tile.iconRadius,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.name, style: context.textTheme.titleSmall),
                      Text(
                        context.l10n.entryDebtPaymentHint,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A category as an outlined tile: its line icon over its name in its
/// color. The form's category is outlined stronger and tinted.
class _Tile extends StatelessWidget {
  const new({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback onTap;
  final bool selected;

  static const double iconRadius = 22;

  /// Three tiles a row, two with large text, each as tall as its icon and
  /// two lines of its name at the current text size (accessibility).
  static SliverGridDelegate delegate(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final style = context.textTheme.bodySmall;
    final fontSize = style?.fontSize ?? 12;
    final line = scaler.scale(fontSize) * (style?.height ?? 1.4);
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: scaler.scale(fontSize) > fontSize * 1.3 ? 2 : 3,
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisExtent: iconRadius * 2 + AppSpacing.sm * 3 + line * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final surface = context.colors.surface;
    final radius = BorderRadius.circular(tokens.radiusSmall);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected
            ? tokens.brand.withValues(alpha: 0.18)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? tokens.brandLine
                : tokens.brandLine.withValues(alpha: 0.6),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppTokens.readable(
                      color,
                      on: surface,
                      min: AppTokens.minTextContrast,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
