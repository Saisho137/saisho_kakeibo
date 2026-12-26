import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/delete_recurring_template.dart';
import 'package:saisho_kakeibo/features/recurring/domain/usecases/find_movement_template.dart';

/// The movement held down in the history, which the Home's bar offers to
/// delete, and the last failure deleting it.
@immutable
final class HistorySelectionState {
  const new({this.selected, this.failure});

  final Movement? selected;
  final Failure? failure;
}

/// Selects a movement of the history with a long press and deletes it.
class HistorySelectionCubit extends Cubit<HistorySelectionState> {
  new({
    required this._deleteMovement,
    required this._findTemplate,
    required this._deleteTemplate,
  }) : super(const HistorySelectionState());

  final DeleteMovement _deleteMovement;
  final FindMovementTemplate _findTemplate;
  final DeleteRecurringTemplate _deleteTemplate;

  /// Selects [movement]; the selected one again lets it go.
  void toggle(Movement movement) => emit(
    HistorySelectionState(
      selected: state.selected?.id == movement.id ? null : movement,
    ),
  );

  void clear() {
    if (state.selected != null) emit(const HistorySelectionState());
  }

  /// The template that repeats the selected movement, to offer deleting
  /// it too.
  Future<int?> templateOfSelected() async {
    final selected = state.selected;
    if (selected == null) return null;
    return switch (await _findTemplate(selected)) {
      Ok(:final value) => value?.id,
      Err() => null,
    };
  }

  /// Deletes the selected movement and, if given, the template
  /// [templateId]; on failure it stays selected.
  Future<void> deleteSelected({int? templateId}) async {
    final selected = state.selected;
    if (selected == null) return;
    var result = templateId == null
        ? const Ok<void>(null)
        : await _deleteTemplate(templateId);
    if (result is Ok) result = await _deleteMovement(selected.id);
    emit(switch (result) {
      Ok() => const HistorySelectionState(),
      Err(:final failure) => HistorySelectionState(
        selected: selected,
        failure: failure,
      ),
    });
  }
}
