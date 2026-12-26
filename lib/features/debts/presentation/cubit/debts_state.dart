part of 'debts_cubit.dart';

enum DebtsStatus { loading, success, failure }

/// A debt with where it stands.
typedef DebtLine = ({Debt debt, DebtStatus status});

@freezed
abstract class DebtsState with _$DebtsState {
  const factory({
    @Default(DebtsStatus.loading) DebtsStatus status,

    /// Every stream's latest value; `null` until it arrives.
    List<Debt>? debts,
    List<Movement>? movements,
    List<Account>? accounts,
    Map<int, int>? balances,
    @Default(<Currency>[]) List<Currency> currencies,
    AppSettings? settings,

    /// Currency picked on the screen; the main one until then.
    String? selectedCurrencyCode,
    Failure? failure,
  }) = _DebtsState;

  const new _();

  String? get currencyCode =>
      selectedCurrencyCode ?? settings?.mainCurrencyCode;

  Currency? get currency =>
      currencies.where((c) => c.code == currencyCode).firstOrNull;

  /// Currencies of the debts and the active accounts, plus the shown one.
  List<Currency> get currencyOptions {
    final codes = {
      ?currencyCode,
      for (final d in debts ?? const <Debt>[]) d.currencyCode,
      for (final a in accounts ?? const <Account>[])
        if (!a.isArchived) a.currencyCode,
    };
    return [
      for (final c in currencies)
        if (codes.contains(c.code)) c,
    ];
  }

  List<DebtLine> _lines(DebtType type) => [
    for (final debt in debts ?? const <Debt>[])
      if (debt.type == type && debt.currencyCode == currencyCode)
        (debt: debt, status: DebtStatus.of(debt, movements ?? const [])),
  ];

  /// Debts of [type] still open, in the shown currency.
  List<DebtLine> active(DebtType type) => [
    for (final line in _lines(type))
      if (!line.status.isPaidOff) line,
  ];

  List<DebtLine> paidOff(DebtType type) => [
    for (final line in _lines(type))
      if (line.status.isPaidOff) line,
  ];

  /// What was paid on the active debts I owe.
  int get totalPaid =>
      active(DebtType.iOwe).fold(0, (sum, line) => sum + line.status.paid);

  /// What is left on the active debts owed to me.
  int get totalPending =>
      active(DebtType.owedToMe)
          .fold(0, (sum, line) => sum + line.status.pending);

  /// Active credit cards of the shown currency with their balance (RF-09:
  /// they are accounts, shown here read only).
  List<(Account, int)> get cards => [
    for (final a in accounts ?? const <Account>[])
      if (a.type == AccountType.creditCard &&
          !a.isArchived &&
          a.currencyCode == currencyCode)
        (a, balances?[a.id] ?? a.openingBalance),
  ];
}
