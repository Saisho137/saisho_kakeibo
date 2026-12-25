import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/home_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/history_panel.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/cubit/tutorial_cubit.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/widgets/tutorial_overlay.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The parts of the Home the tutorial points at or moves.
class HomeTutorialKeys {
  final GlobalKey<ScaffoldState> scaffold = GlobalKey();
  final GlobalKey<HistoryPanelState> history = GlobalKey();
  final GlobalKey movements = GlobalKey();
  final GlobalKey chart = GlobalKey();
  final GlobalKey period = GlobalKey();
  final GlobalKey balance = GlobalKey();
  final GlobalKey menu = GlobalKey();

  /// Items of the ⋮ menu, by route.
  final Map<String, GlobalKey> menuItems = {
    AppRoutes.accounts: GlobalKey(),
    AppRoutes.debts: GlobalKey(),
    AppRoutes.recurring: GlobalKey(),
  };

  /// What [step] points at; the first and last steps point at nothing.
  GlobalKey? targetOf(TutorialStep step) => switch (step) {
    .welcome || .done => null,
    .movements => movements,
    .chart => chart,
    .period => period,
    .balance => balance,
    .history => history,
    .menu => menu,
    .accounts => menuItems[AppRoutes.accounts],
    .debts => menuItems[AppRoutes.debts],
    .recurring => menuItems[AppRoutes.recurring],
  };
}

/// Shows the tutorial over the Home that [builder] builds, for as long as
/// the settings say it is unseen: the first time the app opens, or when
/// Settings asks for it again.
///
/// It only opens and closes parts of the Home. It never records anything,
/// so repeating it is safe with real data.
class HomeTutorial extends StatefulWidget {
  const new({required this.builder, super.key});

  final Widget Function(BuildContext context, HomeTutorialKeys keys) builder;

  @override
  State<HomeTutorial> createState() => _HomeTutorialState();
}

class _HomeTutorialState extends State<HomeTutorial> {
  final HomeTutorialKeys _keys = HomeTutorialKeys();
  final TutorialCubit _tutorial = TutorialCubit();

  /// It was closed, but the settings do not say so yet.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startIfUnseen());
  }

  @override
  void dispose() {
    unawaited(_tutorial.close());
    super.dispose();
  }

  void _startIfUnseen() {
    if (!mounted) return;
    final settings = context.read<SettingsCubit>().state;
    if (settings.status != SettingsStatus.ready) return;
    if (settings.settings.tutorialSeen) {
      _saving = false;
      return;
    }
    final home = context.read<HomeCubit>().state;
    if (_saving ||
        _tutorial.state != null ||
        home.status != HomeStatus.success) {
      return;
    }
    _tutorial.start();
  }

  /// Leaves the Home as the step needs it.
  void _stepChanged(BuildContext context, TutorialStep? step) {
    final place = step?.place ?? TutorialPlace.home;
    final history = _keys.history.currentState;
    if (place == TutorialPlace.history) {
      history?.open();
    } else {
      history?.close();
    }
    final scaffold = _keys.scaffold.currentState;
    if (place == TutorialPlace.menu) {
      scaffold?.openEndDrawer();
    } else {
      scaffold?.closeEndDrawer();
    }
    if (step != null) return;
    _saving = true;
    unawaited(
      context.read<SettingsCubit>().update(
        (s) => s.copyWith(tutorialSeen: true),
      ),
    );
  }

  void _skip() {
    _tutorial.finish();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.tutorialSkipped)));
  }

  void _record() {
    _tutorial.finish();
    unawaited(context.push(AppRoutes.newMovement(MovementType.expense)));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsCubit, SettingsState>(
          listener: (_, _) => _startIfUnseen(),
        ),
        BlocListener<HomeCubit, HomeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (_, _) => _startIfUnseen(),
        ),
        BlocListener<TutorialCubit, TutorialStep?>(
          bloc: _tutorial,
          listener: _stepChanged,
        ),
      ],
      child: BlocBuilder<TutorialCubit, TutorialStep?>(
        bloc: _tutorial,
        builder: (context, step) => Stack(
          children: [
            // Out of reach of a keyboard while the tutorial covers it.
            ExcludeFocus(
              excluding: step != null,
              child: widget.builder(context, _keys),
            ),
            if (step != null)
              Positioned.fill(
                child: TutorialOverlay(
                  step: step,
                  target: _keys.targetOf(step),
                  onNext: _tutorial.next,
                  onBack: step == TutorialStep.welcome ? _skip : _tutorial.back,
                  onSkip: _skip,
                  onRecord: _record,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
