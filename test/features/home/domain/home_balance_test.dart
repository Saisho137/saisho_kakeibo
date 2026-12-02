import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/home/domain/services/home_balance.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/movement_fixtures.dart';

void main() {
  final cash = account(
    id: 1,
    type: AccountType.cash,
    includeInBalance: true,
    openingBalance: 100,
  );
  final bank = account(id: 2, includeInBalance: true, openingBalance: 200);
  final pocket = account(
    id: 3,
    type: AccountType.pocket,
    parentAccountId: 2,
    includeInBalance: true,
    openingBalance: 30,
  );
  final other = account(id: 4, openingBalance: 4000);
  final usd = account(
    id: 5,
    currencyCode: 'USD',
    includeInBalance: true,
    openingBalance: 7,
  );
  final accounts = [cash, bank, pocket, other, usd];
  final march = Period(
    start: LocalDate(2026, 3, 1),
    end: LocalDate(2026, 3, 31),
  );

  PeriodBalance balance(
    BalanceFilter filter, {
    String code = 'COP',
    List<Movement> movements = const [],
    Period? period,
    List<Account>? of,
  }) => homeBalance(
    accounts: of ?? accounts,
    movements: movements,
    currencyCode: code,
    filter: filter,
    period: period ?? march,
  );

  group('homeBalance', () {
    test('sums the accounts in the Balance of the currency', () {
      expect(balance(BalanceFilter.both).balance, const Money(330, 'COP'));
      expect(
        balance(BalanceFilter.both, code: 'USD').balance,
        const Money(7, 'USD'),
      );
    });

    test('Cash keeps cash, Bank the rest with pockets', () {
      expect(balance(BalanceFilter.cash).balance, const Money(100, 'COP'));
      expect(balance(BalanceFilter.bank).balance, const Money(230, 'COP'));
    });

    test('carries over the opening balances and what came before', () {
      final result = balance(
        BalanceFilter.cash,
        movements: [
          movement(date: LocalDate(2026, 2, 27), amount: 40),
          movement(
            type: MovementType.income,
            date: LocalDate(2026, 3, 2),
            amount: 500,
          ),
          movement(date: LocalDate(2026, 3, 5), amount: 60),
        ],
      );
      expect(result.carryOver, const Money(60, 'COP'));
      expect(result.balance, const Money(500, 'COP'));
    });

    test('without carry over, the period starts from nothing', () {
      final result = homeBalance(
        accounts: accounts,
        movements: [
          movement(date: LocalDate(2026, 2, 27), amount: 40),
          movement(date: LocalDate(2026, 3, 5), amount: 60),
        ],
        currencyCode: 'COP',
        filter: BalanceFilter.cash,
        period: march,
        carryOver: false,
      );
      expect(result.carryOver, const Money(0, 'COP'));
      expect(result.balance, const Money(-60, 'COP'));
    });

    test('leaves out what comes after the period', () {
      final result = balance(
        BalanceFilter.cash,
        movements: [movement(date: LocalDate(2026, 4, 1), amount: 40)],
      );
      expect(result.balance, const Money(100, 'COP'));
      final open = balance(
        BalanceFilter.cash,
        period: Period(start: LocalDate(2026, 3, 1)),
        movements: [movement(date: LocalDate(2026, 4, 1), amount: 40)],
      );
      expect(open.balance, const Money(60, 'COP'));
    });

    test('counts an account from its opening date', () {
      final later = cash.copyWith(openingDate: LocalDate(2026, 4, 2));
      expect(
        balance(BalanceFilter.cash, of: [later]).carryOver,
        const Money(0, 'COP'),
      );
      final during = cash.copyWith(openingDate: LocalDate(2026, 3, 15));
      expect(
        balance(BalanceFilter.cash, of: [during]).carryOver,
        const Money(100, 'COP'),
      );
    });

    test('moves the kept sides of a transfer, not pending income', () {
      final result = balance(
        BalanceFilter.cash,
        movements: [
          movement(
            type: MovementType.transfer,
            accountId: 2,
            toAccountId: 1,
            amount: 50,
            toAmount: 50,
          ),
          movement(
            type: MovementType.transfer,
            toAccountId: 2,
            amount: 20,
            toAmount: 20,
          ),
          movement(type: MovementType.income, amount: 900, isPending: true),
          movement(type: MovementType.adjustment, amount: -5),
        ],
      );
      expect(result.balance, const Money(125, 'COP'));
      final both = balance(
        BalanceFilter.both,
        movements: [
          movement(
            type: MovementType.transfer,
            accountId: 2,
            toAccountId: 1,
            amount: 50,
            toAmount: 50,
          ),
        ],
      );
      expect(both.balance, const Money(330, 'COP'));
    });
  });

  group('HomeFilter', () {
    final expense = movement(accountId: 2);
    final fromCash = movement(); // Of the cash account.
    final toCash = movement(
      type: MovementType.transfer,
      accountId: 2,
      toAccountId: 1,
    );

    test('Both keeps every movement', () {
      expect(BalanceFilter.both.keepsMovement(expense, accounts), isTrue);
      expect(
        BalanceFilter.both.keepsMovement(movement(accountId: 99), []),
        isTrue,
      );
    });

    test('keeps the movements of a kept account', () {
      expect(BalanceFilter.cash.keepsMovement(fromCash, accounts), isTrue);
      expect(BalanceFilter.cash.keepsMovement(expense, accounts), isFalse);
      expect(BalanceFilter.bank.keepsMovement(expense, accounts), isTrue);
      expect(BalanceFilter.bank.keepsMovement(fromCash, accounts), isFalse);
    });

    test('keeps a transfer when either side is kept', () {
      expect(BalanceFilter.cash.keepsMovement(toCash, accounts), isTrue);
      expect(BalanceFilter.bank.keepsMovement(toCash, accounts), isTrue);
    });

    test('drops a movement of an unknown account', () {
      expect(
        BalanceFilter.cash.keepsMovement(movement(accountId: 99), accounts),
        isFalse,
      );
    });
  });
}
