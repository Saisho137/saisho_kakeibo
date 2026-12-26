import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';

/// Where a debt stands, from the movements that reference it (RF-09).
///
/// - **I owe:** it counts what I have paid: what was paid before it was
///   registered plus its expenses. It has nothing pending, because most of
///   an installment may be interest and only the bank knows what is left;
///   it is paid off when marked so.
/// - **Owed to me:** what is pending is exact: the amount registered, plus
///   the expenses (Loan given) that lend more, less the incomes (Loan
///   repaid) that collect it, plus the manual corrections. A debt created
///   by a loan starts at 0 and the loan itself adds its amount.
///
/// Pending incomes wait for their confirmation; pending expenses count, as
/// they move the balance.
@immutable
final class DebtStatus {
  const new({
    required this.pending,
    required this.paid,
    required this.payments,
    required this.isPaidOff,
  });

  factory of(Debt debt, Iterable<Movement> movements) {
    var lent = 0;
    var paid = debt.iOwe ? debt.openingPaid : 0;
    final payments = <Movement>[];
    for (final m in movements) {
      if (m.debtId != debt.id) continue;
      final isPayment = debt.iOwe
          ? m.type == MovementType.expense
          : m.type == MovementType.income && !m.isPending;
      if (isPayment) {
        paid += m.amount;
        payments.add(m);
      } else if (!debt.iOwe && m.type == MovementType.expense) {
        lent += m.amount;
        payments.add(m);
      }
    }
    final pending = debt.iOwe
        ? 0
        : debt.initialPending + debt.adjustment + lent - paid;
    return DebtStatus(
      pending: pending,
      paid: paid,
      payments: payments,
      isPaidOff: debt.iOwe ? debt.closedOn != null : pending <= 0,
    );
  }

  /// What is left of a debt owed to me, below 0 when more was collected
  /// than pending; 0 for one I owe.
  final int pending;

  /// Everything paid on a debt I owe, or collected of one owed to me.
  final int paid;

  /// The movements that changed it, in the order given.
  final List<Movement> payments;

  /// Owed to me, when nothing is left; I owe, once marked so (RF-09).
  final bool isPaidOff;

  /// Fraction collected of a debt owed to me, from 0 to 1.
  double get progress {
    final total = paid + (pending > 0 ? pending : 0);
    return total == 0 ? 1 : paid / total;
  }

  /// The adjustment that makes the pending amount [target], keeping the
  /// payments (RF-09: "Edit pending" moves no money).
  int adjustmentFor(Debt debt, int target) =>
      debt.adjustment + target - pending;
}
