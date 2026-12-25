import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/app.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/core/config/app_info.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/features/backup/data/backup_repository_impl.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';
import 'package:saisho_kakeibo/features/home/presentation/pages/home_page.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';

import '../helpers/fake_reminder_scheduler.dart';
import '../helpers/helpers.dart';

/// Saves in a folder and picks what the test puts in [chosen].
class _FolderDialogs implements FileDialogs {
  new(this.folder);

  final Directory folder;
  Result<String?> chosen = const Ok(null);
  String? saved;

  @override
  Future<Result<bool>> save(String path) async {
    saved = File(path).copySync('${folder.path}/saved').path;
    return const Ok(true);
  }

  @override
  Future<Result<String?>> pick() async => chosen;
}

/// Export and import over the whole app, with real files.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory temporary;
  late _FolderDialogs dialogs;

  setUp(() async {
    temporary = Directory.systemTemp.createTempSync('kakeibo_app');
    dialogs = _FolderDialogs(temporary);
    await configureDependencies(
      database: AppDatabase(NativeDatabase.memory()),
      appInfo: const AppInfo(version: '0.1.0', buildNumber: '1'),
      reminderScheduler: FakeReminderScheduler(),
    );
    await skipTutorial();
    await getIt.unregister<BackupRepository>();
    await getIt.unregister<FileDialogs>();
    getIt
      ..registerSingleton<FileDialogs>(dialogs)
      ..registerSingleton<BackupRepository>(
        BackupRepositoryImpl(
          db: getIt(),
          appInfo: getIt(),
          temporaryDirectory: () async => temporary,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
    temporary.deleteSync(recursive: true);
  });

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 7000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> goToSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Go to'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
  }

  /// Files and isolates need the real clock.
  Future<void> tapAndWait(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }
  }

  testWidgets('a backup brings the data back and starts the app over', (
    tester,
  ) async {
    await start(tester);
    await goToSettings(tester);
    await tapAndWait(tester, 'Export backup');
    expect(find.text('File saved'), findsOneWidget);
    expect(find.textContaining('No backup yet'), findsNothing);
    expect(find.textContaining('Last backup: '), findsOneWidget);

    // Afterwards, everything changes.
    await getIt<SettingsRepository>().save(
      const AppSettings(themeMode: AppThemeMode.dark, cutoffDay: 3),
    );
    await tester.pumpAndSettle();
    expect(find.text('3'), findsWidgets);

    dialogs.chosen = Ok(dialogs.saved);
    await tapAndWait(tester, 'Import backup');
    expect(find.text('Replace everything?'), findsOneWidget);
    expect(find.textContaining('0 movements, 2 accounts'), findsOneWidget);
    await tapAndWait(tester, 'Replace');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Repeat the tutorial'), findsNothing);
    expect(find.text('Backup imported'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
    // The app works: another screen reads the restored data.
    await tester.pumpAndSettle();
    await goToSettings(tester);
    expect(find.text('27'), findsWidgets);
    expect(find.textContaining('Last backup: '), findsOneWidget);

    await tester.disposeDriftStreams();
  });

  testWidgets('cancelling the import changes nothing', (tester) async {
    await start(tester);
    await goToSettings(tester);
    await tapAndWait(tester, 'Export backup');
    dialogs.chosen = Ok(dialogs.saved);
    await tapAndWait(tester, 'Import backup');
    await tapAndWait(tester, 'Cancel');

    expect(find.text('Replace everything?'), findsNothing);
    expect(find.text('Repeat the tutorial'), findsOneWidget);
    await tester.disposeDriftStreams();
  });

  testWidgets('exports the movements as CSV', (tester) async {
    await start(tester);
    await goToSettings(tester);
    await tapAndWait(tester, 'Export movements to CSV');

    expect(File(dialogs.saved!).readAsStringSync(), contains('Date;Type'));
    await tester.disposeDriftStreams();
  });

  for (final (failure, message) in [
    (
      const BackupFailure(BackupProblem.notABackup),
      'This file is not a Kakeibo backup.',
    ),
    (
      const BackupFailure(BackupProblem.newerVersion),
      'This backup comes from a newer version. Update Kakeibo and try again.',
    ),
    (
      const BackupFailure(BackupProblem.damaged),
      "This backup is damaged and can't be imported.",
    ),
    (
      const UnexpectedFailure('No space left'),
      'Something went wrong. Please try again.',
    ),
  ]) {
    testWidgets('says why it cannot import: $message', (tester) async {
      dialogs.chosen = Err(failure);
      await start(tester);
      await goToSettings(tester);
      await tapAndWait(tester, 'Import backup');

      expect(find.text(message), findsOneWidget);
      await tester.disposeDriftStreams();
    });
  }
}
