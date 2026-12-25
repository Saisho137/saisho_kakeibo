part of 'backup_cubit.dart';

@immutable
sealed class BackupState {
  const new();
}

final class BackupIdle extends BackupState {
  const new();
}

final class BackupWorking extends BackupState {
  const new();
}

/// A file was saved where the person chose.
final class BackupSaved extends BackupState {
  const new();
}

/// [backup] can be imported, if the person confirms it.
final class BackupPicked extends BackupState {
  const new(this.backup);

  final Backup backup;

  @override
  bool operator ==(Object other) =>
      other is BackupPicked && other.backup == backup;

  @override
  int get hashCode => backup.hashCode;
}

final class BackupRestored extends BackupState {
  const new();
}

final class BackupFailed extends BackupState {
  const new(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) =>
      other is BackupFailed && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;
}
