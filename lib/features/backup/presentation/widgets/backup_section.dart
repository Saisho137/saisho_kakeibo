import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:saisho_kakeibo/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// Settings → Backup: exports everything to a file, imports it back and
/// exports the movements for a spreadsheet. It says when the last backup was
/// made and can remind it every month. [onRestored] runs once the
/// data was replaced.
class BackupSection extends StatelessWidget {
  const new({required this.onRestored, super.key});

  final VoidCallback onRestored;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BackupCubit>();
    final settings = context.select<SettingsCubit, AppSettings>(
      (cubit) => cubit.state.settings,
    );
    return BlocConsumer<BackupCubit, BackupState>(
      listener: _stateChanged,
      builder: (context, state) {
        final enabled = state is! BackupWorking;
        return Column(
          children: [
            ListTile(
              enabled: enabled,
              leading: const Icon(Icons.upload_file_outlined),
              title: Text(l10n.backupExport),
              subtitle: Text(
                '${_last(context, settings.lastBackup)}\n'
                '${l10n.backupExportHint}',
              ),
              onTap: cubit.export,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(l10n.backupReminder),
              subtitle: Text(
                settings.notificationsEnabled
                    ? l10n.backupReminderHint
                    : l10n.backupReminderOff,
              ),
              value: settings.backupReminder && settings.notificationsEnabled,
              onChanged: settings.notificationsEnabled
                  ? (enabled) => context.read<SettingsCubit>().update(
                      (s) => s.copyWith(backupReminder: enabled),
                    )
                  : null,
            ),
            ListTile(
              enabled: enabled,
              leading: const Icon(Icons.settings_backup_restore_rounded),
              title: Text(l10n.backupImport),
              subtitle: Text(l10n.backupImportHint),
              onTap: cubit.pick,
            ),
            ListTile(
              enabled: enabled,
              leading: const Icon(Icons.table_chart_outlined),
              title: Text(l10n.backupExportCsv),
              subtitle: Text(l10n.backupExportCsvHint),
              onTap: cubit.exportCsv,
            ),
            if (!enabled) const LinearProgressIndicator(),
          ],
        );
      },
    );
  }

  static String _last(BuildContext context, LocalDate? day) {
    if (day == null) return context.l10n.backupNever;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return context.l10n.backupLast(
      DateFormat.yMMMd(locale).format(day.toDateTime()),
    );
  }

  Future<void> _stateChanged(BuildContext context, BackupState state) async {
    final l10n = context.l10n;
    void show(String message) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    switch (state) {
      case BackupIdle() || BackupWorking():
        break;
      case BackupSaved():
        show(l10n.backupSaved);
      case BackupRestored():
        onRestored();
      case BackupFailed(:final failure):
        show(switch (failure) {
          BackupFailure(problem: .notABackup) => l10n.backupNotABackup,
          BackupFailure(problem: .newerVersion) => l10n.backupNewerVersion,
          BackupFailure(problem: .damaged) => l10n.backupDamaged,
          _ => l10n.genericError,
        });
      case BackupPicked(:final backup):
        final cubit = context.read<BackupCubit>();
        if (await _confirm(context, backup)) await cubit.restore(backup);
    }
  }

  static Future<bool> _confirm(BuildContext context, Backup backup) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).add_jm().format(backup.createdAt);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.backupReplaceTitle),
            content: Text(
              '${l10n.backupReplaceDate(date)}\n'
              '${l10n.backupReplaceMovements(backup.movements)}, '
              '${l10n.backupReplaceAccounts(backup.accounts)}\n\n'
              '${l10n.backupReplaceMessage}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.actionCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                child: Text(l10n.backupReplaceAction),
              ),
            ],
          ),
        ) ??
        false;
  }
}
