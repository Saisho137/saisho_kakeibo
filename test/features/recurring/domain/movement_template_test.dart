import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_recurring_movement.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/find_movement_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';

import '../../../helpers/helpers.dart';
import '../../../helpers/movement_fixtures.dart';
import '../../../helpers/recurring_fixtures.dart';

class _MockRepository extends Mock implements RecurringRepository;

class _MockSave extends Mock implements SaveMovement;

class _MockSaveTemplate extends Mock implements SaveRecurringTemplate;

void main() {
  const failed = Err<Never>(DatabaseFailure('disk'));

  group('FindMovementTemplate', () {
    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    test('a linked movement gives its template', () async {
      when(() => repository.findTemplate(3))
          .thenAnswer((_) async => Ok(template(id: 3)));
      final found = await FindMovementTemplate(repository)(
        movement(id: 1).copyWith(recurringTemplateId: 3),
      );
      expect((found as Ok<RecurringTemplate?>).value?.id, 3);
    });

    test('without a link, the one that repeats the same', () async {
      when(() => repository.getTemplates()).thenAnswer(
        (_) async => Ok([
          template(payeeId: 4, note: 'Gym'),
          template(id: 2, payeeId: 4, note: 'Pool', amount: 7),
        ]),
      );
      final find = FindMovementTemplate(repository);
      Future<int?> of(String? note) async => switch (await find(
        movement(id: 1, categoryId: 10, payeeId: 4, note: note),
      )) {
        Ok(:final value) => value?.id,
        Err() => null,
      };

      expect(await of('Pool'), 2);
      expect(await of(null), isNull);
    });

    test('exposes a failed read', () async {
      when(() => repository.getTemplates()).thenAnswer((_) async => failed);
      expect(
        await FindMovementTemplate(repository)(movement()),
        isA<Err<RecurringTemplate?>>(),
      );
    });
  });

  group('SaveRecurringMovement', () {
    late _MockSave save;
    late _MockSaveTemplate saveTemplate;
    late MockDeleteTemplate deleteTemplate;
    final params = SaveRecurringMovementParams(
      movement: SaveMovementParams(movement(categoryId: 10), payeeName: 'Ana'),
      template: SaveRecurringTemplateParams(template(id: 0)),
    );

    setUpAll(() {
      registerFallbackValue(params.movement);
      registerFallbackValue(params.template);
    });

    setUp(() {
      save = _MockSave();
      saveTemplate = _MockSaveTemplate();
      deleteTemplate = MockDeleteTemplate();
      when(() => saveTemplate(any())).thenAnswer((_) async => const Ok(6));
      when(() => save(any())).thenAnswer((_) async => const Ok(9));
      when(() => deleteTemplate(any())).thenAnswer((_) async => const Ok(null));
    });

    SaveRecurringMovement build() => SaveRecurringMovement(
      saveMovement: save,
      saveTemplate: saveTemplate,
      deleteTemplate: deleteTemplate,
    );

    test('links the movement to its new template', () async {
      final result = await build()(params);
      final saved =
          verify(() => save(captureAny())).captured.single
              as SaveMovementParams;
      expect(saved.movement.recurringTemplateId, 6);
      expect(saved.payeeName, 'Ana');
      expect((result as Ok<int>).value, 9);
      verifyNever(() => deleteTemplate(any()));
    });

    test('a movement that fails takes its template away', () async {
      when(() => save(any())).thenAnswer((_) async => failed);
      expect(await build()(params), isA<Err<int>>());
      verify(() => deleteTemplate(6)).called(1);
    });

    test('without a template there is no movement', () async {
      when(() => saveTemplate(any())).thenAnswer((_) async => failed);
      expect(await build()(params), isA<Err<int>>());
      verifyNever(() => save(any()));
    });
  });
}
