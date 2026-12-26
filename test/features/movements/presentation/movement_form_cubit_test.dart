import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/money/amount_input.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/accounts/domain/usecases/get_accounts.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/categories/domain/usecases/get_categories.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/debts/domain/services/debt_status.dart';
import 'package:saisho_kakeibo/features/debts/domain/usecases/get_debt_statuses.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/debt_choice.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement_draft.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/get_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/get_payees.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/prefill_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_recurring_movement.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/movement_form_cubit.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';
import 'package:saisho_kakeibo/features/periods/domain/usecases/suggest_period_start.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_request.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';
import 'package:saisho_kakeibo/features/settings/domain/usecases/get_currencies.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/category_fixtures.dart';
import '../../../helpers/debt_fixtures.dart' as fixtures;
import '../../../helpers/helpers.dart';
import '../../../helpers/movement_fixtures.dart';
import '../../../helpers/recurring_fixtures.dart';

class _MockGetAccounts extends Mock implements GetAccounts;

class _MockGetCategories extends Mock implements GetCategories;

class _MockGetCurrencies extends Mock implements GetCurrencies;

class _MockGetPayees extends Mock implements GetPayees;

class _MockGetMovement extends Mock implements GetMovement;

class _MockPrefill extends Mock implements PrefillMovement;

class _MockSuggest extends Mock implements SuggestPeriodStart;

class _MockSave extends Mock implements SaveMovement;

class _MockDelete extends Mock implements DeleteMovement;

class _MockGetDebts extends Mock implements GetDebtStatuses;

