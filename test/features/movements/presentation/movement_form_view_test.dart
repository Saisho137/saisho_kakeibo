import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/money/amount_input.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/debts/domain/services/debt_status.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/category_grid_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/movement_form_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/pages/movement_form_page.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_request.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/category_fixtures.dart';
import '../../../helpers/debt_fixtures.dart' as fixtures;
import '../../../helpers/helpers.dart';
import '../../../helpers/movement_fixtures.dart';
import '../../../helpers/recurring_fixtures.dart';

void main() {
  late MockMovementFormCubit cubit;
  late MockGoRouter router;
  late MockCategoryGridCubit grid;

  const cop = Currency(code: 'COP', symbol: r'$', format: CurrencyFormat.cop);
  const usd = Currency(code: 'USD', symbol: r'US$', format: CurrencyFormat.usd);
  final bank = account(id: 1, name: 'Bank');
  final fund = account(
    id: 2,
    name: 'Fund',
    type: AccountType.pocket,
    parentAccountId: 1,
  );
  final wallet = account(id: 3, name: 'Wallet', currencyCode: 'USD');
  final food = category(id: 10, name: 'Eating out');
  final car = category(id: 11, name: 'Car');
  final salary = category(
    id: 12,
    name: 'Salary',
    type: CategoryType.income,
    role: CategoryRole.salary,
  );

  final ready = MovementFormState(
    status: MovementFormStatus.editing,
    categoryId: 10,
    accountId: 1,
    date: LocalDate.today(),
    accounts: [bank, fund, wallet],
    categories: [food, car, salary],
    currencies: const [cop, usd],
    payees: const [Payee(id: 5, name: 'Uber', key: 'uber')],
  );

  setUp(() {
    cubit = MockMovementFormCubit();
    router = MockGoRouter();
    when(() => cubit.submit()).thenAnswer((_) async {});
    when(() => cubit.delete()).thenAnswer((_) async {});
    when(() => cubit.repeats()).thenAnswer((_) async => false);
    when(() => cubit.dateChanged(any())).thenAnswer((_) async {});
    when(() => router.canPop()).thenReturn(true);
    grid = MockCategoryGridCubit();
    when(() => grid.state).thenReturn(
      CategoryGridState(
        status: CategoryGridStatus.success,
        categories: [food, car],
        payees: const [Payee(id: 5, name: 'Uber', key: 'uber')],
        debts: [fixtures.debt(id: 4)],
        paymentCategory: category(
          id: 15,
          name: 'Debt payment',
          role: CategoryRole.debtPayment,
        ),
      ),
    );
    when(() => grid.load(any())).thenAnswer((_) async {});
    when(() => cubit.categoryPicked(any())).thenAnswer((_) async {});
    when(() => cubit.payeePicked(any())).thenAnswer((_) async {});
    when(() => cubit.categoryAdded()).thenAnswer((_) async {});
  });

  setUpAll(() {
    registerFallbackValue(movementDay);
    registerFallbackValue(MovementType.expense);
  });

  /// The date above the amount, with its weekday, and its year when it is
  /// not the current one: yesterday, on January 1st.
  String longDate(LocalDate day) =>
      (day.year == LocalDate.today().year
              ? DateFormat.MMMMEEEEd('en')
              : DateFormat.yMMMMEEEEd('en'))
          .format(day.toDateTime());

  Future<void> pumpView(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<MovementFormCubit>.value(value: cubit),
          BlocProvider<CategoryGridCubit>.value(value: grid),
        ],
        child: const MovementFormView(),
      ),
      router: router,
    );
  }

  testWidgets('shows loading and missing states', (tester) async {
    when(() => cubit.state).thenReturn(const MovementFormState());
    await pumpView(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('explains a missing movement', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const MovementFormState(status: MovementFormStatus.notFound));
    await pumpView(tester);
    expect(find.text('This movement no longer exists.'), findsOneWidget);
  });

  testWidgets('types on the keypad and saves', (tester) async {
    when(() => cubit.state)
        .thenReturn(ready.copyWith(amount: const AmountInput('12000+3000')));

    await pumpView(tester);

    expect(find.text('New expense'), findsOneWidget);
    expect(find.text('Eating out'), findsOneWidget);
    expect(find.text('COP'), findsOneWidget);
    expect(find.text('12.000 + 3.000'), findsOneWidget);
    expect(find.text('= 15.000'), findsOneWidget);
    expect(find.text(longDate(LocalDate.today())), findsOneWidget);
    expect(find.text('000'), findsOneWidget);
    expect(find.byTooltip('Delete movement'), findsNothing);
    expect(find.text('Starts period'), findsNothing);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('000'));
    await tester.tap(find.bySemanticsLabel('Plus'));
    await tester.tap(find.bySemanticsLabel('Equals'));
    await tester.tap(find.byTooltip('Delete'));
    await tester.tap(find.text('Save'));

    verify(() => cubit.keyPressed(KeypadKey.d7)).called(1);
    verify(() => cubit.keyPressed(KeypadKey.triple0)).called(1);
    verify(() => cubit.keyPressed(KeypadKey.add)).called(1);
    verify(() => cubit.keyPressed(KeypadKey.equals)).called(1);
    verify(() => cubit.keyPressed(KeypadKey.backspace)).called(1);
    verify(() => cubit.submit()).called(1);
  });

  testWidgets('a currency with decimals shows its separator key', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ready.copyWith(accountId: 3));

    await pumpView(tester);
    await tester.tap(find.text(','));

    verify(() => cubit.keyPressed(KeypadKey.decimal)).called(1);
    expect(find.text('USD'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('changes category, account, payee, note and date', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ready);

    await pumpView(tester);
    // The category brings the grid up in the keypad's place.
    await tester.tap(find.byTooltip('Change category'));
    verify(() => cubit.showCategories()).called(1);

    // The account sits in the amount box; its menu lists them all.
    await tester.tap(find.byTooltip('Choose account'));
    await tester.pumpAndSettle();
    expect(find.text('↳ Fund'), findsOneWidget);
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    verify(() => cubit.accountChanged(3)).called(1);

    await tester.enterText(find.byType(TextFormField).at(0), 'ub');
    await tester.pumpAndSettle();
    verify(() => cubit.payeeChanged('ub')).called(1);
    await tester.tap(find.text('Uber'));
    await tester.pumpAndSettle();
    verify(() => cubit.payeeChanged('Uber')).called(1);

    await tester.enterText(find.byType(TextFormField).at(1), 'Taxi');
    verify(() => cubit.noteChanged('Taxi')).called(1);

    await tester.tap(find.byTooltip('Change date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    verify(() => cubit.dateChanged(any())).called(1);
  });

  testWidgets('a salary can start a period', (tester) async {
    when(() => cubit.state).thenReturn(
      ready.copyWith(
        categoryId: 12,
        startsPeriod: true,
        date: LocalDate(2025, 3, 2),
      ),
    );

    await pumpView(tester);
    expect(find.textContaining('2025'), findsOneWidget);
    await tester.tap(find.text('Starts period'));

    verify(() => cubit.startsPeriodChanged(value: false)).called(1);
  });

  testWidgets('shows errors', (tester) async {
    when(() => cubit.state).thenReturn(
      ready.copyWith(
        categoryId: null,
        accountId: null,
        showErrors: true,
        errors: {
          MovementError.invalidAmount,
          MovementError.missingCategory,
          MovementError.missingAccount,
        },
      ),
    );

    await pumpView(tester);

    expect(find.text('Enter an amount above zero.'), findsOneWidget);
    expect(find.text('Pick a category.'), findsOneWidget);
    expect(find.text('Pick an account.'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
  });

  testWidgets('a pending movement is confirmed and can be deleted', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      ready.copyWith(
        original: movement(id: 7, isPending: true),
        isPending: true,
        date: LocalDate.today().addDays(-1),
      ),
    );

    await pumpView(tester);
    expect(find.text('Expense'), findsOneWidget);
    expect(find.text(longDate(LocalDate.today().addDays(-1))), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete movement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => cubit.delete());

    await tester.tap(find.byTooltip('Delete movement'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this movement?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    verify(() => cubit.delete()).called(1);
  });

  testWidgets('one that repeats offers deleting its recurring too', (
    tester,
  ) async {
    when(() => cubit.repeats()).thenAnswer((_) async => true);
    when(() => cubit.delete(alsoTemplate: true)).thenAnswer((_) async {});
    when(() => cubit.state)
        .thenReturn(ready.copyWith(original: movement(id: 7)));

    await pumpView(tester);
    await tester.tap(find.byTooltip('Delete movement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete its recurring movement too'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    verify(() => cubit.delete(alsoTemplate: true)).called(1);
  });

  testWidgets('the repeat action makes it recurring', (tester) async {
    when(() => cubit.makeRecurring()).thenAnswer((_) async {});
    when(() => cubit.state)
        .thenReturn(ready.copyWith(original: movement(id: 7)));

    await pumpView(tester);
    await tester.tap(find.byTooltip('Make recurring'));
    verify(() => cubit.makeRecurring()).called(1);
  });

  testWidgets('the repeat action of one that repeats edits it', (tester) async {
    when(() => cubit.state).thenReturn(ready.copyWith(templateId: 2));

    await pumpView(tester);
    expect(find.byTooltip('Edit recurring'), findsOneWidget);
    expect(find.byIcon(Icons.repeat_on_rounded), findsOneWidget);
  });

  testWidgets('the template opens on top and is given back', (tester) async {
    final draft = SaveRecurringTemplateParams(template());
    when(() => router.push<Object?>(any(), extra: any(named: 'extra')))
        .thenAnswer((_) async => draft);
    when(() => cubit.recurringClosed(any())).thenAnswer((_) async {});
    when(() => cubit.isClosed).thenReturn(false);
    whenListen(
      cubit,
      Stream.value(ready.copyWith(recurring: DraftTemplate(draft))),
      initialState: ready,
    );

    await pumpView(tester);
    await tester.pump();

    verify(() => router.push<Object?>('/recurring/new', extra: draft))
        .called(1);
    verify(() => cubit.recurringClosed(draft)).called(1);
    verifyNever(() => router.pop<bool>(true));
  });

  testWidgets('a known template opens to edit', (tester) async {
    when(() => router.push<Object?>(any())).thenAnswer((_) async => true);
    when(() => cubit.recurringClosed(any())).thenAnswer((_) async {});
    when(() => cubit.isClosed).thenReturn(false);
    whenListen(
      cubit,
      Stream.value(ready.copyWith(recurring: const OpenTemplate(4))),
      initialState: ready,
    );

    await pumpView(tester);
    await tester.pump();

    verify(() => router.push<Object?>('/recurring/4')).called(1);
    verify(() => cubit.recurringClosed(null)).called(1);
  });

  testWidgets('suggests notes as soon as the field is tapped', (tester) async {
    when(() => cubit.state).thenReturn(
      ready.copyWith(
        categoryId: 10,
        noteUses: const [NoteUse(note: 'Airport', categoryId: 10)],
      ),
    );

    await pumpView(tester);
    await tester.tap(find.widgetWithText(TextFormField, 'Note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Airport'));
    await tester.pumpAndSettle();

    verify(() => cubit.noteChanged('Airport')).called(1);
  });

  testWidgets('hides the keypad while the system keyboard is open', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(ready);
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    addTearDown(tester.view.resetViewInsets);

    await pumpView(tester);

    expect(find.text('000'), findsNothing);
  });

  testWidgets('goes back with true once saved', (tester) async {
    whenListen(
      cubit,
      Stream.value(ready.copyWith(status: MovementFormStatus.saved)),
      initialState: ready,
    );

    await pumpView(tester);
    await tester.pump();

    verify(() => router.pop<bool>(true)).called(1);
  });

  testWidgets('shows a snackbar when saving fails', (tester) async {
    whenListen(
      cubit,
      Stream.value(ready.copyWith(failure: const DatabaseFailure('x'))),
      initialState: ready,
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('Something went wrong. Please try again.'), findsOne);
  });

  group('category grid (10i)', () {
    final picking = ready.copyWith(
      categoryId: null,
      panel: EntryPanel.categories,
    );

    testWidgets('loads the grid once the form knows its type', (tester) async {
      whenListen(
        cubit,
        Stream.value(ready.copyWith(type: MovementType.income)),
        initialState: const MovementFormState(),
      );

      await pumpView(tester);
      await tester.pump();

      verify(() => grid.load(MovementType.income)).called(1);
    });

    testWidgets('shows the categories in the keypad place', (tester) async {
      when(() => cubit.state).thenReturn(picking);

      await pumpView(tester);

      expect(find.text('Eating out'), findsOneWidget);
      expect(find.text('Car'), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
      expect(find.text('000'), findsNothing);
      expect(find.text('Note'), findsNothing);
      expect(find.text('Choose a category to save'), findsNothing);

      await tester.tap(find.text('Car'));
      verify(() => cubit.categoryPicked(11)).called(1);
      await tester.enterText(find.byType(TextField), 'u');
      verify(() => grid.queryChanged('u')).called(1);
      // The amount first: its box brings the keypad.
      await tester.tap(find.byKey(const Key('movementAmount')));
      verify(() => cubit.showKeypad()).called(1);
    });

    testWidgets('marks the current category and a waiting Save', (
      tester,
    ) async {
      when(() => cubit.state)
          .thenReturn(picking.copyWith(categoryId: 11, saveOnPick: true));

      await pumpView(tester);

      expect(find.text('Choose a category to save'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Car')),
        isSemantics(isSelected: true),
      );

      // Back returns to the keypad instead of leaving.
      await tester.binding.handlePopRoute();
      verify(() => cubit.showKeypad()).called(1);
    });

    testWidgets('Debt payment goes first, across the grid', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      await pumpView(tester);

      expect(
        tester.getTopLeft(find.text('Debt payment')).dy,
        lessThan(tester.getTopLeft(find.text('Eating out')).dy),
      );
      await tester.tap(find.text('Debt payment'));
      verify(() => cubit.debtPaymentPicked()).called(1);
    });

    testWidgets('a payment only picks what it is for', (tester) async {
      when(() => cubit.state).thenReturn(picking.copyWith(payingDebt: true));
      await pumpView(tester);

      expect(find.text('What is this payment for?'), findsOneWidget);
      expect(find.text('Debt payment'), findsNothing);
      await tester.tap(find.text('Car'));
      verify(() => cubit.categoryPicked(11)).called(1);
      await tester.binding.handlePopRoute();
      verify(() => cubit.showKeypad()).called(1);
    });

    testWidgets('the search finds payees and debts', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(() => grid.state).thenReturn(grid.state.copyWith(query: 'o'));

      await pumpView(tester);

      await tester.tap(find.text('Mortgage'));
      verify(() => cubit.debtPicked(4)).called(1);
      expect(find.text('Add'), findsNothing);
    });

    testWidgets('a payee of the search is picked', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(() => grid.state).thenReturn(grid.state.copyWith(query: 'ub'));

      await pumpView(tester);
      await tester.tap(find.text('Uber'));
      verify(() => cubit.payeePicked(5)).called(1);
    });

    testWidgets('nothing matching says so', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(() => grid.state).thenReturn(grid.state.copyWith(query: 'zzz'));

      await pumpView(tester);

      expect(find.text('Nothing matches.'), findsOneWidget);
    });

    testWidgets('Add creates a category and picks it', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(() => router.push<Object?>(any())).thenAnswer((_) async => null);

      await pumpView(tester);
      await tester.tap(find.text('Add'));
      await tester.pump();

      verify(() => router.push<Object?>('/categories/new?type=expense'))
          .called(1);
      verify(() => grid.load(MovementType.expense)).called(1);
      verify(() => cubit.categoryAdded()).called(1);
    });

    testWidgets('shows a loading and a failed grid', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(() => grid.state).thenReturn(const CategoryGridState());
      await pumpView(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('a failed grid says so', (tester) async {
      when(() => cubit.state).thenReturn(picking);
      when(
        () => grid.state,
      ).thenReturn(const CategoryGridState(status: CategoryGridStatus.failure));
      await pumpView(tester);
      expect(find.text('Something went wrong. Please try again.'), findsOne);
    });
  });

  group('debt section', () {
    final loanGiven = category(
      id: 14,
      name: 'Loan given',
      role: CategoryRole.loanGiven,
    );
    final loanReceived = category(
      id: 13,
      name: 'Loan received',
      type: CategoryType.income,
      role: CategoryRole.loanReceived,
    );
    final anaLoan = fixtures.debt(
      id: 2,
      type: DebtType.owedToMe,
      name: 'Ana',
      initialPending: 100000,
    );
    final debts = [(debt: anaLoan, status: DebtStatus.of(anaLoan, const []))];

    testWidgets('a loan given picks a debt or creates one', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          categoryId: 14,
          categories: [food, loanGiven],
          debts: debts,
          debtId: 2,
          debtTouched: true,
        ),
      );
      await pumpView(tester);

      expect(find.text('Ana · 100.000 left'), findsOneWidget);
      expect(find.text('Entity'), findsNothing);
      await tester.tap(find.text('Ana · 100.000 left'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New debt').last);
      await tester.pumpAndSettle();
      verify(() => cubit.debtChanged(null)).called(1);
    });

    testWidgets('a new debt shows its fields and errors', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          type: MovementType.income,
          categoryId: 13,
          categories: [loanReceived],
          showErrors: true,
          errors: const {MovementError.missingDebt},
        ),
      );
      await pumpView(tester);

      expect(find.text('Debt'), findsNothing);
      expect(find.text('Entity'), findsNothing);
      expect(find.text("Enter the debt's name."), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Debt name'),
        'Car loan',
      );
      await tester.enterText(find.byKey(const ValueKey('debtPending')), '7000');

      verify(() => cubit.payeeChanged('Car loan')).called(1);
      verify(() => cubit.debtPendingChanged('7000')).called(1);
    });

    testWidgets('a new loan given asks who it is with', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          categoryId: 14,
          categories: [loanGiven],
          newDebt: true,
          showErrors: true,
          errors: const {MovementError.missingDebt},
        ),
      );
      await pumpView(tester);
      expect(find.text('Enter who it is with.'), findsOneWidget);
    });

    testWidgets('a payment picks, adds or leaves its debt', (tester) async {
      when(() => cubit.isClosed).thenReturn(false);
      when(() => cubit.debtAdded()).thenAnswer((_) async {});
      when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
      when(() => cubit.state).thenReturn(ready.copyWith(payingDebt: true));
      await pumpView(tester);

      expect(find.text('Entity'), findsNothing);
      expect(find.text('No open debts yet: add one'), findsOneWidget);
      await tester.tap(find.byTooltip('New debt'));
      await tester.pump();
      verify(() => router.push<Object?>('/debts/new?type=iOwe')).called(1);
      verify(() => cubit.debtAdded()).called(1);

      await tester.tap(find.byTooltip('Not a debt payment'));
      verify(() => cubit.debtPaymentLeft()).called(1);
    });

    testWidgets('a payment without a debt asks for one', (tester) async {
      final payment = category(id: 15, role: CategoryRole.debtPayment);
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          categoryId: 15,
          categories: [payment],
          showErrors: true,
          errors: const {MovementError.missingDebt},
        ),
      );
      await pumpView(tester);
      expect(find.text('Pick the debt.'), findsOneWidget);
    });
  });
}
