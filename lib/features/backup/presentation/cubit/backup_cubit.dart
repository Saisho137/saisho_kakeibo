import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_movements_csv.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/pick_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/restore_backup.dart';

part 'backup_state.dart';

/// Exports and imports from Settings, one thing at a time.
class BackupCubit extends Cubit<BackupState> {
  new({
    required this._exportBackup,
    required this._exportCsv,
    required this._pickBackup,
    required this._restoreBackup,
  }) : super(const BackupIdle());

  final ExportBackup _exportBackup;
  final ExportMovementsCsv _exportCsv;
  final PickBackup _pickBackup;
  final RestoreBackup _restoreBackup;

  Future<void> export() => _run(() => _exportBackup(const NoParams()), _saved);

  Future<void> exportCsv() => _run(() => _exportCsv(const NoParams()), _saved);

  /// Chooses a backup, which waits in [BackupPicked] for a confirmation.
  Future<void> pick() => _run(
    () => _pickBackup(const NoParams()),
    (backup) => backup == null ? const BackupIdle() : BackupPicked(backup),
  );

  Future<void> restore(Backup backup) =>
      _run(() => _restoreBackup(backup), (_) => const BackupRestored());

  static BackupState _saved(bool saved) =>
      saved ? const BackupSaved() : const BackupIdle();

  Future<void> _run<T>(
    Future<Result<T>> Function() action,
    BackupState Function(T value) next,
  ) async {
    if (state is BackupWorking) return;
    emit(const BackupWorking());
    final result = await action();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => next(value),
      Err(:final failure) => BackupFailed(failure),
    });
  }
}
