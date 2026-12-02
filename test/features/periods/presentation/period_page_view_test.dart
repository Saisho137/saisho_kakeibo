import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';
import 'package:saisho_kakeibo/features/periods/presentation/widgets/period_page_view.dart';

import '../../../helpers/helpers.dart';

void main() {
  // Newest first: 2026, 2025, …, 2020.
  final periods = [
    for (var year = 2026; year >= 2020; year--)
      Period(start: LocalDate(year, 1, 1), end: LocalDate(year, 12, 31)),
  ];

  Future<List<Period>> pump(WidgetTester tester) async {
    final shown = <Period>[];
    await tester.pumpApp(
      Scaffold(
        body: PeriodPageView(
          periods: periods,
          initialIndex: 0,
          onPageChanged: shown.add,
          itemBuilder: (context, period) =>
              Center(child: Text('Page ${period.start.year}')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return shown;
  }

  double centerOf(WidgetTester tester, String text) => tester
      .getCenter(
        find.descendant(
          of: find.byType(PeriodStrip),
          matching: find.text(text),
        ),
      )
      .dx;

  group('PeriodPageView', () {
    testWidgets('centers the period, with the older one at its left', (
      tester,
    ) async {
      await pump(tester);
      final width = tester.getSize(find.byType(PeriodStrip)).width;

      expect(find.text('Page 2026'), findsOneWidget);
      expect(centerOf(tester, '2026'), closeTo(width / 2, 0.5));
      expect(centerOf(tester, '2025'), closeTo(0, 0.5));
    });

    testWidgets('tapping a date goes to its period', (tester) async {
      final shown = await pump(tester);

      // It peeks at the edge: half of it is in sight.
      await tester.tapAt(
        tester.getCenter(find.text('2025')) + const Offset(10, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page 2025'), findsOneWidget);
      expect(shown, [periods[1]]);
      final width = tester.getSize(find.byType(PeriodStrip)).width;
      expect(centerOf(tester, '2025'), closeTo(width / 2, 0.5));

      // Scrolling the strip leaves the period; a far one comes at once.
      await tester.drag(find.byType(PeriodStrip), const Offset(900, 0));
      await tester.pumpAndSettle();
      expect(find.text('Page 2025'), findsOneWidget);
      await tester.tap(find.text('2022'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2022'), findsOneWidget);
      expect(shown.last, periods[4]);
    });

    testWidgets('swiping a page moves the strip with it', (tester) async {
      await pump(tester);

      await tester.fling(find.text('Page 2026'), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      final width = tester.getSize(find.byType(PeriodStrip)).width;
      expect(centerOf(tester, '2025'), closeTo(width / 2, 0.5));
    });

    testWidgets('a new index moves it there, without its strip', (
      tester,
    ) async {
      final index = ValueNotifier(0);
      addTearDown(index.dispose);
      final shown = <Period>[];
      await tester.pumpApp(
        Scaffold(
          body: ValueListenableBuilder(
            valueListenable: index,
            builder: (context, value, _) => PeriodPageView(
              periods: periods,
              initialIndex: 0,
              index: value,
              strip: false,
              onPageChanged: shown.add,
              itemBuilder: (context, period) =>
                  Center(child: Text('Page ${period.start.year}')),
            ),
          ),
        ),
      );
      expect(find.byType(PeriodStrip), findsNothing);

      index.value = 3;
      await tester.pumpAndSettle();
      expect(find.text('Page 2023'), findsOneWidget);
      expect(shown, [periods[3]]);
    });
  });
}
