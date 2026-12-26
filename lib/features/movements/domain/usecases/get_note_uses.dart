import 'package:saisho_kakeibo/core/error/result.dart';
import 'package:saisho_kakeibo/core/usecase/usecase.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';
import 'package:saisho_kakeibo/features/movements/domain/repositories/movement_repository.dart';

/// The notes written in movements of a type, newest first, to suggest them.
class GetNoteUses
    implements UseCase<Future<Result<List<NoteUse>>>, MovementType> {
  const new(this._repository);

  final MovementRepository _repository;

  @override
  Future<Result<List<NoteUse>>> call(MovementType type) =>
      _repository.getNoteUses(type);
}