void main() {
  late _MockGetDebts getDebts;
  late _MockGetAccounts getAccounts;
  late _MockGetCategories getCategories;
  late _MockGetCurrencies getCurrencies;
  late _MockGetPayees getPayees;
  late _MockGetMovement getMovement;
  late _MockPrefill prefill;
  late _MockSuggest suggest;
  late _MockSave save;
  late _MockDelete delete;
  late MockSaveRecurring saveRecurring;
  late MockFindTemplate findTemplate;
  late MockDeleteTemplate deleteTemplate;
  late MockGetNoteUses getNoteUses;

  const cop = Currency(code: 'COP', symbol: r'$', format: CurrencyFormat.cop);
  const usd = Currency(code: 'USD', symbol: r'US$', format: CurrencyFormat.usd);
  final bank = account(id: 1, isMain: true);
  final wallet = account(id: 2, currencyCode: 'USD');
  final old = account(id: 3, isArchived: true);
  final food = category(id: 10, name: 'Eating out');
  final salary = category(
    id: 11,
    name: 'Salary',
    type: CategoryType.income,
    role: CategoryRole.salary,
  );
  final debt = category(id: 12, role: CategoryRole.debtPayment);
  final loanReceived = category(
    id: 13,
    type: CategoryType.income,
    role: CategoryRole.loanReceived,
  );
  final loanGiven = category(id: 14, role: CategoryRole.loanGiven);
  final mortgage = fixtures.debt(installment: 1500000);
  final anaLoan = fixtures.debt(
    id: 2,
    type: DebtType.owedToMe,
    name: 'Ana',
    payeeId: 7,
    initialPending: 100,
  );
  final settled = fixtures.debt(id: 3, closedOn: LocalDate(2026, 6, 1));
  const ana = Payee(id: 7, name: 'Ana', key: 'ana');
  const uber = Payee(id: 5, name: 'Uber', key: 'uber');

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(movement());
    registerFallbackValue(MovementType.expense);
    registerFallbackValue(
      SaveRecurringMovementParams(
        movement: SaveMovementParams(movement()),
        template: SaveRecurringTemplateParams(template()),
      ),
    );
    registerFallbackValue(
      const PrefillMovementParams(type: MovementType.expense),
    );
    registerFallbackValue(
      SuggestPeriodStartParams(date: movementDay, minDays: 0),
    );
    registerFallbackValue(SaveMovementParams(movement()));
  });

  setUp(() {
    getAccounts = _MockGetAccounts();
    getCategories = _MockGetCategories();
    getCurrencies = _MockGetCurrencies();
    getPayees = _MockGetPayees();
    getMovement = _MockGetMovement();
    prefill = _MockPrefill();
    suggest = _MockSuggest();
    save = _MockSave();
    delete = _MockDelete();
    saveRecurring = MockSaveRecurring();
    findTemplate = MockFindTemplate();
    deleteTemplate = MockDeleteTemplate();
    getNoteUses = MockGetNoteUses();
    when(() => saveRecurring(any())).thenAnswer((_) async => const Ok(1));
    when(() => findTemplate(any())).thenAnswer((_) async => const Ok(null));
    when(() => deleteTemplate(any())).thenAnswer((_) async => const Ok(null));
    when(() => getNoteUses(any())).thenAnswer(
      (_) async => const Ok([
        NoteUse(note: 'Market', categoryId: 10),
        NoteUse(note: 'Airport', payeeId: 5, categoryId: 10),
        NoteUse(note: 'ATM', categoryId: 20),
      ]),
    );
    getDebts = _MockGetDebts();
    when(() => getDebts(any())).thenAnswer(
      (_) async => Ok([
        for (final d in [mortgage, anaLoan, settled])
          (debt: d, status: DebtStatus.of(d, const [])),
      ]),
    );
    when(() => getAccounts(any()))
        .thenAnswer((_) async => Ok([bank, wallet, old]));
    when(() => getCategories(any())).thenAnswer(
      (_) async => Ok([food, salary, debt, loanReceived, loanGiven]),
    );
    when(() => getCurrencies(any()))
        .thenAnswer((_) async => const Ok([cop, usd]));
    when(() => getPayees(any())).thenAnswer((_) async => const Ok([uber, ana]));
    when(() => prefill(any())).thenAnswer(
      (_) async => const Ok(MovementDraft(categoryId: 10, accountId: 1)),
    );
    when(() => suggest(any())).thenAnswer((_) async => const Ok(true));
    when(() => save(any())).thenAnswer((_) async => const Ok(1));
    when(() => delete(any())).thenAnswer((_) async => const Ok(null));
  });

  MovementFormCubit build() => MovementFormCubit(
    getAccounts: getAccounts,
    getCategories: getCategories,
    getCurrencies: getCurrencies,
    getPayees: getPayees,
    getMovement: getMovement,
    prefill: prefill,
    suggestPeriodStart: suggest,
    saveMovement: save,
    deleteMovement: delete,
    saveRecurring: saveRecurring,
    findTemplate: findTemplate,
    deleteTemplate: deleteTemplate,
    getNoteUses: getNoteUses,
    getDebts: getDebts,
  );

  Future<MovementFormCubit> loaded({
    MovementType type = MovementType.expense,
    int? categoryId = 10,
    int? id,
  }) async {
    final cubit = build();
    await cubit.load(type: type, categoryId: categoryId, id: id, minDays: 15);
    return cubit;
  }

  void typeAll(MovementFormCubit cubit, List<KeypadKey> keys) {
    keys.forEach(cubit.keyPressed);
  }

  SaveMovementParams saved() =>
      verify(() => save(captureAny())).captured.single as SaveMovementParams;

  group('MovementFormCubit.load', () {
    test('starts from the prefilled draft', () async {
      final state = (await loaded()).state;

      expect(state.status, MovementFormStatus.editing);
      expect(state.category, food);
      expect(state.account, bank);
      expect(state.currency, cop);
      expect(state.date, LocalDate.today());
      expect(state.amount.isEmpty, isTrue);
      expect(state.isSalary, isFalse);
      expect(state.accountOptions, [bank, wallet]);
      expect(state.categoryOptions, [food, loanGiven]);
      verifyNever(() => suggest(any()));
    });

    test('a payee brings a selected amount', () async {
      when(() => prefill(any())).thenAnswer(
        (_) async => const Ok(
          MovementDraft(
            categoryId: 10,
            accountId: 1,
            payeeName: 'Uber',
            amount: 12000,
          ),
        ),
      );

      final state = (await loaded()).state;

      expect(state.payeeName, 'Uber');
      expect(state.amount.raw, '12000');
      expect(state.amountSelected, isTrue);
    });

    test('a salary suggests starting a period', () async {
      when(() => prefill(any())).thenAnswer(
        (_) async => const Ok(MovementDraft(categoryId: 11, accountId: 1)),
      );

      final state = (await loaded(type: MovementType.income)).state;

      expect(state.isSalary, isTrue);
      expect(state.startsPeriod, isTrue);
      final params =
          verify(() => suggest(captureAny())).captured.single
              as SuggestPeriodStartParams;
      expect(params.minDays, 15);
    });

    test('loads a stored movement to edit it', () async {
      when(() => getMovement(7)).thenAnswer(
        (_) async => Ok(
          movement(
            id: 7,
            accountId: 3,
            amount: 1500,
            categoryId: 10,
            payeeId: 5,
            note: 'Lunch',
            isPending: true,
          ),
        ),
      );

      final state = (await loaded(id: 7)).state;

      expect(state.isEditing, isTrue);
      expect(state.amount.raw, '1500');
      expect(state.payeeName, 'Uber');
      expect(state.note, 'Lunch');
      expect(state.isPending, isTrue);
      expect(state.accountOptions, [bank, wallet, old]);
    });

    test('transfers, adjustments and missing ids are not found', () async {
      when(() => getMovement(any())).thenAnswer((_) async => const Ok(null));
      expect((await loaded(id: 1)).state.status, MovementFormStatus.notFound);

      when(() => getMovement(any()))
          .thenAnswer((_) async => Ok(movement(type: MovementType.adjustment)));
      expect((await loaded(id: 1)).state.status, MovementFormStatus.notFound);
    });

    test('reports a failed read', () async {
      when(() => getPayees(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('disk')));

      final state = (await loaded()).state;

      expect(state.status, MovementFormStatus.notFound);
      expect(state.failure, isA<DatabaseFailure>());
    });
  });

  group('MovementFormCubit fields', () {
    test('types on the keypad and shows the result', () async {
      final cubit = await loaded();
      typeAll(cubit, [
        KeypadKey.d1,
        KeypadKey.triple0,
        KeypadKey.add,
        KeypadKey.d5,
        KeypadKey.d0,
        KeypadKey.d0,
      ]);

      expect(cubit.state.amount.raw, '1000+500');
      expect(cubit.state.result, 1500);
    });

    test('a digit replaces a selected amount, an operator keeps it', () async {
      when(() => prefill(any())).thenAnswer(
        (_) async =>
            const Ok(MovementDraft(categoryId: 10, accountId: 1, amount: 9000)),
      );
      final first = await loaded();
      first.keyPressed(KeypadKey.d7);
      expect(first.state.amount.raw, '7');

      final second = await loaded();
      second.keyPressed(KeypadKey.add);
      expect(second.state.amount.raw, '9000+');

      final third = await loaded();
      third.keyPressed(KeypadKey.backspace);
      expect(third.state.amount.isEmpty, isTrue);

      final fourth = await loaded();
      fourth.keyPressed(KeypadKey.equals);
      expect(fourth.state.amount.raw, '9000');
    });

    test('an account with other decimals clears the amount', () async {
      final cubit = await loaded();
      typeAll(cubit, [KeypadKey.d5]);

      cubit.accountChanged(1);
      expect(cubit.state.amount.raw, '5');

      cubit.accountChanged(2);
      expect(cubit.state.amount.isEmpty, isTrue);
      expect(cubit.state.currency, usd);
    });

    test('updates the other fields', () async {
      final cubit = await loaded();
      cubit
        ..categoryChanged(11)
        ..payeeChanged('Pragma')
        ..noteChanged('March');
      await cubit.dateChanged(movementDay);
      cubit.startsPeriodChanged(value: false);
      await cubit.dateChanged(movementDay.addDays(1));

      expect(cubit.state.isSalary, isTrue);
      expect(cubit.state.payeeName, 'Pragma');
      expect(cubit.state.note, 'March');
      expect(cubit.state.date, movementDay.addDays(1));
      expect(cubit.state.startsPeriod, isFalse);
      expect(cubit.state.payeeOptions('pra'), isEmpty);
      expect(cubit.state.payeeOptions('UB'), ['Uber']);
      expect(cubit.state.payeeOptions(' '), isEmpty);
    });
  });

  group('MovementFormCubit.submit', () {
    test('shows errors and updates them while typing', () async {
      when(() => prefill(any())).thenAnswer(
        (_) async => const Ok(MovementDraft(categoryId: null, accountId: 1)),
      );
      final cubit = await loaded(categoryId: null);
      cubit.categoryChanged(10);

      await cubit.submit();
      expect(cubit.state.errors, {MovementError.invalidAmount});

      cubit.keyPressed(KeypadKey.d3);
      expect(cubit.state.errors, isEmpty);
      verifyNever(() => save(any()));
    });

    test('saves a new expense with its payee', () async {
      final cubit = await loaded()
        ..payeeChanged('Uber')
        ..noteChanged('Taxi');
      typeAll(cubit, [KeypadKey.d8, KeypadKey.triple0]);

      await cubit.submit();

      final params = saved();
      expect(params.payeeName, 'Uber');
      expect(params.movement.amount, 8000);
      expect(params.movement.accountId, 1);
      expect(params.movement.categoryId, 10);
      expect(params.movement.note, 'Taxi');
      expect(params.movement.type, MovementType.expense);
      expect(cubit.state.status, MovementFormStatus.saved);
    });

    test('making it recurring saves nothing until accepted', () async {
      final cubit = await loaded();
      typeAll(cubit, [KeypadKey.d8]);

      await cubit.makeRecurring();
      final request = cubit.state.recurring! as DraftTemplate;
      expect(request.draft.template.amount, 8);
      verifyNever(() => save(any()));

      // Back from the template: still editing, with what was typed.
      await cubit.recurringClosed(null);
      expect(cubit.state.recurring, isNull);
      expect(cubit.state.status, MovementFormStatus.editing);
      expect(cubit.state.amount.raw, '8');
      verifyNever(() => saveRecurring(any()));

      await cubit.makeRecurring();
      await cubit.recurringClosed(request.draft);
      final params =
          verify(() => saveRecurring(captureAny())).captured.single
              as SaveRecurringMovementParams;
      expect(params.template, request.draft);
      expect(params.movement.movement.amount, 8);
      expect(cubit.state.status, MovementFormStatus.saved);
      verifyNever(() => save(any()));
    });

    test('one that already repeats opens its template', () async {
      when(() => getMovement(7))
          .thenAnswer((_) async => Ok(movement(id: 7, categoryId: 10)));
      when(() => findTemplate(any()))
          .thenAnswer((_) async => Ok(template(id: 3)));
      final cubit = await loaded(id: 7);

      await cubit.makeRecurring();
      expect((cubit.state.recurring! as OpenTemplate).templateId, 3);
      await cubit.recurringClosed(null);
      expect(cubit.state.templateId, 3);
      await cubit.makeRecurring();
      expect(cubit.state.recurring, isA<OpenTemplate>());

      // Deleted from its own form, it is let go.
      when(() => findTemplate(any())).thenAnswer((_) async => const Ok(null));
      await cubit.recurringClosed(null);
      expect(cubit.state.templateId, isNull);
    });

    test('making it recurring needs a valid one', () async {
      final cubit = await loaded();
      await cubit.makeRecurring();
      expect(cubit.state.recurring, isNull);
      expect(cubit.state.errors, contains(MovementError.invalidAmount));
    });

    test('a failed recurring save keeps editing', () async {
      when(() => saveRecurring(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('disk')));
      final cubit = await loaded();
      typeAll(cubit, [KeypadKey.d8]);

      await cubit.recurringClosed(SaveRecurringTemplateParams(template()));

      expect(cubit.state.status, MovementFormStatus.editing);
      expect(cubit.state.failure, isA<DatabaseFailure>());
    });

    test('deletes its template too when asked', () async {
      when(() => getMovement(7))
          .thenAnswer((_) async => Ok(movement(id: 7, categoryId: 10)));
      final cubit = await loaded(id: 7);
      expect(await cubit.repeats(), isFalse);
      when(() => findTemplate(any()))
          .thenAnswer((_) async => Ok(template(id: 3)));
      expect(await cubit.repeats(), isTrue);

      await cubit.delete(alsoTemplate: true);

      verify(() => deleteTemplate(3)).called(1);
      verify(() => delete(7)).called(1);
      expect(cubit.state.status, MovementFormStatus.deleted);
    });

    test('suggests notes', () async {
      final cubit = await loaded();
      expect(cubit.state.noteOptions(''), ['Market', 'Airport']);
      cubit.payeeChanged('Uber');
      expect(cubit.state.noteOptions(''), ['Airport', 'Market']);
      expect(cubit.state.noteOptions('mar'), ['Market']);
    });

    test('confirms a pending movement', () async {
      when(() => getMovement(7)).thenAnswer(
        (_) async => Ok(movement(id: 7, categoryId: 10, isPending: true)),
      );
      final cubit = await loaded(id: 7);

      await cubit.submit();

      expect(saved().movement.isPending, isFalse);
    });

    test('keeps editing and exposes a failed save', () async {
      when(() => save(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('disk')));
      final cubit = await loaded();
      cubit.keyPressed(KeypadKey.d1);

      await cubit.submit();

      expect(cubit.state.status, MovementFormStatus.editing);
      expect(cubit.state.failure, isA<DatabaseFailure>());
    });
  });

  group('MovementFormCubit.delete', () {
    test('deletes a stored movement only', () async {
      final fresh = await loaded();
      await fresh.delete();
      verifyNever(() => delete(any()));

      when(() => getMovement(7))
          .thenAnswer((_) async => Ok(movement(id: 7, categoryId: 10)));
      final cubit = await loaded(id: 7);
      await cubit.delete();

      verify(() => delete(7)).called(1);
      expect(cubit.state.status, MovementFormStatus.deleted);
    });

    test('exposes a failed delete', () async {
      when(() => delete(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('disk')));
      when(() => getMovement(7))
          .thenAnswer((_) async => Ok(movement(id: 7, categoryId: 10)));
      final cubit = await loaded(id: 7);

      await cubit.delete();

      expect(cubit.state.status, MovementFormStatus.editing);
      expect(cubit.state.failure, isA<DatabaseFailure>());
    });
  });

  group('MovementFormCubit with debts', () {
    setUp(() {
      when(() => prefill(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.single as PrefillMovementParams;
        return Ok(
          MovementDraft(categoryId: params.categoryId ?? 10, accountId: 1),
        );
      });
    });

    test('a stored expense can become a loan with its new debt', () async {
      when(() => getMovement(7)).thenAnswer(
        (_) async => Ok(movement(id: 7, categoryId: 10, amount: 900)),
      );
      final cubit = await loaded(id: 7);

      await cubit.categoryPicked(14);
      expect(cubit.state.mayCreateDebt, isTrue);
      cubit
        ..payeeChanged('Leo')
        ..debtChanged(null);
      await cubit.submit();

      final params = saved();
      expect(params.movement.id, 7);
      expect(params.payeeName, 'Leo');
      expect(params.debt, isA<NewDebt>());
    });

    test('Pay starts the payment of a debt with its installment', () async {
      final cubit = build();
      await cubit.load(debtId: 1);

      final state = cubit.state;
      expect(state.debt?.debt, mortgage);
      expect(state.showsPayee, isFalse);
      expect(state.debtOptions.map((d) => d.debt), [mortgage]);
      expect(state.amount.evaluate(state.format), 1500000);
      expect(state.panel, EntryPanel.keypad);

      // Never paid before: Save asks what the payment is for.
      await cubit.submit();
      expect(cubit.state.panel, EntryPanel.categories);
      await cubit.categoryPicked(10);
      final params = saved();
      expect(params.movement.categoryId, 10);
      expect(params.debt, const ExistingDebt(1));
      expect(params.payeeName, isNull);
    });

    /// The mortgage, last paid as [categoryId].
    void paidAs(int categoryId) => when(() => getDebts(any())).thenAnswer(
      (_) async => Ok([
        for (final d in [mortgage, fixtures.debt(id: 4, name: 'Car')])
          (
            debt: d,
            status: DebtStatus.of(d, [
              movement(
                id: 20,
                categoryId: 12,
                date: movementDay.addDays(9),
              ).copyWith(debtId: 1),
              movement(id: 21, categoryId: categoryId).copyWith(debtId: 1),
            ]),
          ),
      ]),
    );

    test('a debt remembers what it was last paid as', () async {
      paidAs(10);
      final cubit = build();
      await cubit.load(debtId: 1);
      expect(cubit.state.category, food);
      expect(cubit.state.panel, EntryPanel.keypad);

      await cubit.submit();
      expect(saved().movement.categoryId, 10);

      // Also from a chart section of the old Debt payment category.
      final old = build();
      await old.load(categoryId: 12, debtId: 1);
      expect(old.state.category, food);
    });

    test('Debt payment asks for the debt and then the category', () async {
      paidAs(10);
      final cubit = await loaded(categoryId: null);

      cubit.debtPaymentPicked();
      expect(cubit.state.payingDebt, isTrue);
      expect(cubit.state.showsPayee, isFalse);
      expect(cubit.state.debtId, isNull);
      expect(cubit.state.debtOptions, hasLength(2));

      cubit.debtChanged(1);
      expect(cubit.state.category, food);
      expect(cubit.state.amount.evaluate(cubit.state.format), 1500000);
    });

    test('a category picked by hand stays with another debt', () async {
      paidAs(14);
      final cubit = await loaded();
      await cubit.categoryPicked(10);

      cubit
        ..debtPaymentPicked()
        ..debtChanged(4)
        ..debtChanged(1);

      expect(cubit.state.category, food);
    });

    test('a loan is not what a payment is for', () async {
      final cubit = await loaded(categoryId: 14)
        ..debtPaymentPicked();
      expect(cubit.state.category, isNull);
      // The only open debt.
      expect(cubit.state.debtId, 1);
    });

    test('leaving the debt payment goes back to the entity', () async {
      final cubit = await loaded()
        ..debtPaymentPicked()
        ..debtPaymentLeft();
      expect(cubit.state.payingDebt, isFalse);
      expect(cubit.state.showsPayee, isTrue);
      expect(cubit.state.category, food);
      expect(cubit.state.debtChoice, isNull);
    });

    test('a debt added from the form is picked', () async {
      final cubit = await loaded()
        ..debtPaymentPicked();
      final fresh = fixtures.debt(id: 9, name: 'New', installment: 70);
      when(() => getDebts(any())).thenAnswer(
        (_) async => Ok([
          for (final d in [mortgage, fresh])
            (debt: d, status: DebtStatus.of(d, const [])),
        ]),
      );
      await cubit.debtAdded();
      expect(cubit.state.debtId, 9);

      when(() => getDebts(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('disk')));
      await cubit.debtAdded();
      expect(cubit.state.debtId, 9);
    });

    test('a stored expense can become a payment, and back', () async {
      when(() => getMovement(7)).thenAnswer(
        (_) async => Ok(movement(id: 7, categoryId: 10, amount: 900)),
      );
      final cubit = await loaded(id: 7)
        ..debtPaymentPicked();
      expect(cubit.state.amount.evaluate(cubit.state.format), 900);
      await cubit.submit();
      final params = saved();
      expect(params.movement.categoryId, 10);
      expect(params.debt, const ExistingDebt(1));

      when(() => getMovement(7)).thenAnswer(
        (_) async => Ok(movement(id: 7, categoryId: 10).copyWith(debtId: 1)),
      );
      final paid = await loaded(id: 7);
      expect(paid.state.payingDebt, isTrue);
      expect(paid.state.debtId, 1);
      paid.debtPaymentLeft();
      await paid.submit();
      expect(saved().debt, isNull);
    });

    test('an income collects the debt found in the search', () async {
      final repaid = category(
        id: 16,
        type: CategoryType.income,
        role: CategoryRole.loanRepaid,
      );
      final cubit = await loaded(type: MovementType.income, categoryId: 11)
        ..debtPicked(2);
      expect(cubit.state.debtId, isNull);

      when(() => getCategories(any()))
          .thenAnswer((_) async => Ok([salary, repaid]));
      final able = await loaded(type: MovementType.income, categoryId: 11)
        ..debtPicked(2);
      expect(able.state.category, repaid);
      expect(able.state.debtId, 2);

      final collect = build();
      await collect.load(type: MovementType.income, debtId: 2);
      expect(collect.state.category, repaid);
      expect(collect.state.debtId, 2);
    });

    test('a single open debt is picked; none asks for one', () async {
      final cubit = await loaded(categoryId: 12);
      expect(cubit.state.debtId, 1);

      cubit
        ..debtChanged(null)
        ..keyPressed(KeypadKey.d5);
      await cubit.submit();
      expect(cubit.state.errors, contains(MovementError.missingDebt));
      verifyNever(() => save(any()));
    });

    test('picking a debt brings its installment to an empty amount', () async {
      final cubit = await loaded(categoryId: 12);
      cubit.debtChanged(1);
      expect(cubit.state.amount.evaluate(cubit.state.format), 1500000);
      expect(cubit.state.amountSelected, isTrue);
    });

    test('a loan received creates its debt and needs its name', () async {
      final cubit = await loaded(type: MovementType.income, categoryId: 13);
      expect(cubit.state.alwaysNewDebt, isTrue);
      expect(cubit.state.showsPayee, isTrue);
      cubit.keyPressed(KeypadKey.d5);
      await cubit.submit();
      expect(cubit.state.errors, containsAll([MovementError.missingDebt]));

      cubit
        ..payeeChanged('Car loan')
        ..debtPendingChanged('7');
      await cubit.submit();
      final params = saved();
      expect(params.debt, const NewDebt(initialPending: 7));
      expect(params.payeeName, 'Car loan');
    });

    test('a payment picks the debt of its payee', () async {
      final car = fixtures.debt(id: 4, name: 'Uber', payeeId: 5);
      when(() => getDebts(any())).thenAnswer(
        (_) async => Ok([
          for (final d in [mortgage, car])
            (debt: d, status: DebtStatus.of(d, const [])),
        ]),
      );
      when(() => prefill(any())).thenAnswer(
        (_) async => const Ok(
          MovementDraft(categoryId: 12, accountId: 1, payeeName: 'Uber'),
        ),
      );
      final cubit = build();
      await cubit.load(payeeId: 5);
      expect(cubit.state.debtId, 4);
    });

    test('a loan given adds to the open debt of its payee', () async {
      final cubit = await loaded(categoryId: 14);
      expect(cubit.state.mayCreateDebt, isTrue);
      expect(cubit.state.createsDebt, isTrue);

      cubit.payeeChanged('ana');
      expect(cubit.state.debtId, 2);
      expect(cubit.state.createsDebt, isFalse);
      expect(cubit.state.showsPayee, isFalse);

      cubit
        ..debtChanged(null)
        ..payeeChanged('Ana');
      expect(cubit.state.createsDebt, isTrue);
      cubit.keyPressed(KeypadKey.d5);
      await cubit.submit();
      expect(saved().debt, const NewDebt());
    });

    test('another category starts the debt over', () async {
      final cubit = await loaded(categoryId: 12);
      cubit.categoryChanged(10);
      expect(cubit.state.debtType, isNull);
      expect(cubit.state.debtChoice, isNull);
      expect(cubit.state.debtId, isNull);
    });

    test('editing keeps the stored debt, even settled', () async {
      when(() => getMovement(any())).thenAnswer(
        (_) async => Ok(movement(id: 9, categoryId: 12).copyWith(debtId: 3)),
      );
      final cubit = await loaded(id: 9);
      expect(cubit.state.debtId, 3);
      expect(cubit.state.debtOptions.map((d) => d.debt), [mortgage, settled]);
      expect(cubit.state.mayCreateDebt, isFalse);
    });
  });

  group('MovementFormCubit grid (10i)', () {
    /// A category brings Wallet and Ana; Uber brings Eating out, the bank
    /// and 12.000.
    void history() => when(() => prefill(any())).thenAnswer((invocation) async {
      final params =
          invocation.positionalArguments.single as PrefillMovementParams;
      if (params.payeeId != null) {
        return const Ok(
          MovementDraft(
            categoryId: 10,
            accountId: 1,
            payeeName: 'Uber',
            amount: 12000,
          ),
        );
      }
      if (params.categoryId != null) {
        return const Ok(
          MovementDraft(categoryId: 10, accountId: 2, payeeName: 'Ana'),
        );
      }
      return const Ok(MovementDraft(categoryId: null, accountId: 1));
    });

    test('a new movement without a category starts on the grid', () async {
      history();
      final state = (await loaded(categoryId: null)).state;

      expect(state.panel, EntryPanel.categories);
      expect(state.account, bank);
      expect((await loaded()).state.panel, EntryPanel.keypad);
    });

    test('picking a category brings its account and payee', () async {
      history();
      final cubit = await loaded(categoryId: null);

      await cubit.categoryPicked(10);

      expect(cubit.state.panel, EntryPanel.keypad);
      expect(cubit.state.category, food);
      expect(cubit.state.account, wallet);
      expect(cubit.state.payeeName, 'Ana');
      verifyNever(() => save(any()));
    });

    test('a picked account, a typed payee or a typed amount stay', () async {
      history();
      final cubit = await loaded(categoryId: null)
        ..accountChanged(1)
        ..payeeChanged('Uber');
      await cubit.categoryPicked(10);
      expect(cubit.state.account, bank);
      expect(cubit.state.payeeName, 'Uber');

      // An amount typed in pesos keeps the pesos account.
      final typed = await loaded(categoryId: null);
      typed.keyPressed(KeypadKey.d5);
      await typed.categoryPicked(10);
      expect(typed.state.account, bank);
      expect(typed.state.amount.raw, '5');
    });

    test('Save without a category brings the grid; a pick saves', () async {
      history();
      final cubit = await loaded(categoryId: null);
      cubit.showKeypad();
      typeAll(cubit, [KeypadKey.d8, KeypadKey.triple0]);

      await cubit.submit();
      expect(cubit.state.panel, EntryPanel.categories);
      expect(cubit.state.saveOnPick, isTrue);
      verifyNever(() => save(any()));

      await cubit.categoryPicked(10);
      expect(saved().movement.amount, 8000);
      expect(cubit.state.status, MovementFormStatus.saved);
    });

    test('recurring without a category goes on after the pick', () async {
      history();
      final cubit = await loaded(categoryId: null);
      cubit.showKeypad();
      typeAll(cubit, [KeypadKey.d8]);

      await cubit.makeRecurring();
      expect(cubit.state.panel, EntryPanel.categories);
      await cubit.categoryPicked(10);

      expect(cubit.state.recurring, isA<DraftTemplate>());
      expect(cubit.state.makeRecurring, isFalse);
      verifyNever(() => save(any()));
    });

    test('a pick that still asks for something does not save', () async {
      // A loan given with nobody to lend to.
      when(() => prefill(any())).thenAnswer(
        (_) async => const Ok(MovementDraft(categoryId: null, accountId: 1)),
      );
      final cubit = await loaded(categoryId: null);
      typeAll(cubit, [KeypadKey.d8]);
      await cubit.submit();

      await cubit.categoryPicked(14);

      expect(cubit.state.panel, EntryPanel.keypad);
      expect(cubit.state.saveOnPick, isFalse);
      verifyNever(() => save(any()));
    });

    test('back to the keypad forgets the waiting Save', () async {
      final cubit = await loaded(categoryId: null);
      await cubit.makeRecurring();

      cubit.showKeypad();
      expect(cubit.state.saveOnPick, isFalse);
      expect(cubit.state.makeRecurring, isFalse);

      cubit.showCategories();
      expect(cubit.state.panel, EntryPanel.categories);
    });

    test('a payee of the search brings its category and amount', () async {
      history();
      final cubit = await loaded(categoryId: null);

      await cubit.payeePicked(5);

      expect(cubit.state.panel, EntryPanel.keypad);
      expect(cubit.state.category, food);
      expect(cubit.state.payeeName, 'Uber');
      expect(cubit.state.amount.raw, '12000');
      expect(cubit.state.amountSelected, isTrue);
    });

    test('a debt of the search starts its payment', () async {
      final cubit = await loaded(categoryId: null);

      cubit.debtPicked(mortgage.id);

      expect(cubit.state.panel, EntryPanel.keypad);
      expect(cubit.state.payingDebt, isTrue);
      // One already picked stays as what the payment is for.
      expect(cubit.state.category, food);
      expect(cubit.state.debtId, mortgage.id);
      expect(cubit.state.amount.evaluate(cubit.state.format), 1500000);
    });

    test('a category added from the grid is picked', () async {
      history();
      final cubit = await loaded(categoryId: null);
      final pets = category(id: 20, name: 'Pets');
      when(() => getCategories(any())).thenAnswer(
        (_) async => Ok([food, salary, debt, loanReceived, loanGiven, pets]),
      );

      await cubit.categoryAdded();

      expect(cubit.state.category, pets);
      expect(cubit.state.panel, EntryPanel.keypad);
    });

    test('editing changes the category without prefilling', () async {
      when(() => getMovement(7))
          .thenAnswer((_) async => Ok(movement(id: 7, categoryId: 10)));
      final cubit = await loaded(id: 7);
      clearInteractions(prefill);

      await cubit.categoryPicked(14);

      expect(cubit.state.category, loanGiven);
      verifyNever(() => prefill(any()));
    });
  });
}
