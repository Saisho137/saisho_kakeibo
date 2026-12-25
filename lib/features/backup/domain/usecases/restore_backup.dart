import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';

/// Replaces all the data with a backup already checked. The app then has
/// to start over, to read it whole.
class RestoreBackup implements UseCase<Future<Result<void>>, Backup> {
  const new(this._backups);

  final BackupRepository _backups;

  @override
  Future<Result<void>> call(Backup backup) async {
    try {
      return await _backups.restore(backup);
    } finally {
      await _backups.clean();
    }
  }
}
