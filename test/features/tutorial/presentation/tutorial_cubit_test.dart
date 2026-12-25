import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/cubit/tutorial_cubit.dart';

void main() {
  group('TutorialCubit', () {
    test('is off screen until it starts', () {
      expect(TutorialCubit().state, isNull);
    });

    blocTest<TutorialCubit, TutorialStep?>(
      'walks every step in order and ends',
      build: TutorialCubit.new,
      act: (cubit) {
        cubit.start();
        for (var i = 0; i < TutorialStep.values.length; i++) {
          cubit.next();
        }
      },
      expect: () => [...TutorialStep.values, null],
    );

    blocTest<TutorialCubit, TutorialStep?>(
      'goes back, and closes from the first step',
      build: TutorialCubit.new,
      seed: () => TutorialStep.movements,
      act: (cubit) => cubit
        ..back()
        ..back(),
      expect: () => [TutorialStep.welcome, null],
    );

    blocTest<TutorialCubit, TutorialStep?>(
      'does not move while off screen',
      build: TutorialCubit.new,
      act: (cubit) => cubit
        ..next()
        ..back(),
      expect: () => <TutorialStep?>[],
    );
  });

  test('the progress leaves the welcome and the end out', () {
    expect(TutorialStep.welcome.number, isNull);
    expect(TutorialStep.done.number, isNull);
    expect(TutorialStep.movements.number, 1);
    expect(TutorialStep.recurring.number, TutorialStep.total);
  });
}
