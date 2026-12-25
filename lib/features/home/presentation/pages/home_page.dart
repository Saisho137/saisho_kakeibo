import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/theme/app_typography.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/home_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/donut/donut_chart.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/history_panel.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/home_actions.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/navigation_menu.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/period_totals_view.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/quick_menu.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';
import 'package:saisho_kakeibo/features/periods/presentation/widgets/period_page_view.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/widgets/home_tutorial.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The Home: one period per page with its donut and totals, then the
/// Balance, which pulls the history up, and the entry buttons. ☰ opens
/// the quick menu and ⋮ the navigation.
class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeCubit>()..load()),
        BlocProvider(create: (_) => getIt<HistorySelectionCubit>()),
      ],
      child: const HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      HomeTutorial(builder: (context, keys) => _HomeScaffold(keys: keys));
}

class _HomeScaffold extends StatelessWidget {
  const new({required this.keys});

  final HomeTutorialKeys keys;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = context.select<HistorySelectionCubit, Movement?>(
      (cubit) => cubit.state.selected,
    );
    return BlocListener<HistorySelectionCubit, HistorySelectionState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.genericError))),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final currency = state.currency;
          final period = state.visiblePeriod;
          final balance = period == null ? null : state.balanceOf(period);
          final index = period == null ? 0 : state.periods.indexOf(period);
          return Scaffold(
            key: keys.scaffold,
            drawer: const QuickMenu(),
            endDrawer: NavigationMenu(itemKeys: keys.menuItems),
            // A movement held down in the history turns the bar into its
            // actions, as in Monefy.
            appBar: selected == null
                ? AppBar(
                    leading: Builder(
                      builder: (context) => IconButton(
                        tooltip: l10n.homeQuickMenuTooltip,
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    titleSpacing: 0,
                    title: _Title(filter: state.settings?.balanceFilter),
                    actions: [
                      Builder(
                        builder: (context) => IconButton(
                          key: keys.menu,
                          tooltip: l10n.homeNavigationTooltip,
                          icon: const Icon(Icons.more_vert_rounded),
                          onPressed: () => Scaffold.of(context).openEndDrawer(),
                        ),
                      ),
                    ],
                  )
                : AppBar(
                    leading: IconButton(
                      tooltip: l10n.historySelectionClear,
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: context.read<HistorySelectionCubit>().clear,
                    ),
                    actions: [_DeleteSelectedButton(movement: selected)],
                  ),
            body: switch (state.status) {
              HomeStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              HomeStatus.success when currency != null && balance != null =>
                Column(
                  children: [
                    Expanded(
                      child: HistoryPanel(
                        key: keys.history,
                        balanceKey: keys.balance,
                        balance: balance.balance,
                        currency: currency,
                        periods: state.periods,
                        index: index,
                        onPeriodChanged: context
                            .read<HomeCubit>()
                            .periodSelected,
                        // A new period type or cutoff day starts over on today.
                        pageBuilder: (context, openHistory) => PeriodPageView(
                          key: ValueKey((
                            state.settings?.periodType,
                            state.settings?.cutoffDay,
                          )),
                          stripKey: keys.period,
                          pagesKey: keys.chart,
                          periods: state.periods,
                          initialIndex: state.currentIndex,
                          index: index,
                          onPageChanged: context
                              .read<HomeCubit>()
                              .periodSelected,
                          itemBuilder: (context, period) => _PeriodPage(
                            period: period,
                            state: state,
                            currency: currency,
                            openHistory: openHistory,
                          ),
                        ),
                      ),
                    ),
                    HomeActions(key: keys.movements),
                  ],
                ),
              _ => Center(child: Text(l10n.genericError)),
            },
          );
        },
      ),
    );
  }
}

/// The app's name in its script and, under it, what the quick menu's
/// filter keeps (RF-17).
class _Title extends StatelessWidget {
  const new({required this.filter});

  /// `null` while the settings load.
  final BalanceFilter? filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.appTitle,
          style: TextStyle(
            fontFamily: AppTypography.wordmarkFamily,
            // Its only weight: the bar's would thicken it artificially.
            fontWeight: FontWeight.w400,
            fontSize: 24,
            height: 1.2,
            color: tokens.mark,
          ),
        ),
        if (filter case final kept?)
          Text(switch (kept) {
            BalanceFilter.both => l10n.homeFilterAll,
            BalanceFilter.cash => l10n.homeFilterCash,
            BalanceFilter.bank => l10n.homeFilterBank,
          }, style: context.textTheme.bodySmall?.copyWith(color: tokens.onBar)),
      ],
    );
  }
}

/// Deletes the movement held down in the history, once confirmed.
class _DeleteSelectedButton extends StatelessWidget {
  const new({required this.movement});

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, message) = switch (movement.type) {
      MovementType.adjustment => (
        l10n.movementDeleteAdjustmentTitle,
        l10n.movementDeleteAdjustmentMessage,
      ),
      MovementType.transfer => (
        l10n.transferDeleteTitle,
        l10n.movementDeleteMessage,
      ),
      _ => (l10n.movementDeleteTitle, l10n.movementDeleteMessage),
    };
    return IconButton(
      tooltip: l10n.movementDeleteTooltip,
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: () async {
        final selection = context.read<HistorySelectionCubit>();
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.actionCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.actionDelete),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await selection.deleteSelected();
      },
    );
  }
}

class _PeriodPage extends StatelessWidget {
  const new({
    required this.period,
    required this.state,
    required this.currency,
    required this.openHistory,
  });

  final Period period;
  final HomeState state;
  final Currency currency;
  final OpenHistory openHistory;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: DonutChart(
        data: state.donutOf(period),
        center: PeriodTotalsView(
          totals: state.totalsOf(period),
          currency: currency,
          onTap: (type) => openHistory(categoryType: type),
        ),
        // A debt's section starts its payment ("Pay", RF-09).
        onCategoryTap: (section) => context.push(
          AppRoutes.newMovement(
            MovementType.expense,
            categoryId: section.category.id,
            debtId: section.debt?.id,
          ),
        ),
      ),
    );
  }
}
