import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/home_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/history_view.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';

import '../../../../helpers/account_fixtures.dart';
import '../../../../helpers/category_fixtures.dart';
import '../../../../helpers/helpers.dart';
import '../../../../helpers/movement_fixtures.dart';

class _MockDelete extends Mock implements DeleteMovement;

void main() {
  late MockHomeCubit cubit;
  late MockGoRouter router;
  late _MockDelete delete;
  late MockFindTemplate findTemplate;
  late MockDeleteTemplate deleteTemplate;
  late HistorySelectionCubit selection;

  const cop = Currency(code: 'COP', symbol: r'$', format: CurrencyFormat.cop);
  final today = LocalDate.today();
  final cash = account(id: 1, name: 'Cash', type: AccountType.cash);
  final bank = account(id: 2, name: 'Bank');
  final food = category(id: 10, name: 'Food');
  final car = category(id: 11, name: 'Car');
  final salary = category(id: 12, name: 'Salary', type: CategoryType.income);
  final savings = category(
    id: 13,
    name: 'Savings',
    type: CategoryType.transfer,
  );

  final ready = HomeState(
    status: HomeStatus.success,
    today: today,
    settings: const AppSettings(),
    accounts: [cash, bank],
    currencies: const [cop],
    categories: [food, car, salary, savings],
    pillars: pillars,
    payees: const [Payee(id: 5, name: 'Uber', key: 'uber')],
    periodStarts: [today.addDays(-1)],
    movements: [
      movement(id: 1, categoryId: 10, amount: 625, date: today, payeeId: 5),
      movement(id: 2, categoryId: 11, amount: 375, date: today),
      movement(
        id: 3,
        type: MovementType.income,
        categoryId: 12,
        amount: 9000,
        isPending: true,
        date: today.addDays(-1),
      ),
      movement(
        id: 4,
        type: MovementType.transfer,
        categoryId: 13,
        toAccountId: 2,
        amount: 200,
        date: today.addDays(-1),
      ),
      movement(
        id: 5,
        type: MovementType.adjustment,
        accountId: 2,
        amount: 3,
        date: today.addDays(-1),
      ),
    ],
  );

  setUpAll(() => registerFallbackValue(movement()));

  setUp(() {
    delete = _MockDelete();
    findTemplate = MockFindTemplate();
    deleteTemplate = MockDeleteTemplate();
    when(() => findTemplate(any())).thenAnswer((_) async => const Ok(null));
    selection = HistorySelectionCubit(
      deleteMovement: delete,
      findTemplate: findTemplate,
      deleteTemplate: deleteTemplate,
    );
    cubit = MockHomeCubit();
    router = MockGoRouter();
    when(() => cubit.state).thenReturn(ready);
    when(() => router.push<Object?>(any())).thenAnswer((_) async => null);
  });

  Future<void> open(WidgetTester tester, {MovementType? categoryType}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>.value(value: cubit),
          BlocProvider<HistorySelectionCubit>.value(value: selection),
        ],
        child: Scaffold(
          body: HistoryView(
            period: cubit.state.visiblePeriod ?? ready.visiblePeriod!,
            byCategory: categoryType != null,
            categoryType: categoryType,
          ),
        ),
      ),
      router: router,
    );
  }

  /// A day's header as the history writes it.
  String fullDate(LocalDate day) =>
      (day.year == today.year
              ? DateFormat.MMMMd('en')
              : DateFormat.yMMMMd('en'))
          .format(day.toDateTime());

  group('HistoryView', () {
    testWidgets('lists the period by day', (tester) async {
      await open(tester);

      expect(find.textContaining('Since '), findsOneWidget);
      expect(find.text(fullDate(today)), findsOneWidget);
      expect(find.text(fullDate(today.addDays(-1))), findsOneWidget);
      // Each day's count and balance: the pending income waits.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('COP -1.000'), findsOneWidget);
      expect(find.text('COP 0'), findsOneWidget);
      expect(find.text('Uber'), findsOneWidget);
      expect(find.text('COP -625'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('To Bank'), findsOneWidget);
      expect(find.text('Balance adjustment'), findsOneWidget);

      await tester.tap(find.text('Food'));
      verify(() => router.push<Object?>('/movements/1')).called(1);
      await tester.tap(find.text('To Bank'));
      verify(() => router.push<Object?>('/transfers/4')).called(1);
      await tester.tap(find.text('Balance adjustment'));
      verify(() => router.push<Object?>('/accounts/2')).called(1);
    });

    testWidgets('a day goes by type, each from the largest', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          movements: [
            movement(id: 1, categoryId: 10, amount: 5, date: today),
            movement(id: 2, categoryId: 11, amount: 90, date: today),
            movement(
              id: 3,
              type: MovementType.transfer,
              categoryId: 13,
              toAccountId: 2,
              amount: 7,
              date: today,
            ),
            movement(
              id: 4,
              type: MovementType.income,
              categoryId: 12,
              amount: 1,
              date: today,
            ),
          ],
        ),
      );
      await open(tester);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Salary'), lessThan(top('Savings')));
      expect(top('Savings'), lessThan(top('Car')));
      expect(top('Car'), lessThan(top('Food')));
    });

    testWidgets('folds and unfolds a day', (tester) async {
      await open(tester);

      await tester.tap(find.text(fullDate(today)));
      await tester.pumpAndSettle();
      expect(find.text('Uber'), findsNothing);
      expect(find.text('To Bank'), findsOneWidget);

      await tester.tap(find.text(fullDate(today)));
      await tester.pumpAndSettle();
      expect(find.text('Uber'), findsOneWidget);
    });

    testWidgets('groups by category, adding up to 100 %', (tester) async {
      await open(tester, categoryType: MovementType.expense);

      expect(find.text('63% of Expenses'), findsOneWidget);
      expect(find.text('37% of Expenses'), findsOneWidget);
      expect(find.text('COP 625'), findsOneWidget);

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      // Its movement in one line, without repeating the category, and what
      // it adds up to since the first one.
      expect(find.text('COP 625'), findsNWidgets(3));
      expect(find.text('COP 375'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Uber'), findsOneWidget);
      expect(
        find.text(DateFormat.MMMd('en').format(today.toDateTime())),
        findsOneWidget,
      );
      await tester.tap(find.text('Uber'));
      verify(() => router.push<Object?>('/movements/1')).called(1);

      await tester.longPress(find.text('Uber'));
      await tester.pump();
      expect(selection.state.selected?.id, 1);

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(find.text('Uber'), findsNothing);

      await tester.tap(find.text('Transfers'));
      await tester.pumpAndSettle();
      expect(find.text('100% of Transfers'), findsOneWidget);

      // A pending income waits for its confirmation.
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(find.text('No movements in this period.'), findsOneWidget);
    });

    testWidgets('an open category closes with its total of all time', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          movements: [
            movement(id: 1, categoryId: 10, amount: 625, date: today),
            movement(id: 2, categoryId: 10, date: today.addDays(-400)),
          ],
        ),
      );
      await open(tester, categoryType: MovementType.expense);
      expect(find.text('All time'), findsNothing);

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(find.text('All time'), findsOneWidget);
      expect(find.text('COP 1.625'), findsOneWidget);
    });

    testWidgets('debt payments show apart, adding nothing', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          categories: [
            ...ready.categories!,
            category(
              id: 20,
              name: 'Debt payment',
              role: CategoryRole.debtPayment,
            ),
          ],
          movements: [
            movement(id: 1, categoryId: 10, amount: 625, date: today),
            movement(
              id: 2,
              categoryId: 11,
              amount: 375,
              date: today,
              note: 'Installment',
            ).copyWith(debtId: 1),
          ],
        ),
      );
      await open(tester, categoryType: MovementType.expense);

      expect(find.text('Debt payment'), findsOneWidget);
      expect(find.text('Already counted above'), findsOneWidget);
      expect(find.text('37% of Expenses'), findsOneWidget);
      expect(find.text('COP 375'), findsNWidgets(2));

      // The same payment, in its category and in the line.
      await tester.tap(find.text('Debt payment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Car'));
      await tester.pumpAndSettle();
      expect(find.text('Installment'), findsNWidgets(2));
    });

    testWidgets('the carry over opens the period', (tester) async {
      // What the Balance's cash held before the period, with nothing in
      // it yet.
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          accounts: [
            cash.copyWith(includeInBalance: true, openingBalance: 3000),
            bank,
          ],
          movements: const [],
        ),
      );
      await open(tester);

      expect(find.text('No movements in this period.'), findsNothing);
      expect(find.text(fullDate(today.addDays(-1))), findsOneWidget);
      expect(find.text('Carry over'), findsOneWidget);
      expect(find.text('COP +3.000'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      // Tapping it opens nothing.
      await tester.tap(find.text('Carry over'));
      verifyNever(() => router.push<Object?>(any()));
    });

    testWidgets('the carry over joins the first day of the period', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          accounts: [
            cash.copyWith(includeInBalance: true, openingBalance: 3000),
            bank,
          ],
        ),
      );
      await open(tester);

      expect(find.text('Carry over'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('COP 3.000'), findsOneWidget);
    });

    testWidgets('by category, the carry over leads its type', (tester) async {
      when(() => cubit.state).thenReturn(
        ready.copyWith(
          accounts: [
            cash.copyWith(includeInBalance: true, openingBalance: -3000),
            bank,
          ],
        ),
      );
      await open(tester, categoryType: MovementType.income);
      expect(find.text('Carry over'), findsNothing);

      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();
      expect(find.text('Carry over'), findsOneWidget);
      expect(find.text('COP 3.000'), findsOneWidget);
      // The categories keep their share of the period's expenses.
      expect(find.text('63% of Expenses'), findsOneWidget);
    });

    testWidgets('shows nothing before loading', (tester) async {
      when(() => cubit.state).thenReturn(const HomeState());
      await open(tester);

      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('an empty period says so', (tester) async {
      when(() => cubit.state).thenReturn(ready.copyWith(movements: const []));
      await open(tester);

      expect(find.text('No movements in this period.'), findsOneWidget);
    });

    testWidgets('holding a movement selects it; then a tap selects', (
      tester,
    ) async {
      await open(tester);
      bool selected(String text) => tester
          .widget<ListTile>(
            find.ancestor(of: find.text(text), matching: find.byType(ListTile)),
          )
          .selected;

      await tester.longPress(find.text('Food'));
      await tester.pump();
      expect(selected('Food'), isTrue);

      await tester.tap(find.text('To Bank'));
      await tester.pump();
      expect(selected('Food'), isFalse);
      expect(selected('To Bank'), isTrue);
      verifyNever(() => router.push<Object?>(any()));

      await tester.longPress(find.text('To Bank'));
      await tester.pump();
      expect(selection.state.selected, isNull);
    });
  });
}
