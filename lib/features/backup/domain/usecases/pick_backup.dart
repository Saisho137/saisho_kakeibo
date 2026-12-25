import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';

/// Lets the person choose a backup and checks it, without importing it
/// yet. `null` when they cancel.
class PickBackup implements UseCase<Future<Result<Backup?>>, NoParams> {
  const new(this._backups, this._dialogs);

  final BackupRepository _backups;
  final FileDialogs _dialogs;

  @override
  Future<Result<Backup?>> call(NoParams params) async {
    switch (await _dialogs.pick()) {
      case Ok(value: final path?):
        return await _backups.open(path);
      case Ok():
        return const Ok(null);
      case Err(:final failure):
        return Err(failure);
    }
  }
}
