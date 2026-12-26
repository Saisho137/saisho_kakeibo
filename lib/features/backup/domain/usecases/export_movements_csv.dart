import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/accounts/domain/repositories/account_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/backup_repository.dart';
import 'package:saisho_kakeibo/features/backup/domain/repositories/file_dialogs.dart';
import 'package:saisho_kakeibo/features/backup/domain/services/movements_csv.dart';
import 'package:saisho_kakeibo/features/categories/domain/repositories/category_repository.dart';
import 'package:saisho_kakeibo/features/debts/domain/repositories/debt_repository.dart';
import 'package:saisho_kakeibo/features/movements/domain/repositories/movement_repository.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/currency_repository.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';

/// Saves every movement as a CSV file where the person chooses. `false`
/// when they cancel.
class ExportMovementsCsv implements UseCase<Future<Result<bool>>, NoParams> {
  const new({
    required this._movements,
    required this._accounts,
    required this._categories,
    required this._debts,
    required this._currencies,
    required this._settings,
    required this._backups,
    required this._dialogs,
  });

  final MovementRepository _movements;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final DebtRepository _debts;
  final CurrencyRepository _currencies;
  final SettingsRepository _settings;
  final BackupRepository _backups;
  final FileDialogs _dialogs;

  @override
  Future<Result<bool>> call(NoParams params) async {
    try {
      final settings = _value(await _settings.getSettings());
      final currencies = _value(await _currencies.getCurrencies());
      final csv = MovementsCsv(
        accounts: _value(await _accounts.getAccounts()),
        categories: _value(await _categories.getCategories()),
        pillars: _value(await _categories.getPillars()),
        payees: _value(await _movements.getPayees()),
        debts: _value(await _debts.getDebts()),
        currencies: currencies,
        decimalSeparator: currencies
            .firstWhere((c) => c.code == settings.mainCurrencyCode)
            .format
            .decimalSeparator,
      );
      final path = _value(
        await _backups.writeText(
          'kakeibo-movements-${LocalDate.today()}.csv',
          csv.write(_value(await _movements.getAll())),
        ),
      );
      return await _dialogs.save(path);
    } on _Failed catch (e) {
      return Err(e.failure);
    } finally {
      await _backups.clean();
    }
  }

  static T _value<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw _Failed(failure),
  };
}

/// Ends the export at the first read that fails.
class _Failed implements Exception {
  const new(this.failure);

  final Failure failure;
}
