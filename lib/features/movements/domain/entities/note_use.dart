import 'package:meta/meta.dart';

/// A note once written in a movement, with what it was written for, so
/// the forms can suggest it again.
@immutable
final class NoteUse {
  const new({required this.note, this.payeeId, this.categoryId});

  final String note;
  final int? payeeId;
  final int? categoryId;
}
