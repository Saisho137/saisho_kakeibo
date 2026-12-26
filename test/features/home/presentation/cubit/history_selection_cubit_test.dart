import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';

import '../../../../helpers/helpers.dart';
import '../../../../helpers/movement_fixtures.dart';
import '../../../../helpers/recurring_fixtures.dart';

class _MockDelete extends Mock implements DeleteMovement;

void main() {
  late _MockDelete delete;
  late MockFindTemplate findTemplate;
  late MockDeleteTemplate deleteTemplate;
  final held = movement(id: 3);

  setUpAll(() => registerFallbackValue(movement()));

  setUp(() {
    delete = _MockDelete();
    findTemplate = MockFindTemplate();
    deleteTemplate = MockDeleteTemplate();
  });

  HistorySelectionCubit build() => HistorySelectionCubit(
    deleteMovement: delete,
    findTemplate: findTemplate,
    deleteTemplate: deleteTemplate,
  );

  group('HistorySelectionCubit', () {
    blocTest<HistorySelectionCubit, HistorySelectionState>(
      'toggles the held movement and clears it',
      build: build,
      act: (cubit) => cubit
        ..toggle(held)
        ..toggle(movement(id: 4))
        ..toggle(movement(id: 4))
        ..clear()
        ..toggle(held)
        ..clear(),
      expect: () => [
        isA<HistorySelectionState>().having((s) => s.selected?.id, 'id', 3),
        isA<HistorySelectionState>().having((s) => s.selected?.id, 'id', 4),
        isA<HistorySelectionState>().having((s) => s.selected, 'none', null),
        isA<HistorySelectionState>().having((s) => s.selected?.id, 'id', 3),
        isA<HistorySelectionState>().having((s) => s.selected, 'none', null),
      ],
    );

    blocTest<HistorySelectionCubit, HistorySelectionState>(
      'deletes the held movement and lets it go',
      setUp: () =>
          when(() => delete(3)).thenAnswer((_) async => const Ok(null)),
      build: build,
      act: (cubit) async {
        await cubit.deleteSelected();
        cubit.toggle(held);
        await cubit.deleteSelected();
      },
      expect: () => [
        isA<HistorySelectionState>().having((s) => s.selected?.id, 'id', 3),
        isA<HistorySelectionState>()
            .having((s) => s.selected, 'none', null)
            .having((s) => s.failure, 'failure', null),
      ],
      verify: (_) => verify(() => delete(3)).called(1),
    );

    test('knows its template and deletes it with the movement', () async {
      when(() => findTemplate(any()))
          .thenAnswer((_) async => Ok(template(id: 8)));
      when(() => deleteTemplate(8)).thenAnswer((_) async => const Ok(null));
      when(() => delete(3)).thenAnswer((_) async => const Ok(null));
      final cubit = build();
      expect(await cubit.templateOfSelected(), isNull);
      cubit.toggle(held);

      expect(await cubit.templateOfSelected(), 8);
      await cubit.deleteSelected(templateId: 8);

      verify(() => deleteTemplate(8)).called(1);
      verify(() => delete(3)).called(1);
    });

    test('a template that fails to go keeps the movement', () async {
      when(() => findTemplate(any()))
          .thenAnswer((_) async => const Err(DatabaseFailure('x')));
      when(() => deleteTemplate(8))
          .thenAnswer((_) async => const Err(DatabaseFailure('x')));
      final cubit = build()..toggle(held);

      expect(await cubit.templateOfSelected(), isNull);
      await cubit.deleteSelected(templateId: 8);

      verifyNever(() => delete(any()));
      expect(cubit.state.selected, held);
    });

    blocTest<HistorySelectionCubit, HistorySelectionState>(
      'keeps it held when deleting fails',
      setUp: () =>
          when(() => delete(3))
              .thenAnswer((_) async => const Err(DatabaseFailure('x'))),
      build: build,
      act: (cubit) async {
        cubit.toggle(held);
        await cubit.deleteSelected();
      },
      expect: () => [
        isA<HistorySelectionState>().having((s) => s.selected?.id, 'id', 3),
        isA<HistorySelectionState>()
            .having((s) => s.selected?.id, 'id', 3)
            .having((s) => s.failure, 'failure', isA<DatabaseFailure>()),
      ],
    );
  });
}
