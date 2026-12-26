import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/money/money_formatter.dart';
import 'package:saisho_kakeibo/core/money/percentages.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/widgets/catalog_icon_avatar.dart';
import 'package:saisho_kakeibo/core/widgets/money_text.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/accounts_x.dart';
import 'package:saisho_kakeibo/features/accounts/presentation/widgets/movement_tile.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/categories_x.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/home_cubit.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';
import 'package:saisho_kakeibo/features/periods/presentation/widgets/period_label.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The [period]'s movements by day, newest first, or, [byCategory], its
/// categories of one type by amount (RF-14). Pending movements are dimmed.
/// What the period carried over from before it opens it (RF-17): on its
/// first day, and atop the income (or the expenses, when negative) by
/// category.
class HistoryView extends StatefulWidget {
  const new({
    required this.period,
    required this.byCategory,
    this.categoryType,
    super.key,
  });

  final Period period;
  final bool byCategory;

  /// The type the view by category starts on; expenses otherwise.
  final MovementType? categoryType;

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  late MovementType _type = widget.categoryType ?? MovementType.expense;

  /// Days folded in the view by day.
  final Set<LocalDate> _collapsed = {};

  /// Categories unfolded in the view by category, and [_debtPayments].
  final Set<int> _expanded = {};

  /// Stands for the Debt payments line among the categories' ids.
  static const int _debtPayments = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<HomeCubit>().state;
    final period = widget.period;
    final currency = state.currency;
    if (currency == null) return const SizedBox.shrink();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            periodLabel(context, period),
            textAlign: TextAlign.center,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        if (widget.byCategory) ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: SegmentedButton<MovementType>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: MovementType.expense,
                  label: Text(l10n.homeExpenses),
                ),
                ButtonSegment(
                  value: MovementType.income,
                  label: Text(l10n.homeIncome),
                ),
                ButtonSegment(
                  value: MovementType.transfer,
                  label: Text(l10n.homeTransfers),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (values) =>
                  setState(() => _type = values.single),
            ),
          ),
          ..._categories(context, state, period, currency),
        ] else
          ..._days(context, state, period, currency),
      ],
    );
  }

  List<Widget> _days(
    BuildContext context,
    HomeState state,
    Period period,
    Currency currency,
  ) {
    final carry = _carryOver(state, period);
    final start = period.start;
    final days = [
      ...state.daysOf(period),
      if (carry != 0 && !state.daysOf(period).any((d) => d.$1 == start))
        (start, const <({Movement movement, int accountId})>[]),
    ];
    if (days.isEmpty) return [_empty(context)];
    return [
      for (final (day, entries) in days) ...[
        _DayHeader(
          key: ValueKey(day),
          day: day,
          count: entries.length + (carry != 0 && day == start ? 1 : 0),
          net:
              state.netOf(entries.map((e) => e.movement)) +
              (day == start ? carry : 0),
          currency: currency,
          collapsed: _collapsed.contains(day),
          onTap: () => setState(
            () => _collapsed.contains(day)
                ? _collapsed.remove(day)
                : _collapsed.add(day),
          ),
        ),
        if (!_collapsed.contains(day)) ...[
          for (final entry in entries) _tile(context, state, entry, currency),
          if (carry != 0 && day == start)
            _CarryOverTile(amount: carry, currency: currency, compact: true),
        ],
      ],
    ];
  }

  /// What [period] carried over, in the active currency's minor unit.
  int _carryOver(HomeState state, Period period) =>
      state.balanceOf(period)?.carryOver.minor ?? 0;

  List<Widget> _categories(
    BuildContext context,
    HomeState state,
    Period period,
    Currency currency,
  ) {
    final rows = state.categoriesOf(period, _type);
    final carry = _carryOver(state, period);
    final carried = switch (_type) {
      MovementType.income => carry > 0,
      MovementType.expense => carry < 0,
      _ => false,
    };
    if (rows.isEmpty && !carried) return [_empty(context)];
    final typeName = switch (_type) {
      MovementType.income => context.l10n.homeIncome,
      MovementType.transfer => context.l10n.homeTransfers,
      _ => context.l10n.homeExpenses,
    };
    final history = state.historyOf(period);
    final allTime = state.allTimeOf(_type);
    final percents = roundPercents([for (final row in rows) row.share]);
    return [
      if (carried) _CarryOverTile(amount: carry.abs(), currency: currency),
      for (final (index, (:category, :amount, share: _)) in rows.indexed)
        ..._group(
          context,
          state,
          category,
          [
            for (final entry in history)
              if (entry.movement.categoryId == category.id &&
                  entry.movement.type == _type)
                entry,
          ],
          currency,
          amount: amount,
          share: context.l10n.historyCategoryShare(
            '${percents[index]}%',
            typeName,
          ),
          allTime: allTime[category.id],
        ),
      if (_type == MovementType.expense)
        ..._debtPaymentLine(context, state, period, currency),
    ];
  }

  /// What the period's expenses paid to debts, which the categories above
  /// already hold: it adds nothing to them (RF-09).
  List<Widget> _debtPaymentLine(
    BuildContext context,
    HomeState state,
    Period period,
    Currency currency,
  ) {
    final payments = state.debtPaymentsOf(period);
    final category = state.categories?.byRole(CategoryRole.debtPayment);
    if (payments.isEmpty || category == null) return const [];
    return [
      const Divider(),
      ..._group(
        context,
        state,
        category,
        payments,
        currency,
        id: _debtPayments,
        amount: payments.fold(0, (sum, e) => sum + e.movement.amount),
        share: context.l10n.historyDebtPaymentsHint,
      ),
    ];
  }

  List<Widget> _group(
    BuildContext context,
    HomeState state,
    Category category,
    List<({Movement movement, int accountId})> entries,
    Currency currency, {
    required int amount,
    required String share,
    int? allTime,
    int? id,
  }) {
    final group = id ?? category.id;
    final expanded = _expanded.contains(group);
    return [
      _CategoryHeader(
        key: ValueKey(('category', group)),
        category: category,
        count: entries.length,
        share: share,
        amount: amount,
        currency: currency,
        expanded: expanded,
        onTap: () => setState(
          () => expanded ? _expanded.remove(group) : _expanded.add(group),
        ),
      ),
      if (expanded) ...[
        for (final entry in entries)
          _tile(context, state, entry, currency, group: group),
        if (allTime != null) _AllTimeLine(amount: allTime, currency: currency),
      ],
    ];
  }

  Widget _empty(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Text(context.l10n.historyEmpty, textAlign: TextAlign.center),
  );

  Widget _tile(
    BuildContext context,
    HomeState state,
    ({Movement movement, int accountId}) entry,
    Currency currency, {
    int? group,
  }) {
    final (:movement, :accountId) = entry;
    final accounts = state.accounts ?? const [];
    final selection = context.read<HistorySelectionCubit>();
    final selecting = context.select<HistorySelectionCubit, Movement?>(
      (cubit) => cubit.state.selected,
    );
    final payee = state.payeeOf(movement);
    final otherAccount = accounts.byId(
      movement.accountId == accountId
          ? movement.toAccountId
          : movement.accountId,
    );
    // Held down, it is selected for the bar's trash; while one is, a tap
    // selects instead of opening.
    void onLongPress() => selection.toggle(movement);
    void onTap() {
      if (selecting != null) return selection.toggle(movement);
      unawaited(
        context.push(switch (movement.type) {
          MovementType.income ||
          MovementType.expense => AppRoutes.editMovement(movement.id),
          MovementType.transfer => AppRoutes.editTransfer(movement.id),
          MovementType.adjustment => AppRoutes.accountDetail(accountId),
        }),
      );
    }

    return group != null
        ? _GroupedTile(
            key: ValueKey((group, movement.id)),
            movement: movement,
            details: movementDetails(
              context,
              movement: movement,
              accountId: accountId,
              payee: payee,
              otherAccount: otherAccount,
            ),
            amount: accountId == movement.accountId
                ? movement.amount
                : movement.toAmount ?? movement.amount,
            currency: currency,
            selected: selecting?.id == movement.id,
            onLongPress: onLongPress,
            onTap: onTap,
          )
        : MovementTile(
            key: ValueKey(movement.id),
            movement: movement,
            accountId: accountId,
            currency: currency,
            dot: true,
            category: state.categories?.byId(movement.categoryId),
            payee: payee,
            otherAccount: otherAccount,
            selected: selecting?.id == movement.id,
            onLongPress: onLongPress,
            onTap: onTap,
          );
  }
}

