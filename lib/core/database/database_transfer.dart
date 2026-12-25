import 'package:drift/drift.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';

/// Copies of the whole database, for backups.
extension DatabaseTransfer on AppDatabase {
  /// Writes a consistent copy to [path], which must not exist, while the
  /// app goes on using the database.
  Future<void> copyTo(String path) => customStatement('VACUUM INTO ?', [path]);

  /// Throws unless SQLite finds the file sound, every reference exists and
  /// every row can be read.
  Future<void> verify() async {
    final integrity = await customSelect('PRAGMA integrity_check').get();
    if (integrity.length != 1 || integrity.single.data.values.single != 'ok') {
      throw const FormatException('The database file is corrupt.');
    }
    if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
      throw const FormatException('The database has broken references.');
    }
    for (final table in allTables) {
      await select(table).get();
    }
    // Fails when the only row of settings is missing.
    await settingsDao.get();
  }

  /// Replaces every row with those of the database at [path], which must
  /// have this same schema. All or nothing: if anything fails, the current
  /// data stays as it was.
  ///
  /// It does not notify the open queries: see [notifyReplaced].
  Future<void> replaceWith(String path) async {
    await customStatement('ATTACH DATABASE ? AS backup', [path]);
    try {
      await transaction(() async {
        // The tables refer to each other: references are checked at the end.
        await customStatement('PRAGMA defer_foreign_keys = ON');
        for (final table in allTables) {
          await customStatement('DELETE FROM main."${table.actualTableName}"');
        }
        for (final table in allTables) {
          final name = table.actualTableName;
          final columns = table.$columns.map((c) => '"${c.name}"').join(', ');
          await customStatement(
            'INSERT INTO main."$name" ($columns) '
            'SELECT $columns FROM backup."$name"',
          );
        }
      });
    } finally {
      await customStatement('DETACH DATABASE backup');
    }
  }

  /// Tells the open queries that every table changed.
  void notifyReplaced() => notifyUpdates({
    for (final table in allTables) TableUpdate.onTable(table),
  });
}
