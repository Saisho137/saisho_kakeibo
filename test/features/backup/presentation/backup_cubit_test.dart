import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/accounts/domain/repositories/account_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/entities/backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/export_movements_csv.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/pick_backup.dart';
import 'package:saisho_kakeibo/features/backup/domain/usecases/restore_backup.dart';
import 'package:saisho_kakeibo/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:saisho_kakeibo/features/categories/domain/repositories/category_repository.dart';
import 'package:saisho_kakeibo/features/debts/domain/repositories/debt_repository.dart';
import 'package:saisho_kakeibo/features/movements/domain/repositories/movement_repository.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/currency_repository.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';

class _Backups extends Mock implements BackupRepository;

class _Dialogs extends Mock implements FileDialogs;

class _Movements extends Mock implements MovementRepository;

class _Accounts extends Mock implements AccountRepository;

class _Categories extends Mock implements CategoryRepository;

class _Debts extends Mock implements DebtRepository;

class _Currencies extends Mock implements CurrencyRepository;

class _Settings extends Mock implements SettingsRepository;

/// The cubit with its real use cases over fake files.
void main() {
  late _Backups backups;
  late _Dialogs dialogs;
  late _Movements movements;
  late _Settings settings;

  const failure = UnexpectedFailure('No space left');
  final backup = Backup(
    path: '/tmp/restore.sqlite',
    createdAt: DateTime(2026, 12, 24),
    movements: 3,
    accounts: 2,
  );

  setUpAll(() {
    registerFallbackValue(backup);
    registerFallbackValue(const AppSettings());
  });

  setUp(() {
    backups = _Backups();
    dialogs = _Dialogs();
    movements = _Movements();
    settings = _Settings();
    when(settings.getSettings).thenAnswer((_) async => const Ok(AppSettings()));
    when(() => settings.save(any())).thenAnswer((_) async => const Ok(null));
    when(backups.clean).thenAnswer((_) async {});
    when(backups.create).thenAnswer((_) async => const Ok('/tmp/b.zip'));
    when(() => backups.open(any())).thenAnswer((_) async => Ok(backup));
    when(() => backups.restore(any())).thenAnswer((_) async => const Ok(null));
    when(() => backups.writeText(any(), any()))
        .thenAnswer((_) async => const Ok('/tmp/m.csv'));
    when(() => dialogs.save(any())).thenAnswer((_) async => const Ok(true));
    when(dialogs.pick).thenAnswer((_) async => const Ok('/tmp/chosen'));
    when(movements.getAll).thenAnswer((_) async => const Ok([]));
    when(movements.getPayees).thenAnswer((_) async => const Ok([]));
  });

  BackupCubit build() {
    final accounts = _Accounts();
    final categories = _Categories();
    final currencies = _Currencies();
    final debts = _Debts();
    when(debts.getDebts).thenAnswer((_) async => const Ok([]));
    when(accounts.getAccounts).thenAnswer((_) async => const Ok([]));
    when(categories.getCategories).thenAnswer((_) async => const Ok([]));
    when(categories.getPillars).thenAnswer((_) async => const Ok([]));
    when(currencies.getCurrencies).thenAnswer(
      (_) async => const Ok([
        Currency(code: 'COP', symbol: r'$', format: CurrencyFormat.cop),
      ]),
    );
    return BackupCubit(
      exportBackup: ExportBackup(backups, dialogs, settings),
      exportCsv: ExportMovementsCsv(
        movements: movements,
        accounts: accounts,
        categories: categories,
        debts: debts,
        currencies: currencies,
        settings: settings,
        backups: backups,
        dialogs: dialogs,
      ),
      pickBackup: PickBackup(backups, dialogs),
      restoreBackup: RestoreBackup(backups),
    );
  }

  final working = isA<BackupWorking>();

  blocTest<BackupCubit, BackupState>(
    'exports a backup and leaves no copy in the app',
    build: build,
    act: (cubit) => cubit.export(),
    expect: () => [working, isA<BackupSaved>()],
    verify: (_) {
      verify(() => dialogs.save('/tmp/b.zip')).called(1);
      verify(() => settings.save(AppSettings(lastBackup: LocalDate.today())))
          .called(1);
      verify(backups.clean).called(1);
    },
  );

  blocTest<BackupCubit, BackupState>(
    'a cancelled export says nothing',
    setUp: () =>
        when(() => dialogs.save(any()))
            .thenAnswer((_) async => const Ok(false)),
    build: build,
    act: (cubit) => cubit.export(),
    expect: () => [working, isA<BackupIdle>()],
    verify: (_) => verifyNever(() => settings.save(any())),
  );

  blocTest<BackupCubit, BackupState>(
    'a saved file counts even if its day cannot be noted',
    setUp: () =>
        when(settings.getSettings).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (cubit) => cubit.export(),
    expect: () => [working, isA<BackupSaved>()],
  );

  blocTest<BackupCubit, BackupState>(
    'a backup that cannot be made is a failure',
    setUp: () =>
        when(backups.create).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (cubit) => cubit.export(),
    expect: () => [working, const BackupFailed(failure)],
    verify: (_) => verifyNever(() => dialogs.save(any())),
  );

  blocTest<BackupCubit, BackupState>(
    'exports the movements',
    build: build,
    act: (cubit) => cubit.exportCsv(),
    expect: () => [working, isA<BackupSaved>()],
    verify: (_) => verify(
      () => backups.writeText(
        any(that: matches(r'^kakeibo-movements-\d{4}-\d\d-\d\d\.csv$')),
        any(that: contains('Date;Type')),
      ),
    ).called(1),
  );

  blocTest<BackupCubit, BackupState>(
    'movements that cannot be read are a failure',
    setUp: () =>
        when(movements.getAll).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (cubit) => cubit.exportCsv(),
    expect: () => [working, const BackupFailed(failure)],
  );

  blocTest<BackupCubit, BackupState>(
    'a chosen backup waits for a confirmation',
    build: build,
    act: (cubit) => cubit.pick(),
    expect: () => [working, BackupPicked(backup)],
    verify: (_) => verifyNever(() => backups.restore(any())),
  );

  blocTest<BackupCubit, BackupState>(
    'choosing nothing says nothing',
    setUp: () => when(dialogs.pick).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (cubit) => cubit.pick(),
    expect: () => [working, isA<BackupIdle>()],
  );

  blocTest<BackupCubit, BackupState>(
    'a dialog that cannot open is a failure',
    setUp: () => when(dialogs.pick).thenAnswer((_) async => const Err(failure)),
    build: build,
    act: (cubit) => cubit.pick(),
    expect: () => [working, const BackupFailed(failure)],
  );

  blocTest<BackupCubit, BackupState>(
    'restores once at a time',
    build: build,
    act: (cubit) => Future.wait([cubit.restore(backup), cubit.pick()]),
    expect: () => [working, isA<BackupRestored>()],
    verify: (_) => verifyNever(dialogs.pick),
  );

  test('equal backups are equal states', () {
    final same = Backup(
      path: backup.path,
      createdAt: backup.createdAt,
      movements: 3,
      accounts: 2,
    );
    expect(BackupPicked(same), BackupPicked(backup));
    expect(BackupPicked(same).hashCode, BackupPicked(backup).hashCode);
    expect(
      const BackupFailed(failure).hashCode,
      const BackupFailed(failure).hashCode,
    );
  });
}
