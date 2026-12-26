import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/money/amount_input.dart';
import 'package:saisho_kakeibo/core/money/amount_parser.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/text/text_normalizer.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/accounts_x.dart';
import 'package:saisho_kakeibo/features/accounts/domain/usecases/get_accounts.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/categories_x.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/categories/domain/usecases/get_categories.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/debts/domain/rules/debt_rules.dart';
import 'package:saisho_kakeibo/features/debts/domain/services/debt_payment_category.dart';
import 'package:saisho_kakeibo/features/debts/domain/usecases/get_debt_statuses.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/debt_choice.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement_draft.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/domain/services/note_suggestions.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/get_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/get_note_uses.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/get_payees.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/prefill_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_recurring_movement.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';
import 'package:saisho_kakeibo/features/periods/domain/usecases/suggest_period_start.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_request.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/delete_recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/find_movement_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';
import 'package:saisho_kakeibo/features/settings/domain/usecases/get_currencies.dart';

part 'movement_form_cubit.freezed.dart';
part 'movement_form_state.dart';

/// The quick entry form of an income or expense, new or stored (RF-01).
class MovementFormCubit extends Cubit<MovementFormState> {
  new({
    required this._getAccounts,
    required this._getCategories,
    required this._getCurrencies,
    required this._getPayees,
    required this._getMovement,
    required this._prefill,
    required this._suggestPeriodStart,
    required this._saveMovement,
    required this._deleteMovement,
    required this._saveRecurring,
    required this._findTemplate,
    required this._deleteTemplate,
    required this._getNoteUses,
    required this._getDebts,
  }) : super(const MovementFormState());

  final GetAccounts _getAccounts;
  final GetCategories _getCategories;
  final GetCurrencies _getCurrencies;
  final GetPayees _getPayees;
  final GetMovement _getMovement;
  final PrefillMovement _prefill;
  final SuggestPeriodStart _suggestPeriodStart;
  final SaveMovement _saveMovement;
  final DeleteMovement _deleteMovement;
  final SaveRecurringMovement _saveRecurring;
  final FindMovementTemplate _findTemplate;
  final DeleteRecurringTemplate _deleteTemplate;
  final GetNoteUses _getNoteUses;
  final GetDebtStatuses _getDebts;

  /// Days between period starts, from Settings.
  int _minDays = 21;

