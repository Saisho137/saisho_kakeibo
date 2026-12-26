import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';

/// The order of a list of movements by day: the newest day first and,
/// inside a day, incomes, transfers and expenses, each from the largest
/// amount down, whatever was recorded first.
abstract final class MovementOrder {
  /// Compares [a] and [b] by the amounts seen from their accounts, such as
  /// what a transfer from another currency adds to its receiver.
  static int compare(
    Movement a,
    Movement b, {
    int? accountOfA,
    int? accountOfB,
  }) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    final byType = _rank(a.type).compareTo(_rank(b.type));
    if (byType != 0) return byType;
    final byAmount = _seen(b, accountOfB).compareTo(_seen(a, accountOfA));
    return byAmount != 0 ? byAmount : b.id.compareTo(a.id);
  }

  static int _rank(MovementType type) => switch (type) {
    MovementType.income => 0,
    MovementType.transfer => 1,
    MovementType.expense => 2,
    MovementType.adjustment => 3,
  };

  static int _seen(Movement m, int? account) =>
      (account != null && account != m.accountId && account == m.toAccountId
              ? m.toAmount ?? m.amount
              : m.amount)
          .abs();
}
