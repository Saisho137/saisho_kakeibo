import 'package:saisho_kakeibo/features/categories/domain/entities/categories_x.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/debts/domain/rules/debt_rules.dart';
import 'package:saisho_kakeibo/features/debts/domain/services/debt_status.dart';

/// Remembers what a debt I owe is paid as (RF-09).
abstract final class DebtPaymentCategory {
  /// The category of the latest payment in [status] that still can be
  /// used; `null` when it was never paid with one.
  static Category? lastOf(DebtStatus status, List<Category> categories) {
    final payments = [...status.payments]
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    for (final payment in payments) {
      final category = categories.byId(payment.categoryId);
      if (category != null &&
          !category.isArchived &&
          DebtRules.typeFor(category.role) == null) {
        return category;
      }
    }
    return null;
  }
}