  /// Starts a movement of [type] from a [categoryId] or a [payeeId], or
  /// loads the movement [id] to edit it. [debtId] starts the payment of
  /// that debt, with its installment ("Pay", RF-09).
  Future<void> load({
    MovementType type = MovementType.expense,
    int? categoryId,
    int? payeeId,
    int? debtId,
    int? id,
    int minDays = 21,
  }) async {
    _minDays = minDays;
    final List<Account> accounts;
    final List<Category> categories;
    final List<Currency> currencies;
    final List<Payee> payees;
    switch ((
      await _getAccounts(const NoParams()),
      await _getCategories(const NoParams()),
      await _getCurrencies(const NoParams()),
      await _getPayees(const NoParams()),
    )) {
      case (
        Ok(value: final a),
        Ok(value: final c),
        Ok(value: final cu),
        Ok(value: final p),
      ):
        (accounts, categories, currencies, payees) = (a, c, cu, p);
      case (Err(:final failure), _, _, _) ||
          (_, Err(:final failure), _, _) ||
          (_, _, Err(:final failure), _) ||
          (_, _, _, Err(:final failure)):
        emit(
          state.copyWith(status: MovementFormStatus.notFound, failure: failure),
        );
        return;
    }
    final debts = await _getDebts(const NoParams());
    final loaded = state.copyWith(
      accounts: accounts,
      categories: categories,
      currencies: currencies,
      payees: payees,
      debts: debts is Ok<List<DebtWithStatus>> ? debts.value : const [],
    );

    if (id != null) {
      final found = await _getMovement(id);
      final movement = found is Ok<Movement?> ? found.value : null;
      if (movement == null ||
          movement.type == MovementType.transfer ||
          movement.type == MovementType.adjustment) {
        emit(loaded.copyWith(status: MovementFormStatus.notFound));
        return;
      }
      final next = loaded.copyWith(
        original: movement,
        type: movement.type,
        categoryId: movement.categoryId,
        accountId: movement.accountId,
        date: movement.date,
        payeeName: payees
            .where((p) => p.id == movement.payeeId)
            .firstOrNull
            ?.name,
        note: movement.note ?? '',
        startsPeriod: movement.startsPeriod,
        isPending: movement.isPending,
        debtId: movement.debtId,
        debtTouched: movement.debtId != null,
        payingDebt: movement.debtId != null && _pays(movement, categories),
        templateId: movement.recurringTemplateId,
        noteUses: await _notesOf(movement.type),
      );
      emit(
        next.copyWith(
          status: MovementFormStatus.editing,
          amount: AmountInput.fromMinor(movement.amount, next.format),
        ),
      );
      return;
    }

    final paid = loaded.debts.where((d) => d.debt.id == debtId).firstOrNull;
    final pays = paid?.debt.iOwe ?? false;
    final ofDebt = paid == null
        ? categoryId
        : pays
        ? DebtPaymentCategory.lastOf(paid.status, categories)?.id
        : categories.byRole(CategoryRole.loanRepaid)?.id;
    final drafted = await _prefill(
      PrefillMovementParams(type: type, categoryId: ofDebt, payeeId: payeeId),
    );
    final draft = drafted is Ok<MovementDraft> ? drafted.value : null;
    final next = _withDebtDefaults(
      loaded.copyWith(
        type: type,
        payingDebt: pays,
        categoryId: pays ? ofDebt : draft?.categoryId ?? ofDebt,
        accountId: draft?.accountId,
        payeeName: pays ? null : draft?.payeeName,
        date: LocalDate.today(),
        debtId: paid?.debt.id,
        debtTouched: paid != null,
        noteUses: await _notesOf(type),
      ),
    );
    final amount = draft?.amount ?? paid?.debt.installment;
    emit(
      next.copyWith(
        status: MovementFormStatus.editing,
        // Without a category, the grid comes first (10i), but a payment
        // starts on its amount: Save asks for the category it lacks.
        panel: next.categoryId == null && !pays
            ? EntryPanel.categories
            : EntryPanel.keypad,
        amount: amount == null
            ? const AmountInput()
            : AmountInput.fromMinor(amount, next.format),
        amountSelected: amount != null,
      ),
    );
    await _suggestStart();
  }

  /// Without them the form only suggests no notes.
  Future<List<NoteUse>> _notesOf(MovementType type) async =>
      switch (await _getNoteUses(type)) {
        Ok(:final value) => value,
        Err() => const [],
      };

  /// A digit replaces a prefilled amount; an operator or `=` keeps it.
  void keyPressed(KeypadKey key) {
    final replace =
        state.amountSelected && !key.isOperator && key != KeypadKey.equals;
    final base = replace ? const AmountInput() : state.amount;
    _change(
      state.copyWith(
        amount: key == KeypadKey.backspace && replace
            ? base
            : base.press(key, state.format),
        amountSelected: false,
      ),
    );
  }

  /// Shows the category grid in the keypad's place.
  void showCategories() => emit(state.copyWith(panel: EntryPanel.categories));

  /// Shows the keypad again; Save no longer waits for a category.
  void showKeypad() => emit(
    state.copyWith(
      panel: EntryPanel.keypad,
      saveOnPick: false,
      makeRecurring: false,
    ),
  );

