part of 'movement_form_cubit.dart';

enum MovementFormStatus { loading, editing, saving, saved, deleted, notFound }

/// What the foot of the quick entry shows, in the same place: the
/// category grid or the keypad.
enum EntryPanel { categories, keypad }

@freezed
abstract class MovementFormState with _$MovementFormState {
  const factory({
    @Default(MovementFormStatus.loading) MovementFormStatus status,

    /// The stored movement when editing; `null` when creating.
    Movement? original,
    @Default(MovementType.expense) MovementType type,
    int? categoryId,
    int? accountId,
    @Default(AmountInput()) AmountInput amount,

    /// A prefilled amount is replaced by the first digit typed.
    @Default(false) bool amountSelected,
    String? payeeName,
    @Default('') String note,
    LocalDate? date,
    @Default(false) bool startsPeriod,

    /// Whether the user set "Starts period"; then the date no longer
    /// changes it.
    @Default(false) bool startsPeriodTouched,

    /// A pending movement shows "Confirm" instead of "Save" (RF-06).
    @Default(false) bool isPending,
    @Default(<Account>[]) List<Account> accounts,
    @Default(<Category>[]) List<Category> categories,
    @Default(<Currency>[]) List<Currency> currencies,
    @Default(<Payee>[]) List<Payee> payees,

    /// Every debt with its status.
    @Default(<DebtWithStatus>[]) List<DebtWithStatus> debts,

    /// The expense pays a debt I owe (the grid's Debt payment, RF-09): it
    /// asks for the debt instead of the payee, and for its own category.
    @Default(false) bool payingDebt,

    /// Whether the user picked the category; then the debt no longer does.
    @Default(false) bool categoryTouched,

    /// The debt picked; `null` with [newDebt] or before picking.
    int? debtId,

    /// The movement creates its debt (RF-09).
    @Default(false) bool newDebt,

    /// Whether the user picked the debt; then the payee no longer does.
    @Default(false) bool debtTouched,

    /// What a loan received leaves pending; the amount when empty.
    @Default('') String debtPendingText,
    @Default(<MovementError>{}) Set<MovementError> errors,
    @Default(false) bool showErrors,

    /// Last failure of a save or delete, shown once by the UI.
    Failure? failure,

    /// The template that repeats the movement, when known (RF-06).
    int? templateId,

    /// Asks the page to open a template's form on top; cleared once it
    /// closes.
    RecurringRequest? recurring,

    /// Whether [saveOnPick] goes on to make the movement recurring.
    @Default(false) bool makeRecurring,

    /// Notes already written, to suggest them.
    @Default(<NoteUse>[]) List<NoteUse> noteUses,
    @Default(EntryPanel.keypad) EntryPanel panel,

    /// Save was tapped without a category: picking one saves.
    @Default(false) bool saveOnPick,

    /// Whether the user picked the account; then a category no longer
    /// does.
    @Default(false) bool accountTouched,
  }) = _MovementFormState;

  const new _();

  bool get isEditing => original != null;

  Category? get category => categories.byId(categoryId);

  bool get isSalary => category?.role == CategoryRole.salary;

  Account? get account => accounts.byId(accountId);

  Currency? get currency {
    final code = account?.currencyCode;
    return currencies.where((c) => c.code == code).firstOrNull;
  }

  CurrencyFormat get format => currency?.format ?? CurrencyFormat.cop;

  /// Active accounts, pockets included, plus the stored account of an
  /// edited movement even if it is archived now.
  List<Account> get accountOptions => [
    for (final a in accounts)
      if (!a.isArchived || a.id == original?.accountId) a,
  ];

  /// Active categories of the movement's type, plus the stored one. Debt
  /// payment is not one of them but a way to record an expense.
  List<Category> get categoryOptions {
    final categoryType = type == MovementType.income
        ? CategoryType.income
        : CategoryType.expense;
    return [
      for (final c in categories)
        if (c.type == categoryType &&
                !c.isArchived &&
                c.role != CategoryRole.debtPayment ||
            c.id == original?.categoryId)
          c,
    ];
  }

  /// Type of the debt the movement works with, if any (RF-09).
  DebtType? get debtType => DebtRules.typeOf(category, paysDebt: payingDebt);

  /// A loan received always creates its debt; it shows no picker.
  bool get alwaysNewDebt =>
      _hadNoDebt && category?.role == CategoryRole.loanReceived;

  /// A loan given may create its debt instead of adding to one.
  bool get mayCreateDebt =>
      _hadNoDebt && category?.role == CategoryRole.loanGiven;

  /// A stored movement that already has its debt never creates another.
  bool get _hadNoDebt => original?.debtId == null;

  /// The movement creates its debt: always for a loan received.
  bool get createsDebt => alwaysNewDebt || (mayCreateDebt && newDebt);

  /// Debts of the category's type in the account's currency that are still
  /// open, plus the stored one.
  List<DebtWithStatus> get debtOptions {
    final type = debtType;
    if (type == null) return const [];
    return [
      for (final line in debts)
        if (line.debt.type == type &&
            line.debt.currencyCode == account?.currencyCode &&
            (!line.status.isPaidOff || line.debt.id == original?.debtId))
          line,
    ];
  }

  DebtWithStatus? get debt =>
      debts.where((d) => d.debt.id == debtId).firstOrNull;

  /// A movement on an existing debt takes the debt's payee.
  bool get showsPayee => debtType == null || createsDebt;

  /// What the form tells the save about its debt.
  DebtChoice? get debtChoice {
    if (debtType == null) return null;
    if (createsDebt) {
      final pending = debtPendingText.trim().isEmpty
          ? null
          : AmountParser.parse(debtPendingText, format);
      return NewDebt(initialPending: pending);
    }
    final id = debtId;
    return id == null ? null : ExistingDebt(id);
  }

  /// The stored payee typed, or the debt's.
  int? get payeeId {
    if (!showsPayee) return debt?.debt.payeeId;
    final key = TextNormalizer.key(payeeName ?? '');
    return payees.where((p) => p.key == key).firstOrNull?.id;
  }

  /// Notes to suggest for what is [typed]: the payee's, then the
  /// category's.
  List<String> noteOptions(String typed) => NoteSuggestions.of(
    noteUses,
    typed: typed,
    payeeId: payeeId,
    categoryId: categoryId,
  );

  /// Payee names that match what is typed (RF-07).
  List<String> payeeOptions(String typed) {
    final key = TextNormalizer.key(typed);
    if (key.isEmpty) return const [];
    return [
      for (final p in payees)
        if (p.key.contains(key)) p.name,
    ];
  }

  /// The amount once evaluated, when it has operations.
  int? get result => amount.hasOperator ? amount.evaluate(format) : null;
}
