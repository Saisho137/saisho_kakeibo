import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/debts/domain/rules/debt_rules.dart';

import '../../../helpers/category_fixtures.dart';
import '../../../helpers/debt_fixtures.dart';

void main() {
  group('DebtRules', () {
    test('normalize cleans the name and the fields of the other type', () {
      final owed = DebtRules.normalize(
        debt(
          type: DebtType.owedToMe,
          name: '  loan   to ana ',
          dueDay: 5,
          dueDate: LocalDate(2026, 6, 1),
          adjustment: 7,
          openingPaid: 9,
          closedOn: LocalDate(2026, 6, 1),
        ).copyWith(pillarId: 3),
      );
      expect(owed.name, 'Loan to ana');
      expect(owed.pillarId, isNull);
      expect(owed.dueDay, isNull);
      expect(owed.dueDate, LocalDate(2026, 6, 1));
      expect(owed.adjustment, 7);
      expect(owed.openingPaid, 0);
      expect(owed.closedOn, isNull);

      final mine = DebtRules.normalize(
        debt(
          dueDay: 5,
          dueDate: LocalDate(2026, 6, 1),
          adjustment: 7,
          openingPaid: 9,
          closedOn: LocalDate(2026, 6, 1),
        ),
      );
      expect(mine.dueDay, 5);
      expect(mine.dueDate, isNull);
      expect(mine.adjustment, 0);
      expect(mine.openingPaid, 9);
      expect(mine.closedOn, LocalDate(2026, 6, 1));
    });

    test('validate checks every field', () {
      expect(DebtRules.validate(debt()), isEmpty);
      expect(
        DebtRules.validate(
          debt(
            name: ' ',
            initialPending: -1,
            openingPaid: -1,
            installment: 0,
            dueDay: 32,
          ),
        ),
        {
          DebtError.emptyName,
          DebtError.invalidPending,
          DebtError.invalidOpeningPaid,
          DebtError.invalidInstallment,
          DebtError.invalidDueDay,
        },
      );
      expect(DebtRules.validate(debt(name: 'x' * 41)), {DebtError.nameTooLong});
      expect(
        DebtRules.validate(debt(type: DebtType.owedToMe, installment: 5)),
        isEmpty,
      );
    });

    test('an expense of any category can pay a debt I owe', () {
      final food = category(id: 1);
      expect(DebtRules.typeOf(food, paysDebt: true), DebtType.iOwe);
      expect(DebtRules.typeOf(food, paysDebt: false), isNull);
      expect(DebtRules.typeOf(null, paysDebt: true), DebtType.iOwe);
      expect(
        DebtRules.typeOf(
          category(id: 2, type: CategoryType.income),
          paysDebt: true,
        ),
        isNull,
      );
      // The loans keep their own type.
      expect(
        DebtRules.typeOf(
          category(id: 3, role: CategoryRole.loanGiven),
          paysDebt: true,
        ),
        DebtType.owedToMe,
      );
    });

    test('a debt I owe needs no pillar', () {
      expect(DebtRules.validate(debt(pillarId: null)), isEmpty);
    });

    test('each debt category works with its type of debt', () {
      expect(DebtRules.typeFor(CategoryRole.loanReceived), DebtType.iOwe);
      expect(DebtRules.typeFor(CategoryRole.debtPayment), DebtType.iOwe);
      expect(DebtRules.typeFor(CategoryRole.loanGiven), DebtType.owedToMe);
      expect(DebtRules.typeFor(CategoryRole.loanRepaid), DebtType.owedToMe);
      expect(DebtRules.typeFor(CategoryRole.custom), isNull);
      expect(DebtRules.createsDebt(CategoryRole.loanReceived), isTrue);
      expect(DebtRules.createsDebt(CategoryRole.loanGiven), isTrue);
      expect(DebtRules.createsDebt(CategoryRole.debtPayment), isFalse);
      expect(DebtRules.needsExistingDebt(CategoryRole.debtPayment), isTrue);
      expect(DebtRules.needsExistingDebt(CategoryRole.loanRepaid), isTrue);
      expect(DebtRules.needsExistingDebt(CategoryRole.loanGiven), isFalse);
    });
  });
}
