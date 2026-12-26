import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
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
    test('v$version to v4 keeps the settings', () async {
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

      await verifier.migrateAndValidate(db, 4);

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

  // Debts I owe counted what was left until v3: the settled ones stay paid
  // off, on the day of their last payment, and nothing else changes.
  test('v3 to v4 closes the debts I owe with nothing left', () async {
    final schema = await verifier.schemaAt(3);
    final raw = schema.rawDatabase
      ..execute(
        'INSERT INTO currencies (code, symbol, decimals, '
        'thousands_separator, decimal_separator, is_built_in) '
        r"VALUES ('COP', '$', 0, '.', ',', 1)",
      )
      ..execute(
        'INSERT INTO accounts (id, name, icon_key, color, type, '
        'currency_code, opening_balance, opening_date, include_in_balance, '
        "sort_order) VALUES (1, 'Bank', 'x', 0, 'bank', 'COP', 0, "
        "'2026-01-01', 1, 0)",
      )
      ..execute("INSERT INTO payees (id, name, key) VALUES (1, 'A', 'a')");
    void debt(int id, String type, int initial, int adjustment) => raw.execute(
      'INSERT INTO debts (id, type, name, icon_key, color, payee_id, '
      'currency_code, initial_pending, adjustment, created_on) '
      "VALUES (?, ?, 'Debt', 'x', 0, 1, 'COP', ?, ?, '2026-01-02')",
      [id, type, initial, adjustment],
    );
    void pay(int debtId, int amount, String date) => raw.execute(
      'INSERT INTO movements (type, date, account_id, amount, debt_id) '
      "VALUES ('expense', ?, 1, ?, ?)",
      [date, amount, debtId],
    );
    debt(1, 'iOwe', 1000, 0);
    pay(1, 400, '2026-02-01');
    debt(2, 'iOwe', 1000, -100);
    pay(2, 500, '2026-02-01');
    pay(2, 400, '2026-03-01');
    debt(3, 'iOwe', 0, 0);
    debt(4, 'owedToMe', 0, 0);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 4);

    final debts = await db.select(db.debts).get();
    expect(
      {for (final d in debts) d.id: d.closedOn},
      {1: null, 2: LocalDate(2026, 3, 1), 3: LocalDate(2026, 1, 2), 4: null},
    );
    expect(debts.map((d) => d.openingPaid), everyElement(0));
    expect(debts.first.initialPending, 1000);
  });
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
