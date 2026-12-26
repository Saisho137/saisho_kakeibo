import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/services/movement_order.dart';

import '../../../helpers/movement_fixtures.dart';

void main() {
  test('newest day, then type, then the largest amount', () {
    final list = [
      movement(id: 1, amount: 5),
      movement(id: 2, type: MovementType.adjustment, amount: -900),
      movement(id: 3, amount: 50),
      movement(id: 4, type: MovementType.transfer, amount: 1),
      movement(id: 5, type: MovementType.income, amount: 1),
      movement(id: 6, amount: 5),
      movement(id: 7, amount: 1, date: movementDay.addDays(1)),
    ]..sort(MovementOrder.compare);

    expect(list.map((m) => m.id), [7, 5, 4, 3, 6, 1, 2]);
  });

  test('a transfer counts what the account it is seen from received', () {
    final received = movement(
      id: 1,
      type: MovementType.transfer,
      amount: 10,
      toAccountId: 2,
      toAmount: 40000,
    );
    final sent = movement(
      id: 2,
      type: MovementType.transfer,
      accountId: 2,
      toAccountId: 3,
      amount: 500,
      toAmount: 500,
    );

    expect(
      MovementOrder.compare(received, sent, accountOfA: 2, accountOfB: 2),
      isNegative,
    );
    expect(MovementOrder.compare(received, sent), isPositive);
  });
}
