import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/backup/domain/services/movements_csv.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/category_fixtures.dart';
import '../../../helpers/debt_fixtures.dart';

void main() {
  final date = LocalDate(2026, 12, 24);

  List<String> rows(List<Movement> movements, {String decimal = ','}) {
    final csv = MovementsCsv(
      accounts: [
        account(id: 1, name: 'Bank'),
        account(id: 2, name: 'Dollars; US', currencyCode: 'USD'),
      ],
      categories: [
        category(id: 1, name: 'Food', pillarId: pillars.first.id),
        category(id: 2, name: 'Debts', role: CategoryRole.debtPayment),
      ],
      pillars: pillars,
      debts: [debt(name: 'Car loan')],
      payees: const [Payee(id: 1, name: 'Café "Uno"', key: 'cafe')],
      currencies: const [
        Currency(code: 'COP', symbol: r'$', format: CurrencyFormat.cop),
        Currency(code: 'USD', symbol: r'US$', format: CurrencyFormat.usd),
      ],
      decimalSeparator: decimal,
    ).write(movements);
    expect(csv, startsWith('\uFEFFDate'));
    expect(csv, endsWith('\r\n'));
    return csv.substring(1).trimRight().split('\r\n');
  }

  test('an expense, with its pillar and quoted text', () {
    final [header, row] = rows([
      Movement(
        type: MovementType.expense,
        date: date,
        accountId: 1,
        amount: 25000,
        categoryId: 1,
        payeeId: 1,
        note: 'Lunch',
        isPending: true,
      ),
    ]);

    expect(header.split(';'), MovementsCsv.header);
    expect(
      row,
      '2026-12-24;Expense;Food;${pillars.first.name};Bank;-25000;COP;;;;'
      '"Café ""Uno""";Lunch;Yes;',
    );
  });

  test('a debt payment names its debt and has its category pillar', () {
    Movement payment(int categoryId) => Movement(
      type: MovementType.expense,
      date: date,
      accountId: 1,
      amount: 5,
      categoryId: categoryId,
      debtId: 1,
    );
    final [_, own, old] = rows([payment(1), payment(2)]);

    expect(own, contains(';Food;${pillars.first.name};'));
    expect(own, endsWith(';No;Car loan'));
    // One of the Debt payment category still takes its debt's pillar.
    expect(old, contains(';Debts;${pillars.first.name};'));
  });

  test('a transfer between currencies has both amounts', () {
    expect(
      rows([
        Movement(
          type: MovementType.transfer,
          date: date,
          accountId: 1,
          amount: 4000000,
          toAccountId: 2,
          toAmount: 100005,
        ),
      ]).last,
      '2026-12-24;Transfer;;;Bank;-4000000;COP;"Dollars; US";1000,05;USD;;;No;',
    );
  });

  test('a decimal point separates the columns with commas', () {
    expect(
      rows(decimal: '.', [
        Movement(
          type: MovementType.income,
          date: date,
          accountId: 2,
          amount: 5,
        ),
        Movement(
          type: MovementType.adjustment,
          date: date,
          accountId: 2,
          amount: -150,
        ),
      ]).skip(1),
      [
        '2026-12-24,Income,,,"Dollars; US",0.05,USD,,,,,,No,',
        '2026-12-24,Balance adjustment,,,"Dollars; US",-1.50,USD,,,,,,No,',
      ],
    );
  });

  test('a note is never run as a formula', () {
    expect(
      rows([
        Movement(
          type: MovementType.income,
          date: date,
          accountId: 1,
          amount: 1,
          note: '=HYPERLINK("x")',
        ),
      ]).last,
      contains('"\'=HYPERLINK(""x"")"'),
    );
  });
}
