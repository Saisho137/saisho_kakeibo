import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/app/router/app_router.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/theme/app_theme.dart';
import 'package:saisho_kakeibo/core/theme/app_theme_mode_x.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/reminders/presentation/reminder_sync.dart';
import 'package:saisho_kakeibo/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

class App extends StatefulWidget {
  const new({super.key});

  /// Starts the app over on its Home, after its data was replaced: nothing
  /// on screen may mix the old data with the new. Then it shows [message].
  static Future<void> restart(BuildContext context, {String? message}) =>
      context.findAncestorStateOfType<_AppState>()!._restart(message);

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  GoRouter _router = createAppRouter();
  GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey();

  /// Between two runs of the app: nothing of it is mounted.
  bool _restarting = false;

  @override
  void initState() {
    super.initState();
    getIt<ReminderSync>().start();
  }

  Future<void> _restart(String? message) async {
    final old = _router;
    setState(() => _restarting = true);
    await WidgetsBinding.instance.endOfFrame;
    old.dispose();
    await getIt<ReminderSync>().dispose();
    // drift forgets the last rows of a query shortly after nobody listens.
    await Future<void>.delayed(Duration.zero);
    getIt<BackupRepository>().announceRestored();
    if (!mounted) return;
    getIt<ReminderSync>().start();
    setState(() {
      _router = createAppRouter();
      _messenger = GlobalKey();
      _restarting = false;
    });
    if (message == null) return;
    await WidgetsBinding.instance.endOfFrame;
    _messenger.currentState?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    unawaited(getIt<ReminderSync>().dispose());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_restarting) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) => getIt<SettingsCubit>()..load(),
      child:
          BlocSelector<SettingsCubit, SettingsState, (ThemeMode, AppPalette)>(
            selector: (state) =>
                (state.settings.themeMode.themeMode, state.settings.palette),
            builder: (context, theme) => MaterialApp.router(
              onGenerateTitle: (context) => context.l10n.appTitle,
              theme: AppTheme.light(theme.$2),
              darkTheme: AppTheme.dark(theme.$2),
              themeMode: theme.$1,
              // A palette or mode change blends in instead of snapping.
              themeAnimationStyle: AppTheme.animation,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              scaffoldMessengerKey: _messenger,
              routerConfig: _router,
            ),
          ),
    );
  }
}
