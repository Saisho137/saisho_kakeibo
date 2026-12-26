import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/features/recurring/domain/entities/recurring_request.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/save_recurring_template.dart';

/// Opens the form [request] asks for on top of a movement's. Returns the
/// template to save with the movement; `null` when the user went back, or
/// when the template was already stored.
Future<SaveRecurringTemplateParams?> openRecurring(
  BuildContext context,
  RecurringRequest request,
) async {
  switch (request) {
    case OpenTemplate(:final templateId):
      await context.push<Object?>(AppRoutes.editRecurring(templateId));
      return null;
    case DraftTemplate(:final draft):
      final accepted = await context.push<Object?>(
        AppRoutes.newRecurring,
        extra: draft,
      );
      return accepted is SaveRecurringTemplateParams ? accepted : null;
  }
}
