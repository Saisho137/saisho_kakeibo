import 'package:saisho_kakeibo/core/text/text_normalizer.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/payees/domain/rules/payee_rules.dart';

/// A field of the debt form that does not pass the rules.
enum DebtError {
  emptyName,
  nameTooLong,
  invalidPending,
  invalidOpeningPaid,
  invalidInstallment,
  invalidDueDay,
}

/// Rules of a debt (RF-09).
abstract final class DebtRules {
  /// The name is also the debt's payee (RF-09), so it fits one.
  static const int maxNameLength = PayeeRules.maxNameLength;
  static const int minDueDay = 1;
  static const int maxDueDay = 31;

  /// Type of the debt a core category works with (RF-09): Loan received
  /// and Debt payment, what I owe; Loan given and Loan repaid, what I am
  /// owed. `null` for the other categories.
  static DebtType? typeFor(CategoryRole role) => switch (role) {
    CategoryRole.loanReceived || CategoryRole.debtPayment => DebtType.iOwe,
    CategoryRole.loanGiven || CategoryRole.loanRepaid => DebtType.owedToMe,
    _ => null,
  };

  /// Type of the debt a movement of [category] works with. Besides the core
  /// ones, an expense of any category [paysDebt] when it is the payment of
  /// a debt I owe: it counts in its own category and lowers the debt.
  static DebtType? typeOf(Category? category, {required bool paysDebt}) {
    if (category == null) return paysDebt ? DebtType.iOwe : null;
    return typeFor(category.role) ??
        (paysDebt && category.type == CategoryType.expense
            ? DebtType.iOwe
            : null);
  }

  /// Whether a movement of [role] may create its debt: a loan received
  /// always does; a loan given does unless it adds to an open one.
  static bool createsDebt(CategoryRole role) =>
      role == CategoryRole.loanReceived || role == CategoryRole.loanGiven;

  /// Whether [role] only works with a debt that already exists.
  static bool needsExistingDebt(CategoryRole role) =>
      role == CategoryRole.debtPayment || role == CategoryRole.loanRepaid;

  /// Cleans the name and drops the fields of the other type: a debt owed
  /// to me has no monthly day nor what only counts what I pay; one I owe
  /// has no single date nor a pending amount to correct.
  static Debt normalize(Debt debt) => debt.copyWith(
    name: TextNormalizer.display(debt.name),
    pillarId: debt.iOwe ? debt.pillarId : null,
    dueDay: debt.iOwe ? debt.dueDay : null,
    dueDate: debt.iOwe ? null : debt.dueDate,
    adjustment: debt.iOwe ? 0 : debt.adjustment,
    openingPaid: debt.iOwe ? debt.openingPaid : 0,
    closedOn: debt.iOwe ? debt.closedOn : null,
  );

  static Set<DebtError> validate(Debt debt) {
    final errors = <DebtError>{};
    final name = debt.name.trim();
    if (name.isEmpty) errors.add(DebtError.emptyName);
    if (name.length > maxNameLength) errors.add(DebtError.nameTooLong);
    if (debt.initialPending < 0) errors.add(DebtError.invalidPending);
    if (debt.openingPaid < 0) errors.add(DebtError.invalidOpeningPaid);
    if (debt.installment case final i? when i <= 0) {
      errors.add(DebtError.invalidInstallment);
    }
    if (debt.dueDay case final d? when d < minDueDay || d > maxDueDay) {
      errors.add(DebtError.invalidDueDay);
    }
    return errors;
  }
}
