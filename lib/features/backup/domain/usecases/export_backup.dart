import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';

/// Makes a backup of everything, saves it where the person chooses and
/// notes the day. `false` when they cancel.
class ExportBackup implements UseCase<Future<Result<bool>>, NoParams> {
  const new(this._backups, this._dialogs, this._settings);

  final BackupRepository _backups;
  final FileDialogs _dialogs;
  final SettingsRepository _settings;

  @override
  Future<Result<bool>> call(NoParams params) async {
    try {
      switch (await _backups.create()) {
        case Ok(:final value):
          final result = await _dialogs.save(value);
          if (result case Ok(value: true)) await _note();
          return result;
        case Err(:final failure):
          return Err(failure);
      }
    } finally {
      await _backups.clean();
    }
  }

  /// The file is already saved: failing to note its day is not a failure
  /// of the export.
  Future<void> _note() async {
    if (await _settings.getSettings() case Ok(value: final settings)) {
      await _settings.save(settings.copyWith(lastBackup: LocalDate.today()));
    }
  }
}
