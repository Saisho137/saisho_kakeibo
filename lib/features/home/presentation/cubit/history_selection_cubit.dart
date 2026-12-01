import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/usecases/delete_movement.dart';

/// The movement held down in the history, which the Home's bar offers to
/// delete (as in Monefy), and the last failure deleting it.
@immutable
final class HistorySelectionState {
  const new({this.selected, this.failure});

  final Movement? selected;
  final Failure? failure;
}

/// Selects a movement of the history with a long press and deletes it.
class HistorySelectionCubit extends Cubit<HistorySelectionState> {
  new(this._deleteMovement) : super(const HistorySelectionState());

  final DeleteMovement _deleteMovement;

  /// Selects [movement]; the selected one again lets it go.
  void toggle(Movement movement) => emit(
    HistorySelectionState(
      selected: state.selected?.id == movement.id ? null : movement,
    ),
  );

  void clear() {
    if (state.selected != null) emit(const HistorySelectionState());
  }

  /// Deletes the selected movement; on failure it stays selected.
  Future<void> deleteSelected() async {
    final selected = state.selected;
    if (selected == null) return;
    emit(switch (await _deleteMovement(selected.id)) {
      Ok() => const HistorySelectionState(),
      Err(:final failure) => HistorySelectionState(
        selected: selected,
        failure: failure,
      ),
    });
  }
}
