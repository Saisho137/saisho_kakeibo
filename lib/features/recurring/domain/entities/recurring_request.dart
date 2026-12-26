import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';

/// What a movement's form asks for when its recurring action is tapped
/// (RF-06): to open the template that already repeats it, or to start one
/// from what is typed, which is saved together with the movement.
@immutable
sealed class RecurringRequest {
  const new();
}

final class OpenTemplate extends RecurringRequest {
  const new(this.templateId);

  final int templateId;
}

final class DraftTemplate extends RecurringRequest {
  const new(this.draft);

  final SaveRecurringTemplateParams draft;
}
