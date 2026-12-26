import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/save_movement.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/delete_recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';

final class SaveRecurringMovementParams {
  const new({required this.movement, required this.template});

  final SaveMovementParams movement;
  final SaveRecurringTemplateParams template;
}

/// Saves a movement together with the template that repeats it ("Make
/// recurring", RF-06), linked, so the template can be found again from the
/// movement. If the movement fails, its template goes away with it.
class SaveRecurringMovement
    implements UseCase<Future<Result<int>>, SaveRecurringMovementParams> {
  const new({
    required this._saveMovement,
    required this._saveTemplate,
    required this._deleteTemplate,
  });

  final SaveMovement _saveMovement;
  final SaveRecurringTemplate _saveTemplate;
  final DeleteRecurringTemplate _deleteTemplate;

  @override
  Future<Result<int>> call(SaveRecurringMovementParams params) async {
    final int templateId;
    switch (await _saveTemplate(params.template)) {
      case Ok(:final value):
        templateId = value;
      case Err<int>(:final Failure failure):
        return Err(failure);
    }
    final SaveMovementParams(:movement, :payeeName, :debt) = params.movement;
    final saved = await _saveMovement(
      SaveMovementParams(
        movement.copyWith(recurringTemplateId: templateId),
        payeeName: payeeName,
        debt: debt,
      ),
    );
    if (saved is Err<int>) await _deleteTemplate(templateId);
    return saved;
  }
}
