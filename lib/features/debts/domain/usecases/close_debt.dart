import 'package:saisho_kakeibo/core/error/failure.dart';
import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/debts/domain/repositories/debt_repository.dart';

final class CloseDebtParams {
  const new({required this.id, required this.closedOn});

  final int id;

  /// The day it was paid off; `null` opens it again.
  final LocalDate? closedOn;
}

/// Marks a debt I owe as paid off, or opens it again (RF-09). Only I know
/// when it is: the app counts what I pay, not what the bank says is left.
class CloseDebt implements UseCase<Future<Result<void>>, CloseDebtParams> {
  const new(this._repository);

  final DebtRepository _repository;

  @override
  Future<Result<void>> call(CloseDebtParams params) async {
    switch (await _repository.findDebt(params.id)) {
      case Ok(value: final Debt debt) when debt.iOwe:
        return switch (await _repository.saveDebt(
          debt.copyWith(closedOn: params.closedOn),
        )) {
          Ok() => const Ok(null),
          Err(:final failure) => Err(failure),
        };
      case Ok():
        return Err(ValidationFailure('${params.id} is no debt I owe.'));
      case Err(:final failure):
        return Err(failure);
    }
  }
}