/// A day of the history: its full date, how many movements it has and
/// what it adds up to, green when positive and red when negative. Tapping
/// it folds or unfolds its movements.
class _DayHeader extends StatelessWidget {
  const new({
    required this.day,
    required this.count,
    required this.net,
    required this.currency,
    required this.collapsed,
    required this.onTap,
    super.key,
  });

  final LocalDate day;
  final int count;
  final int net;
  final Currency currency;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = context.textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date =
        (day.year == LocalDate.today().year
                ? DateFormat.MMMMd(locale)
                : DateFormat.yMMMMd(locale))
            .format(day.toDateTime());
    final amount = MoneyFormatter.format(
      Money(net, currency.code),
      currency.format,
    );
    return Semantics(
      button: true,
      expanded: !collapsed,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            // Its balance lines up with the amounts of the rows below.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  collapsed
                      ? Icons.expand_more_rounded
                      : Icons.expand_less_rounded,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          date,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _CountBadge(count),
                    ],
                  ),
                ),
                Semantics(
                  label: l10n.historyDayBalance(amount),
                  excludeSemantics: true,
                  child: MoneyText(
                    amount: amount,
                    code: currency.code,
                    style: textTheme.titleMedium?.copyWith(
                      color: net < 0 ? tokens.expense : tokens.income,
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

/// How many movements a day or a category has.
class _CountBadge extends StatelessWidget {
  const new(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: context.l10n.historyDayMovements(count),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.brand,
          borderRadius: BorderRadius.circular(tokens.radiusSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          child: Text(
            '$count',
            style: context.textTheme.labelMedium?.copyWith(
              color: tokens.onBrand,
            ),
          ),
        ),
      ),
    );
  }
}

/// A category of the history: its icon, how many movements it has, its
/// share and its total. Tapping it folds or unfolds its movements.
class _CategoryHeader extends StatelessWidget {
  const new({
    required this.category,
    required this.count,
    required this.share,
    required this.amount,
    required this.currency,
    required this.expanded,
    required this.onTap,
    super.key,
  });

  final Category category;
  final int count;
  final String share;
  final int amount;
  final Currency currency;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final muted = context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: muted,
              ),
              const SizedBox(width: AppSpacing.xs),
              CatalogIconAvatar(
                iconKey: category.iconKey,
                color: Color(category.color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            category.name,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _CountBadge(count),
                      ],
                    ),
                    Text(
                      share,
                      style: textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              MoneyText(
                amount: MoneyFormatter.format(
                  Money(amount, currency.code),
                  currency.format,
                ),
                code: currency.code,
                style: textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A movement inside its category, which it doesn't repeat: indented, in
/// one line, a dot of its type, its day, what tells it apart and its
/// amount under the category's total.
class _GroupedTile extends StatelessWidget {
  const new({
    required this.movement,
    required this.details,
    required this.amount,
    required this.currency,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final Movement movement;
  final List<String> details;
  final int amount;
  final Currency currency;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final tile = Material(
      color: selected
          ? context.tokens.brand.withValues(alpha: 0.3)
          : Colors.transparent,
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Padding(
              // Its dot falls under the category's icon.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl + AppSpacing.sm + AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  MovementDot(type: movement.type),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    DateFormat.MMMd(locale).format(movement.date.toDateTime()),
                    style: textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      details.join(' · '),
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  MoneyText(
                    amount: MoneyFormatter.format(
                      Money(amount, currency.code),
                      currency.format,
                    ),
                    code: currency.code,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return movement.isPending ? Opacity(opacity: 0.6, child: tile) : tile;
  }
}

/// What a category adds up to since the first movement, closing the ones
/// of the period.
class _AllTimeLine extends StatelessWidget {
  const new({required this.amount, required this.currency});

  final int amount;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      // Under the dots and the amounts of the movements.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl + AppSpacing.sm + AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(child: Text(context.l10n.historyAllTime, style: muted)),
          const SizedBox(width: AppSpacing.sm),
          MoneyText(
            amount: MoneyFormatter.format(
              Money(amount, currency.code),
              currency.format,
            ),
            code: currency.code,
            style: muted,
          ),
        ],
      ),
    );
  }
}

/// What the period carried over from before it (RF-17): a row of the
/// history that is no movement, so it opens nothing. [compact], it is a
/// row of the view by day, signed.
class _CarryOverTile extends StatelessWidget {
  const new({
    required this.amount,
    required this.currency,
    this.compact = false,
  });

  final int amount;
  final Currency currency;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = amount < 0 ? tokens.expense : tokens.income;
    final formatted = MoneyFormatter.format(
      Money(amount, currency.code),
      currency.format,
    );
    return ListTile(
      visualDensity: compact ? VisualDensity.compact : null,
      minLeadingWidth: compact ? 16 : null,
      leading: compact
          ? Icon(Icons.redo_rounded, size: 16, color: color)
          : SizedBox.square(
              dimension: 40,
              child: Icon(Icons.redo_rounded, size: 30, color: color),
            ),
      title: Text(context.l10n.historyCarryOver),
      trailing: MoneyText(
        amount: compact && amount > 0 ? '+$formatted' : formatted,
        code: currency.code,
        style: context.textTheme.titleSmall?.copyWith(
          color: compact ? context.colors.onSurface : null,
        ),
      ),
    );
  }
}
