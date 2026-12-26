import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saisho_kakeibo/core/config/app_info.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/features/backup/data/backup_repository_impl.dart';
import 'package:saisho_kakeibo/features/backup/data/system_file_dialogs.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_movements_csv.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/pick_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/restore_backup.dart';
import 'package:saisho_kakeibo/features/backup/presentation/cubit/backup_cubit.dart';

/// Registers the feature's dependencies, from data source to cubit.
void registerBackupDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<BackupRepository>(
      () => BackupRepositoryImpl(
        db: getIt<AppDatabase>(),
        appInfo: getIt<AppInfo>(),
        temporaryDirectory: getTemporaryDirectory,
      ),
    )
    ..registerLazySingleton<FileDialogs>(() => const SystemFileDialogs())
    ..registerFactory(() => ExportBackup(getIt(), getIt(), getIt()))
    ..registerFactory(() => PickBackup(getIt(), getIt()))
    ..registerFactory(() => RestoreBackup(getIt()))
    ..registerFactory(
      () => ExportMovementsCsv(
        movements: getIt(),
        accounts: getIt(),
        categories: getIt(),
        debts: getIt(),
        currencies: getIt(),
        settings: getIt(),
        backups: getIt(),
        dialogs: getIt(),
      ),
    )
    ..registerFactory(
      () => BackupCubit(
        exportBackup: getIt(),
        exportCsv: getIt(),
        pickBackup: getIt(),
        restoreBackup: getIt(),
      ),
    );
}
