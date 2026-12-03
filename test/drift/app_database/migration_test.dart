import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';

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

  // When schemaVersion goes above 1, add one test per upgrade step here
  // (or let `make db-schema` generate them): it must migrate the previous
  // version and keep its data.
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
