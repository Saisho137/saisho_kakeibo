import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';

/// What `manifest.json` says of a backup.
@immutable
final class BackupManifest {
  const new({
    required this.appVersion,
    required this.schemaVersion,
    required this.createdAt,
  });

  final String appVersion;
  final int schemaVersion;
  final DateTime createdAt;
}

/// The file of a backup: a zip with the SQLite database and a manifest.
abstract final class BackupArchive {
  static const String _app = 'saisho_kakeibo';
  static const int _format = 1;
  static const String _manifestName = 'manifest.json';
  static const String _databaseName = 'kakeibo.sqlite';

  /// Far above years of movements; a file beyond it is not opened.
  static const int maxBytes = 200 * 1024 * 1024;

  static final List<int> _sqliteHeader = ascii.encode('SQLite format 3\u0000');

  /// Where a SQLite file keeps its `user_version`, drift's schema version.
  static const int _userVersionOffset = 60;

  /// [write] in another isolate. The closure lives here, apart from the
  /// caller, whose open database cannot travel with it.
  static Future<void> writeInBackground({
    required String database,
    required String target,
    required BackupManifest manifest,
  }) => Isolate.run(
    () => write(database: database, target: target, manifest: manifest),
  );

  /// [read] in another isolate.
  static Future<BackupManifest> readInBackground({
    required String source,
    required String target,
    required int schemaVersion,
  }) => Isolate.run(
    () => read(source: source, target: target, schemaVersion: schemaVersion),
  );

  /// Zips the database at [database] into [target].
  static void write({
    required String database,
    required String target,
    required BackupManifest manifest,
  }) {
    final json = jsonEncode({
      'app': _app,
      'format': _format,
      'appVersion': manifest.appVersion,
      'schemaVersion': manifest.schemaVersion,
      'createdAt': manifest.createdAt.toUtc().toIso8601String(),
    });
    final archive = Archive()
      ..add(ArchiveFile.bytes(_manifestName, utf8.encode(json)))
      ..add(ArchiveFile.bytes(_databaseName, File(database).readAsBytesSync()));
    File(target).writeAsBytesSync(ZipEncoder().encodeBytes(archive));
  }

  /// Extracts the database of the backup at [source] into [target].
  ///
  /// Throws a [BackupFailure] when it is not a backup, or it comes from a
  /// schema later than [schemaVersion].
  static BackupManifest read({
    required String source,
    required String target,
    required int schemaVersion,
  }) {
    final file = File(source);
    if (file.lengthSync() > maxBytes) throw _notABackup;
    final (manifest, database) = _contents(file.readAsBytesSync());
    // The database says its own version; the manifest is only for reading.
    final version = ByteData.sublistView(database)
        .getUint32(_userVersionOffset);
    if (version > schemaVersion) {
      throw const BackupFailure(BackupProblem.newerVersion);
    }
    if (version < 1) throw _notABackup;
    File(target).writeAsBytesSync(database);
    return manifest;
  }

  static const BackupFailure _notABackup = BackupFailure(
    BackupProblem.notABackup,
  );

  static (BackupManifest, Uint8List) _contents(Uint8List bytes) {
    try {
      final archive = ZipDecoder().decodeBytes(bytes);
      final json = _file(archive, _manifestName);
      final database = _file(archive, _databaseName);
      if (json == null || database == null) throw _notABackup;
      if (jsonDecode(utf8.decode(json)) case {
        'app': _app,
        'format': final int format,
        'appVersion': final String appVersion,
        'schemaVersion': final int schemaVersion,
        'createdAt': final String createdAt,
      }) {
        if (format > _format) {
          throw const BackupFailure(BackupProblem.newerVersion);
        }
        if (!_isSqlite(database)) {
          throw const BackupFailure(BackupProblem.damaged);
        }
        return (
          BackupManifest(
            appVersion: appVersion,
            schemaVersion: schemaVersion,
            createdAt: DateTime.parse(createdAt).toLocal(),
          ),
          database,
        );
      }
      throw _notABackup;
    } on BackupFailure {
      rethrow;
    } on Object {
      // Whatever a foreign file breaks while it is read, errors included.
      throw _notABackup;
    }
  }

  static Uint8List? _file(Archive archive, String name) {
    final file = archive.findFile(name);
    if (file == null || file.size > maxBytes) return null;
    return file.readBytes();
  }

  static bool _isSqlite(Uint8List bytes) {
    // A SQLite file starts with a header of 100 bytes.
    if (bytes.length < 100) return false;
    for (var i = 0; i < _sqliteHeader.length; i++) {
      if (bytes[i] != _sqliteHeader[i]) return false;
    }
    return true;
  }
}
