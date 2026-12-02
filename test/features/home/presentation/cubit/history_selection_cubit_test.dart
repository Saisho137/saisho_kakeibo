import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';

import '../../../../helpers/movement_fixtures.dart';

class _MockDelete extends Mock implements DeleteMovement;

void main() {
  late _MockDelete delete;
  final held = movement(id: 3);

  setUp(() => delete = _MockDelete());

  HistorySelectionCubit build() => HistorySelectionCubit(delete);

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