  /// A category of the grid: a new movement takes the account (unless the
  /// user picked one) and the payee (unless one is typed) of its last
  /// movement, and the keypad comes back. When Save was waiting for it, it
  /// saves, unless the category still asks for something (a debt).
  Future<void> categoryPicked(int id) async {
    final saving = state.saveOnPick;
    final recurring = state.makeRecurring;
    MovementDraft? draft;
    // A debt's payment takes them from its debt.
    if (!state.isEditing && !state.payingDebt) {
      final drafted = await _prefill(
        PrefillMovementParams(type: state.type, categoryId: id),
      );
      if (drafted case Ok(:final value)) draft = value;
    }
    categoryChanged(id);
    emit(state.copyWith(categoryTouched: true));
    _applyDraft(draft, payee: false);
    emit(
      state.copyWith(
        panel: EntryPanel.keypad,
        saveOnPick: false,
        makeRecurring: false,
      ),
    );
    await _suggestStart();
    if (!saving || _read(state).$2.isNotEmpty) return;
    await (recurring ? makeRecurring() : submit());
  }

  /// A payee found in the grid's search: its last category, account and
  /// amount (when none is typed), as the search of the old grid did (RF-08).
  Future<void> payeePicked(int payeeId) async {
    final drafted = await _prefill(
      PrefillMovementParams(type: state.type, payeeId: payeeId),
    );
    if (drafted case Err()) return;
    final draft = (drafted as Ok<MovementDraft>).value;
    if (draft.categoryId case final id?) categoryChanged(id);
    _applyDraft(draft, payee: true);
    final amount = draft.amount;
    if (amount != null && state.amount.isEmpty) {
      _change(
        state.copyWith(
          amount: AmountInput.fromMinor(amount, state.format),
          amountSelected: true,
        ),
      );
    }
    emit(
      state.copyWith(
        panel: state.categoryId == null
            ? EntryPanel.categories
            : EntryPanel.keypad,
        saveOnPick: false,
      ),
    );
    await _suggestStart();
  }

  /// A debt found in the grid's search: an expense pays it and an income
  /// collects it, with its installment (RF-09).
  void debtPicked(int debtId) {
    if (state.type == MovementType.income) {
      final repaid = state.categories.byRole(CategoryRole.loanRepaid);
      if (repaid == null) return;
      categoryChanged(repaid.id);
    } else {
      _payDebt();
    }
    debtChanged(debtId);
    showKeypad();
  }

  /// The grid's Debt payment: the form asks for the debt, and the category
  /// is the one the payment is for (RF-09).
  void debtPaymentPicked() {
    _payDebt();
    // The debt of the typed payee, or the only open one.
    if (state.debtId case final id?) debtChanged(id);
    showKeypad();
  }

  /// Back to an ordinary expense.
  void debtPaymentLeft() => _change(
    state.copyWith(
      payingDebt: false,
      debtId: null,
      debtTouched: false,
      newDebt: false,
      payeeName: null,
      categoryId: state.category?.role == CategoryRole.debtPayment
          ? null
          : state.categoryId,
    ),
  );

  /// Reloads the debts after one was added from the form, and picks it.
  Future<void> debtAdded() async {
    final known = {for (final d in state.debts) d.debt.id};
    switch ((
      await _getDebts(const NoParams()),
      await _getPayees(const NoParams()),
    )) {
      case (Ok(value: final debts), Ok(value: final payees)):
        emit(state.copyWith(debts: debts, payees: payees));
      case _:
        return;
    }
    final added = state.debtOptions
        .where((d) => !known.contains(d.debt.id))
        .firstOrNull;
    if (added != null) debtChanged(added.debt.id);
  }

  /// A category already picked stays as what the payment is for, unless
  /// it works with debts of its own.
  void _payDebt() {
    final category = state.category;
    final keeps = category != null && DebtRules.typeFor(category.role) == null;
    _change(
      _withDebtDefaults(
        state.copyWith(
          payingDebt: true,
          categoryId: keeps ? category.id : null,
          debtId: null,
          debtTouched: false,
          newDebt: false,
        ),
      ),
    );
  }

