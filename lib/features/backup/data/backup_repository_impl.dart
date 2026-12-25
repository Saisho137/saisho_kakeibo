import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:saisho_kakeibo/core/config/app_info.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/database/database_transfer.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/backup/data/backup_archive.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  const new({
    required this._db,
    required this._appInfo,
    required this._temporaryDirectory,
    this._now = DateTime.now,
  });

  final AppDatabase _db;
  final AppInfo _appInfo;
  final Future<Directory> Function() _temporaryDirectory;
  final DateTime Function() _now;

  /// Everything goes in a folder of its own, emptied before each use.
  Future<Directory> _folder() async =>
      Directory('${(await _temporaryDirectory()).path}/backup');

  Future<String> _emptyFolder() async {
    await clean();
    return (await (await _folder()).create(recursive: true)).path;
  }

  @override
  Future<Result<String>> create() => _guard(() async {
    final folder = await _emptyFolder();
    final now = _now();
    final database = '$folder/snapshot.sqlite';
    final target = '$folder/kakeibo-backup-${_stamp(now)}.zip';
    final manifest = BackupManifest(
      appVersion: _appInfo.version,
      schemaVersion: _db.schemaVersion,
      createdAt: now,
    );
    await _db.copyTo(database);
    await BackupArchive.writeInBackground(
      database: database,
      target: target,
      manifest: manifest,
    );
    return target;
  });

  @override
  Future<Result<String>> writeText(String name, String content) =>
      _guard(() async {
        final file = File('${await _emptyFolder()}/$name');
        await file.writeAsString(content);
        return file.path;
      });

  @override
  Future<Result<Backup>> open(String path) => _guard(() async {
    final target = '${await _emptyFolder()}/restore.sqlite';
    final schemaVersion = _db.schemaVersion;
    final BackupManifest manifest;
    try {
      manifest = await BackupArchive.readInBackground(
        source: path,
        target: target,
        schemaVersion: schemaVersion,
      );
    } finally {
      await File(path).delete();
    }
    // Opening it migrates it.
    final backup = AppDatabase(NativeDatabase.createInBackground(File(target)));
    try {
      await backup.verify();
      // The copy was made before its own day could be noted.
      await backup
          .update(backup.settingsTable)
          .write(
            SettingsTableCompanion(
              lastBackup: Value(
                LocalDate.fromDateTime(manifest.createdAt.toLocal()),
              ),
            ),
          );
      return Backup(
        path: target,
        createdAt: manifest.createdAt,
        movements: (await backup.movementDao.getAll()).length,
        accounts: (await backup.select(backup.accounts).get()).length,
      );
    } on Object catch (e) {
      // SQLite errors, rows that cannot be read or a schema that is not
      // what its version says.
      throw BackupFailure(BackupProblem.damaged, e.toString());
    } finally {
      await backup.close();
    }
  });

  @override
  Future<Result<void>> restore(Backup backup) =>
      _guard(() => _db.replaceWith(backup.path));

  @override
  void announceRestored() => _db.notifyReplaced();

  @override
  Future<void> clean() async {
    final folder = await _folder();
    if (folder.existsSync()) await folder.delete(recursive: true);
  }

  /// `2026-12-24-2105`: sorts by date and is valid in any file system.
  static String _stamp(DateTime at) => at
      .toIso8601String()
      .substring(0, 16)
      .replaceFirst('T', '-')
      .replaceFirst(':', '');

  static Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on BackupFailure catch (failure) {
      return Err(failure);
    } on Object catch (e) {
      // Errors too: Settings waits for an answer.
      return Err(UnexpectedFailure(e.toString()));
    }
  }
}
