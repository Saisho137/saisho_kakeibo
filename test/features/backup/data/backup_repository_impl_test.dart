import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/config/app_info.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/database/database_transfer.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/backup/data/backup_archive.dart';
import 'package:saisho_kakeibo/features/backup/data/backup_repository_impl.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/movements/data/models/movement_row_mapper.dart';

import '../../../helpers/movement_fixtures.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory temporary;
  late AppDatabase db;
  late BackupRepositoryImpl repository;
  final now = DateTime(2026, 12, 24, 21, 5);

  BackupRepositoryImpl repositoryOf(AppDatabase database) =>
      BackupRepositoryImpl(
        db: database,
        appInfo: const AppInfo(version: '0.5.0', buildNumber: '5'),
        temporaryDirectory: () async => temporary,
        now: () => now,
      );

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('kakeibo_backup');
    db = AppDatabase(NativeDatabase.memory());
    repository = repositoryOf(db);
  });

  tearDown(() async {
    await db.close();
    temporary.deleteSync(recursive: true);
  });

  /// Every row of every table, to compare whole databases.
  Future<Map<String, List<Map<String, Object?>>>> dump(AppDatabase db) async =>
      {
        for (final table in db.allTables)
          table.actualTableName: [
            for (final row
                in await db
                    .customSelect(
                      'SELECT * FROM "${table.actualTableName}" ORDER BY 1',
                    )
                    .get())
              row.data,
          ],
      };

  Future<void> add(AppDatabase db, {int amount = 5000, String? payee}) =>
      db.movementDao.save(
        movement(
          amount: amount,
          date: LocalDate(2026, 12, 20),
          categoryId: 1,
        ).toCompanion(),
        payeeName: payee,
        payeeKey: payee?.toLowerCase(),
      );

  /// The backup, moved out of the folder that each use empties.
  Future<String> export() async {
    final path = (await repository.create() as Ok<String>).value;
    return File(path).copySync('${temporary.path}/chosen.zip').path;
  }

  Future<BackupProblem> problemOf(String path) async =>
      ((await repository.open(path) as Err<Backup>).failure as BackupFailure)
          .problem;

  test('a backup restores everything on another phone', () async {
    await add(db, payee: 'Crepes');
    await add(db, amount: 7000);
    final path = await export();

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await add(other, amount: 1, payee: 'Old');
    final otherRepository = repositoryOf(other);
    final backup = (await otherRepository.open(path) as Ok<Backup>).value;
    expect(backup.movements, 2);
    expect(backup.accounts, 2);
    expect(backup.createdAt, now);
    expect(File(path).existsSync(), isFalse, reason: 'the copy is deleted');

    expect((await otherRepository.restore(backup)).isOk, isTrue);

    // It knows when it was made, as the original does after exporting.
    await db
        .update(db.settingsTable)
        .write(
          SettingsTableCompanion(lastBackup: Value(LocalDate(2026, 12, 24))),
        );
    expect(await dump(other), await dump(db));
    // The app goes on working with its references checked.
    await add(other, payee: 'New');
    expect(await other.movementDao.getAll(), hasLength(3));
  });

  test('the file has a date in its name', () async {
    final result = await repository.create();

    expect(
      (result as Ok<String>).value,
      endsWith('/kakeibo-backup-2026-12-24-2105.zip'),
    );
  });

  test('open queries see the new data once it is announced', () async {
    await add(db);
    final path = await export();
    await add(db);
    final counts = <int>[];
    final subscription = db.movementDao.watchAll().listen(
      (rows) => counts.add(rows.length),
    );
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    final backup = (await repository.open(path) as Ok<Backup>).value;
    await repository.restore(backup);
    await pumpEventQueue();
    expect(counts, [2]);

    repository.announceRestored();
    await pumpEventQueue();
    expect(counts, [2, 1]);
  });

  test('a restore that fails halfway keeps the current data', () async {
    await add(db, payee: 'Mine');
    final before = await dump(db);
    // Sound for SQLite, but its last table is missing.
    final broken = '${temporary.path}/broken.sqlite';
    await db.copyTo(broken);
    final other = AppDatabase(NativeDatabase(File(broken)));
    await other.customStatement(
      'DROP TABLE "${db.allTables.last.actualTableName}"',
    );
    await other.close();

    final result = await repository.restore(
      Backup(path: broken, createdAt: now, movements: 0, accounts: 0),
    );

    expect(result.isOk, isFalse);
    expect(await dump(db), before);
    // Nothing stays attached: the next one works.
    final backup = (await repository.open(await export()) as Ok<Backup>).value;
    expect((await repository.restore(backup)).isOk, isTrue);
  });

  test('migrates a backup from schema 1', () async {
    await add(db);
    final old = '${temporary.path}/old.sqlite';
    await db.copyTo(old);
    final v1 = NativeDatabase(
      File(old),
      setup: (raw) => raw
        ..execute('ALTER TABLE settings DROP COLUMN tutorial_seen')
        ..execute('ALTER TABLE settings DROP COLUMN backup_reminder')
        ..execute('ALTER TABLE settings DROP COLUMN last_backup')
        ..execute('ALTER TABLE debts DROP COLUMN opening_paid')
        ..execute('ALTER TABLE debts DROP COLUMN closed_on')
        ..execute(
          'ALTER TABLE settings ADD COLUMN '
          'backups_to_keep INTEGER NOT NULL DEFAULT 3',
        )
        ..execute('PRAGMA user_version = 1'),
    );
    await v1.ensureOpen(_NoUser());
    await v1.close();
    final path = '${temporary.path}/v1.zip';
    BackupArchive.write(
      database: old,
      target: path,
      manifest: BackupManifest(
        appVersion: '0.3.0',
        schemaVersion: 1,
        createdAt: now,
      ),
    );

    final backup = (await repository.open(path) as Ok<Backup>).value;
    expect((await repository.restore(backup)).isOk, isTrue);

    expect(backup.movements, 1);
    expect((await db.settingsDao.get()).tutorialSeen, isTrue);
    expect((await db.settingsDao.get()).palette, AppPalette.sumi);
  });

  group('rejects', () {
    String write(List<int> bytes) {
      final file = File('${temporary.path}/chosen.zip')
        ..writeAsBytesSync(bytes);
      return file.path;
    }

    List<int> zip(Map<String, List<int>> files) {
      final archive = Archive();
      files.forEach((name, data) => archive.add(ArchiveFile.bytes(name, data)));
      return ZipEncoder().encodeBytes(archive);
    }

    List<int> manifest({String app = 'saisho_kakeibo', int format = 1}) =>
        utf8.encode(
          jsonEncode({
            'app': app,
            'format': format,
            'appVersion': '9.0.0',
            'schemaVersion': 2,
            'createdAt': '2026-12-24T00:00:00.000Z',
          }),
        );

    var copies = 0;

    /// The current database after [statements].
    Future<List<int>> database([List<String> statements = const []]) async {
      final path = '${temporary.path}/made${copies++}.sqlite';
      await db.copyTo(path);
      final made = AppDatabase(NativeDatabase(File(path)));
      await made.customStatement('PRAGMA foreign_keys = OFF');
      for (final statement in statements) {
        await made.customStatement(statement);
      }
      await made.close();
      return File(path).readAsBytesSync();
    }

    test('what is not a backup', () async {
      for (final bytes in [
        <int>[],
        utf8.encode('Not a zip at all'),
        zip({'photo.jpg': List.filled(300, 7)}),
        zip({'manifest.json': manifest()}),
        zip({
          'manifest.json': utf8.encode('{"app":'),
          'kakeibo.sqlite': await database(),
        }),
        zip({
          'manifest.json': manifest(app: 'another'),
          'kakeibo.sqlite': await database(),
        }),
      ]) {
        expect(await problemOf(write(bytes)), BackupProblem.notABackup);
      }
    });

    test('a later schema or format', () async {
      final later = await database(['PRAGMA user_version = 99']);

      expect(
        await problemOf(
          write(zip({'manifest.json': manifest(), 'kakeibo.sqlite': later})),
        ),
        BackupProblem.newerVersion,
      );
      expect(
        await problemOf(
          write(
            zip({
              'manifest.json': manifest(format: 2),
              'kakeibo.sqlite': later,
            }),
          ),
        ),
        BackupProblem.newerVersion,
      );
    });

    test('a database that is not one', () async {
      for (final data in [
        <int>[1, 2, 3],
        List.filled(4096, 0),
      ]) {
        expect(
          await problemOf(
            write(zip({'manifest.json': manifest(), 'kakeibo.sqlite': data})),
          ),
          BackupProblem.damaged,
        );
      }
    });

    for (final (what, statement) in [
      ('without settings', 'DELETE FROM settings'),
      ('without a table', 'DROP TABLE movements'),
      ('with broken references', 'DELETE FROM currencies'),
      ('with an unknown value', "UPDATE settings SET palette = 'neon'"),
    ]) {
      test('a database $what', () async {
        final data = await database([statement]);

        expect(
          await problemOf(
            write(zip({'manifest.json': manifest(), 'kakeibo.sqlite': data})),
          ),
          BackupProblem.damaged,
        );
        // The current data was never touched.
        expect(await db.settingsDao.get(), isNotNull);
      });
    }

    test('truncated pages', () async {
      final data = await database();

      expect(
        await problemOf(
          write(
            zip({
              'manifest.json': manifest(),
              'kakeibo.sqlite': data.sublist(0, data.length ~/ 2),
            }),
          ),
        ),
        BackupProblem.damaged,
      );
    });
  });

  test('writes a text file and cleans up after itself', () async {
    final path = (await repository.writeText(
      'movements.csv',
      'Café',
    ) as Ok<String>).value;
    expect(File(path).readAsStringSync(), 'Café');

    await repository.clean();
    expect(File(path).existsSync(), isFalse);
  });

  test('a file that cannot be written is a failure', () async {
    final impossible = BackupRepositoryImpl(
      db: db,
      appInfo: const AppInfo(version: '0.5.0', buildNumber: '5'),
      temporaryDirectory: () async => Directory('/dev/null'),
    );

    expect(await impossible.create(), isA<Err<String>>());
  });
}

class _NoUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      Future.value();
}
