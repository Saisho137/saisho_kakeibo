import 'package:bloc/bloc.dart';

/// What the Home shows behind a step.
enum TutorialPlace { home, history, menu }

/// The steps of the tutorial, in order.
enum TutorialStep {
  welcome(.home),
  movements(.home),
  chart(.home),
  period(.home),
  balance(.home),
  history(.history),
  menu(.home),
  accounts(.menu),
  debts(.menu),
  recurring(.menu),
  done(.home);

  new(this.place);

  final TutorialPlace place;

  /// Steps that count in the progress: [welcome] and [done] frame them.
  static final int total = values.length - 2;

  /// Its position in the progress, from 1, or `null` outside of it.
  int? get number => this == welcome || this == done ? null : index;

  /// Whether its target can be tapped, which leads to the next step.
  bool get isAction => this == balance || this == menu;
}

/// Walks through the tutorial; the state is its step, or `null` when it is
/// not on screen.
class TutorialCubit extends Cubit<TutorialStep?> {
  new() : super(null);

  void start() => emit(TutorialStep.welcome);

  void next() => _move(1);

  /// The previous step; from the first one, it closes the tutorial.
  void back() => _move(-1);

  /// Leaves the tutorial, finished or skipped.
  void finish() => emit(null);

  void _move(int by) {
    final step = state;
    if (step == null) return;
    final index = step.index + by;
    emit(index < 0 ? null : TutorialStep.values.elementAtOrNull(index));
  }
}
