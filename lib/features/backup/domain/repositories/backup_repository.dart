import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';

/// Makes and restores backups. The files it returns are temporary, inside
/// the app: whoever asks for them saves them somewhere else.
abstract interface class BackupRepository {
  /// Path of a new backup of everything.
  Future<Result<String>> create();

  /// Path of a new file [name] with [content] as text.
  Future<Result<String>> writeText(String name, String content);

  /// Checks the file at [path], a temporary copy that it deletes, without
  /// touching the current data. Fails with a [BackupFailure] when it cannot
  /// be imported.
  Future<Result<Backup>> open(String path);

  /// Replaces all the current data with [backup], or nothing if it fails.
  /// The open queries keep the old data until [announceRestored].
  Future<Result<void>> restore(Backup backup);

  /// Makes the open queries read the restored data.
  void announceRestored();

  /// Deletes the temporary files.
  Future<void> clean();
}