  /// Whether a movement with a debt is the payment of one I owe.
  static bool _pays(Movement movement, List<Category> categories) =>
      movement.type == MovementType.expense &&
      categories.byId(movement.categoryId)?.role != CategoryRole.loanGiven;

  /// Takes the account of [draft] unless the user picked one or it would
  /// read a typed amount in another currency; and its payee when [payee]
  /// or none is typed.
  void _applyDraft(MovementDraft? draft, {required bool payee}) {
    if (draft == null) return;
    final account = state.accounts.byId(draft.accountId);
    final keepsAmount =
        state.amount.isEmpty ||
        account?.currencyCode == state.account?.currencyCode;
    final takesAccount =
        !state.accountTouched && account != null && keepsAmount;
    final takesPayee = payee || (state.payeeName ?? '').trim().isEmpty;
    _change(
      _withDebtDefaults(
        state.copyWith(
          accountId: takesAccount ? account.id : state.accountId,
          payeeName: takesPayee && draft.payeeName != null
              ? draft.payeeName
              : state.payeeName,
        ),
      ),
    );
  }

  /// Reloads the categories after one was added from the grid ("+ Add")
  /// and picks it.
  Future<void> categoryAdded() async {
    final known = {for (final c in state.categories) c.id};
    final loaded = await _getCategories(const NoParams());
    if (loaded case Err()) return;
    final categories = (loaded as Ok<List<Category>>).value;
    emit(state.copyWith(categories: categories));
    final added = state.categoryOptions
        .where((c) => !known.contains(c.id))
        .firstOrNull;
    if (added != null) await categoryPicked(added.id);
  }

  /// Another category starts its debt choice over, except in a debt's
  /// payment, where it is only what the payment is for.
  void categoryChanged(int id) => _change(
    state.payingDebt
        ? state.copyWith(categoryId: id)
        : _withDebtDefaults(
            state.copyWith(
              categoryId: id,
              debtId: null,
              debtTouched: false,
              newDebt: false,
            ),
          ),
  );

  /// Picks the debt the movement pays, collects or adds to; `null` with a
  /// loan given creates a new one. A new movement takes its installment
  /// and, when it pays the debt, the category of its last payment.
  void debtChanged(int? id) {
    final picked = state.copyWith(
      debtId: id,
      newDebt: id == null,
      debtTouched: true,
    );
    final debt = picked.debt;
    final next =
        picked.payingDebt &&
            debt != null &&
            !state.categoryTouched &&
            (!state.isEditing || state.categoryId == null)
        ? picked.copyWith(
            categoryId:
                DebtPaymentCategory.lastOf(debt.status, state.categories)?.id ??
                state.categoryId,
          )
        : picked;
    final installment = next.debt?.debt.installment;
    final empty = state.amount.evaluate(state.format) ?? 0;
    _change(
      !state.isEditing && installment != null && empty == 0
          ? next.copyWith(
              amount: AmountInput.fromMinor(installment, next.format),
              amountSelected: true,
            )
          : next,
    );
  }

  void debtPendingChanged(String text) =>
      _change(state.copyWith(debtPendingText: text));

  /// An account in a currency with other decimals clears the amount, so it
  /// is never read with the wrong number of decimals.
  void accountChanged(int id) {
    final before = state.format.decimals;
    final next = state.copyWith(accountId: id, accountTouched: true);
    _change(
      next.format.decimals == before
          ? next
          : next.copyWith(amount: const AmountInput(), amountSelected: false),
    );
  }

  /// A loan given to someone who already owes adds to that debt unless the
  /// user picked another (RF-09).
  void payeeChanged(String name) =>
      _change(_withDebtDefaults(state.copyWith(payeeName: name)));

