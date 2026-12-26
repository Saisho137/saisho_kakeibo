import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/pillar.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';

/// Writes the movements as a table for a spreadsheet.
///
/// Amounts are signed with what they change in their account, without
/// thousands separators. With a decimal comma the columns are separated by
/// semicolons, as spreadsheets expect where the comma is decimal.
class MovementsCsv {
  new({
    required List<Account> accounts,
    required List<Category> categories,
    required List<Pillar> pillars,
    required List<Payee> payees,
    required List<Debt> debts,
    required List<Currency> currencies,
    required this.decimalSeparator,
  }) : _accounts = {for (final a in accounts) a.id: a},
       _categories = {for (final c in categories) c.id: c},
       _pillars = {for (final p in pillars) p.id: p.name},
       _debts = {for (final d in debts) d.id: d},
       _payees = {for (final p in payees) p.id: p.name},
       _decimals = {for (final c in currencies) c.code: c.format.decimals};

  final Map<int, Account> _accounts;
  final Map<int, Category> _categories;
  final Map<int, String> _pillars;
  final Map<int, Debt> _debts;
  final Map<int, String> _payees;
  final Map<String, int> _decimals;
  final String decimalSeparator;

  static const List<String> header = [
    'Date',
    'Type',
    'Category',
    'Pillar',
    'Account',
    'Amount',
    'Currency',
    'To account',
    'To amount',
    'To currency',
    'Entity',
    'Note',
    'Pending',
    'Debt',
  ];

  String get _separator => decimalSeparator == ',' ? ';' : ',';

  /// The byte order mark tells Excel that the accents are UTF-8.
  String write(List<Movement> movements) => [
    '\uFEFF${header.join(_separator)}',
    for (final movement in movements) _row(movement).join(_separator),
    '',
  ].join('\r\n');

  List<String> _row(Movement movement) {
    final account = _accounts[movement.accountId];
    final to = _accounts[movement.toAccountId];
    final category = _categories[movement.categoryId];
    final debt = _debts[movement.debtId];
    final pillarId = category?.role == CategoryRole.debtPayment
        ? debt?.pillarId
        : category?.pillarId;
    final amount = switch (movement.type) {
      MovementType.income || MovementType.adjustment => movement.amount,
      MovementType.expense || MovementType.transfer => -movement.amount,
    };
    return [
      '${movement.date}',
      switch (movement.type) {
        MovementType.income => 'Income',
        MovementType.expense => 'Expense',
        MovementType.transfer => 'Transfer',
        MovementType.adjustment => 'Balance adjustment',
      },
      _text(category?.name),
      _text(_pillars[pillarId]),
      _text(account?.name),
      _amount(amount, account),
      _text(account?.currencyCode),
      _text(to?.name),
      if (to == null) '' else _amount(movement.toAmount ?? movement.amount, to),
      _text(to?.currencyCode),
      _text(_payees[movement.payeeId]),
      _text(movement.note),
      if (movement.isPending) 'Yes' else 'No',
      _text(debt?.name),
    ];
  }

  String _amount(int minor, Account? account) {
    final decimals = _decimals[account?.currencyCode] ?? 0;
    final digits = minor.abs().toString().padLeft(decimals + 1, '0');
    final end = digits.length - decimals;
    final sign = minor < 0 ? '-' : '';
    if (decimals == 0) return '$sign$digits';
    return '$sign${digits.substring(0, end)}$decimalSeparator'
        '${digits.substring(end)}';
  }

  static final RegExp _formula = RegExp(r'^[=+\-@\t\r]');
  static final RegExp _special = RegExp('[,;"\r\n]');

  /// Quotes what would break the table. A text that a spreadsheet would run
  /// as a formula gets an apostrophe, which makes it plain text.
  static String _text(String? value) {
    if (value == null) return '';
    final safe = _formula.hasMatch(value) ? "'$value" : value;
    return _special.hasMatch(safe) ? '"${safe.replaceAll('"', '""')}"' : safe;
  }
}
