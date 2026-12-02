import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/icons/color_variants.dart';
import 'package:saisho_kakeibo/core/icons/icon_catalog.dart';
import 'package:saisho_kakeibo/features/categories/data/models/category_row_mapper.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/categories_x.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';

/// The four pillars (RF-02) and the default categories (RF-13): core ones
/// with their role, and custom ones the user can delete. Names are the ones
/// of "Nombres en la app" in the vault.
abstract final class CategoriesSeed {
  /// Pillar names and colors, in display order.
  static const List<(String, Color)> pillars = [
    ('Survival', Color(0xFF5E9CC8)),
    ('Leisure', Color(0xFFE07C9E)),
    ('Culture', Color(0xFF9C82B4)),
    ('Extras', Color(0xFFD29B20)),
  ];

  /// Index in [pillars] of each default custom expense.
  static const int _survival = 0;
  static const int _leisure = 1;
  static const int _culture = 2;
  static const int _extras = 3;

  static const List<_Seed> _categories = [
    // Income
    _Seed(CategoryType.income, 'Salary', 'work', CategoryRole.salary),
    _Seed(CategoryType.income, 'Bonus', 'redeem'),
    _Seed(CategoryType.income, 'Returns', 'trending_up'),
    _Seed(
      CategoryType.income,
      'Loan received',
      'request_quote',
      CategoryRole.loanReceived,
    ),
    _Seed(
      CategoryType.income,
      'Loan repaid',
      'price_check',
      CategoryRole.loanRepaid,
    ),
    _Seed(
      CategoryType.income,
      'Other income',
      'attach_money',
      CategoryRole.otherIncome,
    ),
    // Expense
    // Monefy's expenses, in its alphabetical order, with its icons and
    // colors (10g).
    _Seed(CategoryType.expense, 'Bills', 'sell', null, _survival),
    _Seed(CategoryType.expense, 'Car', 'directions_car', null, _survival),
    _Seed(CategoryType.expense, 'Clothes', 'checkroom', null, _leisure),
    _Seed(CategoryType.expense, 'Communications', 'call', null, _survival),
    _Seed(CategoryType.expense, 'Eating out', 'restaurant', null, _leisure),
    _Seed(CategoryType.expense, 'Education', 'school', null, _culture),
    _Seed(CategoryType.expense, 'Entertainment', 'local_bar', null, _leisure),
    _Seed(CategoryType.expense, 'Food', 'shopping_basket', null, _survival),
    _Seed(CategoryType.expense, 'Gifts', 'card_giftcard', null, _extras),
    _Seed(CategoryType.expense, 'Health', 'device_thermostat', null, _survival),
    _Seed(CategoryType.expense, 'House', 'home', null, _survival),
    _Seed(CategoryType.expense, 'PC', 'devices', null, _leisure),
    _Seed(CategoryType.expense, 'Pets', 'pets', null, _survival),
    _Seed(CategoryType.expense, 'Sports', 'sports_soccer', null, _leisure),
    _Seed(CategoryType.expense, 'Taxi', 'local_taxi', null, _survival),
    _Seed(CategoryType.expense, 'Toiletry', 'soap', null, _survival),
    _Seed(CategoryType.expense, 'Transport', 'train', null, _survival),
    _Seed(CategoryType.expense, 'Interest & fees', 'percent', null, _extras),
    _Seed(
      CategoryType.expense,
      'Debt payment',
      'receipt_long',
      CategoryRole.debtPayment,
    ),
    _Seed(
      CategoryType.expense,
      'Loan given',
      'handshake',
      CategoryRole.loanGiven,
    ),
    _Seed(
      CategoryType.expense,
      'Uncategorized',
      IconCatalog.fallbackKey,
      CategoryRole.uncategorized,
    ),
    // Transfer
    _Seed(CategoryType.transfer, 'Savings', 'savings', CategoryRole.savings),
    _Seed(
      CategoryType.transfer,
      'Savings withdrawal',
      'account_balance_wallet',
      CategoryRole.savingsWithdrawal,
    ),
    _Seed(
      CategoryType.transfer,
      'Investing',
      'trending_up',
      CategoryRole.investing,
    ),
    _Seed(
      CategoryType.transfer,
      'Investment withdrawal',
      'trending_down',
      CategoryRole.investmentWithdrawal,
    ),
    _Seed(
      CategoryType.transfer,
      'Card payment',
      'credit_card',
      CategoryRole.cardPayment,
    ),
    _Seed(
      CategoryType.transfer,
      'Cash advance',
      'local_atm',
      CategoryRole.cashAdvance,
    ),
    _Seed(
      CategoryType.transfer,
      'Cash withdrawal',
      'payments',
      CategoryRole.cashWithdrawal,
    ),
    _Seed(
      CategoryType.transfer,
      'Currency exchange',
      'currency_exchange',
      CategoryRole.currencyExchange,
    ),
    _Seed(
      CategoryType.transfer,
      'Between accounts',
      'swap_horiz',
      CategoryRole.betweenAccounts,
    ),
  ];

  /// Default categories, given the ids of [pillars] in order. Colors are
  /// the icon's suggested one, or a close free variant inside each type.
  static List<Category> categories(List<int> pillarIds) {
    final result = <Category>[];
    for (final seed in _categories) {
      final role = seed.role ?? CategoryRole.custom;
      final suggested = IconCatalog.resolve(seed.iconKey).color;
      final inUse = result.colorsInUse(seed.type).map(Color.new);
      result.add(
        Category(
          type: seed.type,
          role: role,
          name: seed.name,
          iconKey: seed.iconKey,
          color: ColorVariants.closestFree(suggested, inUse).toARGB32(),
          pillarId: switch (seed.pillar) {
            final index? => pillarIds[index],
            null => null,
          },
          defaultName: role.isCore ? seed.name : null,
          defaultIconKey: role.isCore ? seed.iconKey : null,
          sortOrder: result.nextSortOrder(seed.type),
        ),
      );
    }
    return result;
  }

  /// Adds, last in their type, the core categories an older install
  /// lacks: a role that came later, such as Other income (10i).
  static Future<void> ensureCore(AppDatabase db) async {
    final dao = db.categoryDao;
    final existing = [for (final row in await dao.getAll()) row.toEntity()];
    for (final seed in _categories) {
      final role = seed.role;
      if (role == null || existing.byRole(role) != null) continue;
      final suggested = IconCatalog.resolve(seed.iconKey).color;
      final inUse = existing.colorsInUse(seed.type).map(Color.new);
      final category = Category(
        type: seed.type,
        role: role,
        name: seed.name,
        iconKey: seed.iconKey,
        color: ColorVariants.closestFree(suggested, inUse).toARGB32(),
        defaultName: seed.name,
        defaultIconKey: seed.iconKey,
        sortOrder: existing.nextSortOrder(seed.type),
      );
      final id = await dao.create(category.toInsertCompanion());
      existing.add(category.copyWith(id: id));
    }
  }

  static Future<void> insert(AppDatabase db) async {
    final dao = db.categoryDao;
    final pillarIds = [
      for (final (index, (name, color)) in pillars.indexed)
        await dao.createPillar(
          PillarsCompanion.insert(
            name: name,
            color: color.toARGB32(),
            sortOrder: index,
          ),
        ),
    ];
    for (final category in categories(pillarIds)) {
      await dao.create(category.toInsertCompanion());
    }
  }
}

final class _Seed {
  const new(this.type, this.name, this.iconKey, [this.role, this.pillar]);

  final CategoryType type;
  final String name;
  final String iconKey;
  final CategoryRole? role;
  final int? pillar;
}
