import 'package:get_it/get_it.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/history_selection_cubit.dart';
import 'package:saisho_kakeibo/features/home/presentation/cubit/home_cubit.dart';

/// Registers the Home. It reads the other features, so it goes last.
void registerHomeDependencies(GetIt getIt) {
  getIt.registerFactory(
    () => HomeCubit(
      watchSettings: getIt(),
      watchAccounts: getIt(),
      watchCurrencies: getIt(),
      watchMovements: getIt(),
      watchPeriodStarts: getIt(),
      watchCategories: getIt(),
      watchPillars: getIt(),
      watchPayees: getIt(),
      materializeRecurring: getIt(),
      watchDebts: getIt(),
    ),
  );
  getIt.registerFactory(
    () => HistorySelectionCubit(
      deleteMovement: getIt(),
      findTemplate: getIt(),
      deleteTemplate: getIt(),
    ),
  );
}
