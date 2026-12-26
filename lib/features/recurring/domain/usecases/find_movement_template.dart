import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:saisho_kakeibo/features/recurring/domain/rules/recurring_rules.dart';

/// The template that repeats a movement (RF-06): the one it is linked to
/// or, for those saved before movements kept that link, the one that
/// repeats the same. `null` when it does not repeat.
class FindMovementTemplate
    implements UseCase<Future<Result<RecurringTemplate?>>, Movement> {
  const new(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Result<RecurringTemplate?>> call(Movement movement) async {
    final id = movement.recurringTemplateId;
    if (id != null) return await _repository.findTemplate(id);
    return switch (await _repository.getTemplates()) {
      Ok(:final value) => Ok(
        value.where((t) => RecurringRules.repeats(t, movement)).firstOrNull,
      ),
      Err(:final failure) => Err(failure),
    };
  }
}
