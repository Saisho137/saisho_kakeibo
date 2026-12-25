import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/features/settings/data/models/settings_row_mapper.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // Fails when the tables in code drift from the last exported schema:
  // run `make db-schema` after every schema change.
  test('current schema matches the exported schema', () async {
    final connection = await verifier.startAt(GeneratedHelper.versions.last);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, db.schemaVersion);
  });

  // Schema 1 shipped in the 0.2.0 beta: people have data in it, so its export
  // must never change. Change the tables by bumping schemaVersion instead.
  test('schema v1 is frozen since the 0.2.0 beta', () {
    final bytes = File('drift_schemas/app_database/drift_schema_v1.json')
        .readAsBytesSync();

    expect(
      _fnv1a32(bytes),
      _frozenSchemaV1Hash,
      reason:
          'drift_schema_v1.json changed. Revert it, bump schemaVersion and '
          'add a migration.',
    );
  });

  // One test per old version: it migrates to the current one and keeps its
  // data.
  for (final version in [1, 2]) {
    test('v$version to v3 keeps the settings', () async {
      final schema = await verifier.schemaAt(version);
      schema.rawDatabase
        ..execute(
          'INSERT INTO currencies (code, symbol, decimals, '
          'thousands_separator, decimal_separator, is_built_in) '
          "VALUES ('USD', 'US', 2, ',', '.', 1)",
        )
        ..execute(
          'INSERT INTO settings (id, main_currency_code, period_type, '
          'cutoff_day, min_days_between_periods, notifications_enabled, '
          'reminder_minutes, theme_mode, palette, balance_filter, '
          'backups_to_keep, carry_over) '
          "VALUES (1, 'USD', 'monthly', 5, 10, 0, 600, 'dark', 'fuji', "
          "'cash', 4, 0)",
        );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 3);

      // The tutorial counts as seen, and the backup reminder starts off.
      expect(
        (await db.settingsDao.get()).toEntity(),
        const AppSettings(
          mainCurrencyCode: 'USD',
          periodType: PeriodType.monthly,
          cutoffDay: 5,
          minDaysBetweenPeriods: 10,
          notificationsEnabled: false,
          reminderMinutes: 600,
          themeMode: AppThemeMode.dark,
          palette: AppPalette.fuji,
          balanceFilter: BalanceFilter.cash,
          carryOver: false,
        ),
      );
    });
  }
}

/// FNV-1a (32 bits) of the exported schema v1 at the 0.2.0 beta.
const int _frozenSchemaV1Hash = 0xaadaaf72;

int _fnv1a32(List<int> bytes) {
  var hash = 0x811c9dc5;
  for (final byte in bytes) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return hash;
}
