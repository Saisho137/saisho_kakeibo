import 'package:saisho_kakeibo/core/text/text_normalizer.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';

/// Notes to suggest while writing one (RF-07).
abstract final class NoteSuggestions {
  static const int maxOptions = 6;

  /// Those of [uses] (newest first) that contain what is [typed]: first
  /// the ones written with the payee [payeeId], then the others of the
  /// category [categoryId]. The same note is offered once, and not when it
  /// is already typed whole.
  static List<String> of(
    List<NoteUse> uses, {
    required String typed,
    int? payeeId,
    int? categoryId,
  }) {
    final key = TextNormalizer.key(typed);
    final options = <String, String>{};
    void add(bool Function(NoteUse) matches) {
      for (final use in uses.where(matches)) {
        final noteKey = TextNormalizer.key(use.note);
        if (noteKey == key || !noteKey.contains(key)) continue;
        options.putIfAbsent(noteKey, () => use.note);
      }
    }

    if (payeeId != null) add((use) => use.payeeId == payeeId);
    if (categoryId != null) add((use) => use.categoryId == categoryId);
    return options.values.take(maxOptions).toList();
  }
}
