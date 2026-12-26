part of 'recurring_cubit.dart';

enum RecurringStatus { loading, success, failure }

@freezed
abstract class RecurringState with _$RecurringState {
  const factory({
    @Default(RecurringStatus.loading) RecurringStatus status,

    /// Every stream's latest value; `null` until it arrives.
    List<RecurringTemplate>? templates,
    List<Account>? accounts,
    List<Category>? categories,
    List<Payee>? payees,
    @Default(<Currency>[]) List<Currency> currencies,

    /// Last failure of an action, shown once by the UI.
    Failure? failure,
  }) = _RecurringState;

  const new _();

  Account? accountOf(int? id) => accounts?.byId(id);

  Category? categoryOf(RecurringTemplate template) =>
      categories?.byId(template.categoryId);

  Payee? payeeOf(RecurringTemplate template) =>
      payees?.where((p) => p.id == template.payeeId).firstOrNull;

  /// The templates by type (incomes, transfers, expenses) and, inside each
  /// one, by category, both the categories and their templates from A to Z.
  List<(MovementType, List<(Category?, List<RecurringTemplate>)>)> get groups {
    String nameOf(RecurringTemplate t) => TextNormalizer.key(
      '${payeeOf(t)?.name ?? ''} ${t.note ?? ''} '
      '${accountOf(t.toAccountId)?.name ?? ''}',
    );
    String categoryName(RecurringTemplate t) =>
        TextNormalizer.key(categoryOf(t)?.name ?? '');
    final sorted = [...?templates]
      ..sort((a, b) {
        final byCategory = categoryName(a).compareTo(categoryName(b));
        if (byCategory != 0) return byCategory;
        final byName = nameOf(a).compareTo(nameOf(b));
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });
    return [
      for (final type in const [
        MovementType.income,
        MovementType.transfer,
        MovementType.expense,
      ])
        if (sorted.where((t) => t.type == type).toList() case final ofType
            when ofType.isNotEmpty)
          (
            type,
            [
              for (final id in {for (final t in ofType) t.categoryId})
                (
                  categories?.byId(id),
                  [
                    for (final t in ofType)
                      if (t.categoryId == id) t,
                  ],
                ),
            ],
          ),
    ];
  }

  Currency? currencyOf(RecurringTemplate template) {
    final code = accountOf(template.accountId)?.currencyCode;
    return currencies.where((c) => c.code == code).firstOrNull;
  }
}
