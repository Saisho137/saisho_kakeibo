import 'package:drift/drift.dart';
import 'package:saisho_kakeibo/core/database/converters/local_date_converter.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/features/settings/data/datasources/currencies_table.dart';

/// The single row of user settings (RT-02). Enums are stored by name.
@DataClassName('SettingsRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  /// Always 1: the table holds exactly one row.
  // Drift reads the column reference inside `check` at build time.
  // ignore: recursive_getters
  IntColumn get id => integer().check(id.equals(1))();

  TextColumn get mainCurrencyCode => text().references(Currencies, #code)();

  TextColumn get periodType => textEnum<PeriodType>()();

  IntColumn get cutoffDay => integer()();

  IntColumn get minDaysBetweenPeriods => integer()();

  BoolColumn get notificationsEnabled => boolean()();

  IntColumn get reminderMinutes => integer()();

  TextColumn get themeMode => textEnum<AppThemeMode>()();

  TextColumn get palette => textEnum<AppPalette>()();

  TextColumn get balanceFilter => textEnum<BalanceFilter>()();

  BoolColumn get carryOver => boolean()();

  /// Since schema 2. Its default is for those who already used the app:
  /// updating does not interrupt them with the tutorial.
  BoolColumn get tutorialSeen => boolean().withDefault(const Constant(true))();

  /// Since schema 3, like [lastBackup].
  BoolColumn get backupReminder =>
      boolean().withDefault(const Constant(false))();

  TextColumn get lastBackup =>
      text().map(const LocalDateConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
