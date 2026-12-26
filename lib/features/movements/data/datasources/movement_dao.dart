import 'package:drift/drift.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/features/movements/data/datasources/movements_table.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/payees/data/datasources/payees_table.dart';

part 'movement_dao.g.dart';

@DriftAccessor(tables: [Movements, Payees])
class MovementDao extends DatabaseAccessor<AppDatabase>
    with _$MovementDaoMixin {
  new(super.attachedDatabase);

  /// Movements on either side of [accountId], newest first.
  Stream<List<MovementRow>> watchByAccount(int accountId) =>
      (select(movements)
            ..where(
              (m) =>
                  m.accountId.equals(accountId) |
                  m.toAccountId.equals(accountId),
            )
            ..orderBy([
              (m) => OrderingTerm.desc(m.date),
              (m) => OrderingTerm.desc(m.id),
            ]))
          .watch();

  SimpleSelectStatement<$MovementsTable, MovementRow> _newestFirst() =>
      select(movements)..orderBy([
        (m) => OrderingTerm.desc(m.date),
        (m) => OrderingTerm.desc(m.id),
      ]);

  /// Every movement, newest first.
  Stream<List<MovementRow>> watchAll() => _newestFirst().watch();

  Future<List<MovementRow>> getAll() => _newestFirst().get();

  Future<MovementRow?> findById(int id) =>
      (select(movements)..where((m) => m.id.equals(id))).getSingleOrNull();

  SimpleSelectStatement<$PayeesTable, PayeeRow> _payeesByKey() =>
      select(payees)..orderBy([(p) => OrderingTerm.asc(p.key)]);

  Stream<List<PayeeRow>> watchPayees() => _payeesByKey().watch();

  Future<List<PayeeRow>> getPayees() => _payeesByKey().get();

  /// Latest movement of a category, to prefill the next one. The payments
  /// of debts that a normal category holds don't count: their payee is the
  /// debt's.
  Future<MovementRow?> lastOfCategory(int categoryId) => customSelect(
    '''
    SELECT m.* FROM movements m
    JOIN categories c ON c.id = m.category_id
    WHERE m.category_id = ?1 AND (m.debt_id IS NULL OR c.role <> 'custom')
    ORDER BY m.date DESC, m.id DESC LIMIT 1
    ''',
    variables: [Variable.withInt(categoryId)],
    readsFrom: {movements},
  ).map((row) => movements.map(row.data)).getSingleOrNull();

  /// Latest transfer from [fromAccountId] to [toAccountId].
  Future<MovementRow?> lastTransfer(int fromAccountId, int toAccountId) =>
      (select(movements)
            ..where(
              (m) =>
                  m.type.equalsValue(MovementType.transfer) &
                  m.accountId.equals(fromAccountId) &
                  m.toAccountId.equals(toAccountId),
            )
            ..orderBy([
              (m) => OrderingTerm.desc(m.date),
              (m) => OrderingTerm.desc(m.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// Latest movement of [type] of every payee that has one.
  Future<List<MovementRow>> lastOfEachPayee(String type) => customSelect(
    '''
    SELECT m.* FROM movements m
    WHERE m.type = ?1 AND m.payee_id IS NOT NULL AND m.id = (
      SELECT l.id FROM movements l
      WHERE l.payee_id = m.payee_id AND l.type = ?1
      ORDER BY l.date DESC, l.id DESC LIMIT 1)
    ''',
    variables: [Variable.withString(type)],
    readsFrom: {movements},
  ).map((row) => movements.map(row.data)).get();

  /// Notes of the movements of [type], newest first, once for each payee
  /// and category.
  Future<List<({String note, int? payeeId, int? categoryId})>> noteUses(
    String type,
  ) =>
      customSelect(
            '''
    SELECT note, payee_id, category_id FROM movements
    WHERE type = ?1 AND note IS NOT NULL
    GROUP BY note, payee_id, category_id
    ORDER BY MAX(date) DESC, MAX(id) DESC
    ''',
            variables: [Variable.withString(type)],
            readsFrom: {movements},
          )
          .map(
            (row) => (
              note: row.read<String>('note'),
              payeeId: row.readNullable<int>('payee_id'),
              categoryId: row.readNullable<int>('category_id'),
            ),
          )
          .get();

  /// Inserts the movement when its id is absent, replaces it otherwise.
  /// A payee [payeeName] is found by [payeeKey] or created first.
  Future<int> save(
    MovementsCompanion movement, {
    String? payeeName,
    String? payeeKey,
  }) => transaction(() async {
    var row = movement;
    if (payeeName != null && payeeKey != null) {
      final existing = await (select(
        payees,
      )..where((p) => p.key.equals(payeeKey))).getSingleOrNull();
      final payeeId =
          existing?.id ??
          await into(payees)
              .insert(PayeesCompanion.insert(name: payeeName, key: payeeKey));
      row = row.copyWith(payeeId: Value(payeeId));
    }
    if (!row.id.present) return await into(movements).insert(row);
    await update(movements).replace(row);
    return row.id.value;
  });

  Future<int> deleteById(int id) =>
      (delete(movements)..where((m) => m.id.equals(id))).go();
}