  /// Defaults of the debt choice: a loan given adds to the open debt of its
  /// payee, or creates one; a payment picks the debt of its payee (the debt
  /// itself, RF-09), or the single open one.
  static MovementFormState _withDebtDefaults(MovementFormState form) {
    if (form.debtTouched || form.original?.debtId != null) return form;
    final role = form.category?.role;
    final key = TextNormalizer.key(form.payeeName ?? '');
    final payee = form.payees.where((p) => p.key == key).firstOrNull;
    final ofPayee = form.debtOptions
        .where((d) => payee != null && d.debt.payeeId == payee.id)
        .firstOrNull;
    if (role == CategoryRole.loanGiven) {
      return form.copyWith(debtId: ofPayee?.debt.id, newDebt: ofPayee == null);
    }
    if (form.payingDebt ||
        (role != null && DebtRules.needsExistingDebt(role))) {
      final options = form.debtOptions;
      return form.copyWith(
        debtId:
            ofPayee?.debt.id ??
            (options.length == 1 ? options.single.debt.id : form.debtId),
      );
    }
    return form;
  }

  void noteChanged(String note) => _change(state.copyWith(note: note));

  Future<void> dateChanged(LocalDate date) async {
    _change(state.copyWith(date: date));
    if (!state.startsPeriodTouched) await _suggestStart();
  }

  void startsPeriodChanged({required bool value}) =>
      _change(state.copyWith(startsPeriod: value, startsPeriodTouched: true));

  /// Validates and saves. A pending movement is confirmed by saving it.
  Future<void> submit() async {
    // Without a category, Save brings the grid up: picking one saves.
    if (_waitsForCategory(makeRecurring: false)) return;
    final movement = _readOrShowErrors();
    if (movement == null) return;
    emit(state.copyWith(status: MovementFormStatus.saving, errors: {}));
    _saved(await _saveMovement(_paramsOf(movement)));
  }

  /// Asks the page for the template that repeats the movement (RF-06): the
  /// one it already has, or a new one started from it. Nothing is saved
  /// until that one is accepted.
  Future<void> makeRecurring() async {
    if (_waitsForCategory(makeRecurring: true)) return;
    if (state.templateId case final id?) {
      emit(state.copyWith(recurring: OpenTemplate(id)));
      return;
    }
    final movement = _readOrShowErrors();
    if (movement == null) return;
    // A payee typed for the first time (0) repeats nothing yet.
    final typed = (state.payeeName ?? '').trim().isNotEmpty;
    final seen = movement.copyWith(
      payeeId: state.payeeId ?? (state.showsPayee && typed ? 0 : null),
    );
    final known = await _templateOf(state.original) ?? await _templateOf(seen);
    emit(
      known == null
          ? state.copyWith(
              recurring: DraftTemplate(
                SaveRecurringTemplateParams(
                  RecurringTemplate.from(seen.copyWith(payeeId: state.payeeId)),
                  payeeName: state.showsPayee ? state.payeeName : null,
                ),
              ),
            )
          : state.copyWith(templateId: known, recurring: OpenTemplate(known)),
    );
  }

  /// The template's form closed: with a [template] accepted, both are
  /// saved; without one, the user is back on this form, where a template
  /// deleted meanwhile is let go.
  Future<void> recurringClosed(SaveRecurringTemplateParams? template) async {
    emit(state.copyWith(recurring: null));
    if (template == null) {
      final id = state.templateId;
      if (id == null) return;
      final movement = _read(state).$1 ?? state.original;
      final found = movement == null
          ? null
          : await _templateOf(movement.copyWith(recurringTemplateId: id));
      if (found == null) {
        emit(
          state.copyWith(
            templateId: null,
            original: state.original?.copyWith(recurringTemplateId: null),
          ),
        );
      }
      return;
    }
    final movement = _readOrShowErrors();
    if (movement == null) return;
    emit(state.copyWith(status: MovementFormStatus.saving, errors: {}));
    _saved(
      await _saveRecurring(
        SaveRecurringMovementParams(
          movement: _paramsOf(movement),
          template: template,
        ),
      ),
    );
  }

