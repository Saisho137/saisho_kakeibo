import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/accounts_x.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';

/// The quick menu's filter of the whole Home (RF-17): *Cash* keeps the cash
/// accounts and *Bank* the rest, pockets included.
extension HomeFilter on BalanceFilter {
  bool keeps(Account account) => switch (this) {
    BalanceFilter.both => true,
    BalanceFilter.cash => account.type == AccountType.cash,
    BalanceFilter.bank => account.type != AccountType.cash,
  };

  /// Whether [movement] is of a kept account. A transfer is when either
  /// side is, since it moves money in or out of them.
  bool keepsMovement(Movement movement, List<Account> accounts) {
    if (this == BalanceFilter.both) return true;
    bool kept(int? id) => switch (accounts.byId(id)) {
      final account? => keeps(account),
      null => false,
    };
    return kept(movement.accountId) || kept(movement.toAccountId);
  }
}

/// The Balance of a period with what it carried over from before it
/// (RF-17), as Monefy's *Carry over*.
typedef PeriodBalance = ({Money carryOver, Money balance});

/// The Home Balance of [period] (RF-17): what the accounts in the Balance
/// in [currencyCode], narrowed by the quick menu's [filter], hold at its
/// end. Its carry over is what they held as it started, with
/// the opening balance of any account opened by its end, so that
/// the carry over plus the period's movements make the Balance. Each
/// movement moves them as the account balances count it: a pending
/// income does not until confirmed. Without [carryOver], the period
/// starts from nothing: its Balance is only its own movements.
PeriodBalance homeBalance({
  required List<Account> accounts,
  required Iterable<Movement> movements,
  required String currencyCode,
  required BalanceFilter filter,
  required Period period,
  bool carryOver = true,
}) {
  final end = period.end;
  bool byEnd(LocalDate date) => end == null || !date.isAfter(end);
  final kept = {
    for (final a in accounts)
      if (a.includeInBalance &&
          a.currencyCode == currencyCode &&
          filter.keeps(a))
        a.id,
  };
  var carried = 0;
  var during = 0;
  for (final a in accounts) {
    if (carryOver && kept.contains(a.id) && byEnd(a.openingDate)) {
      carried += a.openingBalance;
    }
  }
  for (final m in movements) {
    if (!byEnd(m.date)) continue;
    final effect = _effect(m, kept);
    if (m.date.isBefore(period.start)) {
      if (carryOver) carried += effect;
    } else {
      during += effect;
    }
  }
  return (
    carryOver: Money(carried, currencyCode),
    balance: Money(carried + during, currencyCode),
  );
}

/// What [m] moves in or out of the [kept] accounts.
int _effect(Movement m, Set<int> kept) => {
  m.accountId,
  ?m.toAccountId,
}.where(kept.contains).fold(0, (sum, id) => sum + m.effectOn(id));
