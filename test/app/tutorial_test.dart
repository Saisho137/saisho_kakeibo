import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/app.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/core/config/app_info.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/features/home/presentation/widgets/balance_pill.dart';
import 'package:saisho_kakeibo/features/movements/presentation/pages/movement_form_page.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/cubit/tutorial_cubit.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/widgets/tutorial_overlay.dart';

import '../helpers/fake_reminder_scheduler.dart';
import '../helpers/helpers.dart';

/// The tutorial over the whole app, on a new database.
void main() {
  setUp(() async {
    await configureDependencies(
      database: AppDatabase(NativeDatabase.memory()),
      appInfo: const AppInfo(version: '0.1.0', buildNumber: '1'),
      reminderScheduler: FakeReminderScheduler(),
    );
  });

  tearDown(getIt.reset);

  final overlay = find.byType(TutorialOverlay);
  final menu = find.byType(Drawer);

  Future<void> start(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<bool> seen() async =>
      (await getIt<SettingsRepository>().getSettings() as Ok<AppSettings>)
          .value
          .tutorialSeen;

  testWidgets('a new user walks it whole and records an expense', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Welcome to Kakeibo'), findsOneWidget);
    await tap(tester, 'Start');

    for (final title in [
      'Record your movements',
      'See where it goes',
      'From salary to salary',
    ]) {
      expect(find.text(title), findsOneWidget);
      await tap(tester, 'Next');
    }

    // The Balance itself opens the history.
    expect(find.text('5 of 9'), findsNothing);
    expect(find.text('4 of 9'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(BalancePill)));
    await tester.pumpAndSettle();
    expect(find.text('Your history'), findsOneWidget);
    expect(find.byTooltip('Close the history'), findsOneWidget);
    await tap(tester, 'Next');
    expect(find.byTooltip('History'), findsOneWidget);

    // And ⋮, the menu.
    expect(menu, findsNothing);
    await tester.tapAt(tester.getCenter(find.byTooltip('Go to')));
    await tester.pumpAndSettle();
    expect(menu, findsOneWidget);
    for (final title in [
      'Start with your accounts',
      'What you owe and are owed',
      'What repeats',
    ]) {
      expect(find.text(title), findsOneWidget);
      expect(menu, findsOneWidget);
      await tap(tester, 'Next');
    }

    expect(menu, findsNothing);
    expect(find.text('You are ready'), findsOneWidget);
    expect(await seen(), isFalse);
    await tap(tester, 'Record an expense');
    expect(find.byType(MovementFormPage), findsOneWidget);
    expect(await seen(), isTrue);

    await back(tester);
    expect(overlay, findsNothing);
    await tester.disposeDriftStreams();
  });

  testWidgets('it can be skipped and repeated from Settings', (tester) async {
    await start(tester);
    await tap(tester, 'Start');
    await tap(tester, 'Skip tutorial');
    expect(overlay, findsNothing);
    expect(
      find.text('You can take the tutorial later from Settings.'),
      findsOneWidget,
    );
    expect(await seen(), isTrue);

    // Repeated with the history open: it closes first.
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Go to'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Repeat the tutorial'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Repeat the tutorial'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Kakeibo'), findsOneWidget);
    expect(find.byTooltip('History'), findsOneWidget);

    await tap(tester, 'Skip tutorial');
    expect(overlay, findsNothing);
    await tester.disposeDriftStreams();
  });

  testWidgets('the last step can finish without recording', (tester) async {
    await start(tester);
    await tap(tester, 'Start');
    for (var i = 0; i < TutorialStep.total; i++) {
      await tap(tester, 'Next');
    }
    await tap(tester, 'Finish');

    expect(overlay, findsNothing);
    expect(await seen(), isTrue);
    await tester.disposeDriftStreams();
  });

  testWidgets('back returns to the previous step, and leaves from the first', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'Start');
    for (var i = 1; i < TutorialStep.accounts.index; i++) {
      await tap(tester, 'Next');
    }
    expect(find.text('Start with your accounts'), findsOneWidget);

    await back(tester);
    expect(find.text('Everything else is here'), findsOneWidget);
    expect(menu, findsNothing);
    await back(tester);
    expect(find.text('Your history'), findsOneWidget);
    expect(find.byTooltip('Close the history'), findsOneWidget);
    await back(tester);
    expect(find.byTooltip('History'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await back(tester);
    }
    expect(find.text('Welcome to Kakeibo'), findsOneWidget);
    await back(tester);
    expect(overlay, findsNothing);
    expect(await seen(), isTrue);
    await tester.disposeDriftStreams();
  });

  testWidgets('what it covers cannot be touched nor read', (tester) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    expect(find.bySemanticsLabel('Expense'), findsNothing);
    await tap(tester, 'Start');

    await tester.tapAt(tester.getCenter(find.byTooltip('Expense')));
    await tester.pumpAndSettle();
    expect(find.byType(MovementFormPage), findsNothing);
    expect(find.text('Record your movements'), findsOneWidget);

    await tap(tester, 'Skip tutorial');
    expect(find.bySemanticsLabel('Expense'), findsOneWidget);
    await tester.disposeDriftStreams();
    semantics.dispose();
  });

  testWidgets('it is not shown again', (tester) async {
    await skipTutorial();
    await start(tester);

    expect(overlay, findsNothing);
    await tester.disposeDriftStreams();
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('every step fits and is accessible at ${scale}x text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await start(tester, textScale: scale);
      for (final step in TutorialStep.values) {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        if (step == TutorialStep.done) break;
        await tap(tester, step == TutorialStep.welcome ? 'Start' : 'Next');
      }
      await tester.disposeDriftStreams();
      semantics.dispose();
    });
  }
}