  /// Whether the stored movement repeats, to offer deleting its template
  /// with it.
  Future<bool> repeats() async {
    final id = await _templateOf(state.original);
    emit(state.copyWith(templateId: id));
    return id != null;
  }

  /// Deletes the movement and, with [alsoTemplate], what repeats it.
  Future<void> delete({bool alsoTemplate = false}) async {
    final id = state.original?.id;
    if (id == null) return;
    emit(state.copyWith(status: MovementFormStatus.saving));
    final templateId = state.templateId;
    var result = alsoTemplate && templateId != null
        ? await _deleteTemplate(templateId)
        : const Ok<void>(null);
    if (result is Ok) result = await _deleteMovement(id);
    emit(switch (result) {
      Ok() => state.copyWith(status: MovementFormStatus.deleted),
      Err(:final failure) => state.copyWith(
        status: MovementFormStatus.editing,
        failure: failure,
      ),
    });
  }

  Future<int?> _templateOf(Movement? movement) async {
    if (movement == null) return null;
    return switch (await _findTemplate(movement)) {
      Ok(:final value) => value?.id,
      Err() => null,
    };
  }

  bool _waitsForCategory({required bool makeRecurring}) {
    if (state.isEditing || state.categoryId != null) return false;
    emit(
      state.copyWith(
        panel: EntryPanel.categories,
        saveOnPick: true,
        makeRecurring: makeRecurring,
      ),
    );
    return true;
  }

  Movement? _readOrShowErrors() {
    final (movement, errors) = _read(state);
    if (movement != null && errors.isEmpty) return movement;
    emit(state.copyWith(errors: errors, showErrors: true));
    return null;
  }

  SaveMovementParams _paramsOf(Movement movement) => SaveMovementParams(
    movement,
    payeeName: state.showsPayee ? state.payeeName : null,
    debt: state.debtChoice,
  );

  void _saved(Result<int> result) => emit(switch (result) {
    Ok() => state.copyWith(status: MovementFormStatus.saved),
    Err(:final failure) => state.copyWith(
      status: MovementFormStatus.editing,
      failure: failure,
    ),
  });

  /// Checks "Starts period" on a new salary when N days have passed since
  /// the last period start (RF-05).
  Future<void> _suggestStart() async {
    if (state.isEditing || !state.isSalary) return;
    final date = state.date ?? LocalDate.today();
    final suggested = await _suggestPeriodStart(
      SuggestPeriodStartParams(date: date, minDays: _minDays),
    );
    if (suggested case Ok(:final value)) {
      emit(state.copyWith(startsPeriod: value));
    }
  }

  void _change(MovementFormState next) =>
      emit(next.copyWith(errors: next.showErrors ? _read(next).$2 : const {}));

  /// The movement the form describes and its errors; `null` while the
  /// amount can't be read.
  static (Movement?, Set<MovementError>) _read(MovementFormState form) {
    final amount = form.amount.evaluate(form.format);
    final accountId = form.accountId;
    final movement =
        (form.original ??
                Movement(
                  type: form.type,
                  date: LocalDate.today(),
                  accountId: 0,
                  amount: 0,
                ))
            .copyWith(
              date: form.date ?? LocalDate.today(),
              accountId: accountId ?? 0,
              amount: amount ?? 0,
              categoryId: form.categoryId,
              note: form.note,
              startsPeriod: form.isSalary && form.startsPeriod,
              isPending: false,
              recurringTemplateId: form.templateId,
              debtId: form.debtType == null ? null : form.debtId,
            );
    final errors = MovementRules.validate(
      MovementRules.normalize(movement),
      account: form.accounts.byId(accountId),
      category: form.category,
    );
    if (amount == null) errors.add(MovementError.invalidAmount);
    if (form.debtType != null) {
      final payee = form.payeeName?.trim() ?? '';
      if (form.createsDebt ? payee.isEmpty : form.debtId == null) {
        errors.add(MovementError.missingDebt);
      }
    }
    return (errors.isEmpty ? movement : null, errors);
  }
}
