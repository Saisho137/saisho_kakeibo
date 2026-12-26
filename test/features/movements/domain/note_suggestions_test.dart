import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/note_use.dart';
import 'package:saisho_kakeibo/features/movements/domain/services/note_suggestions.dart';

void main() {
  const uses = [
    NoteUse(note: 'Weekly', payeeId: 1, categoryId: 10),
    NoteUse(note: 'Bread', categoryId: 10),
    NoteUse(note: 'Médico', payeeId: 2, categoryId: 11),
    NoteUse(note: 'weekly', categoryId: 10),
    NoteUse(note: 'Gifts', payeeId: 2, categoryId: 12),
  ];

  test("the payee's notes go first, then the category's, once each", () {
    expect(NoteSuggestions.of(uses, typed: '', payeeId: 2, categoryId: 10), [
      'Médico',
      'Gifts',
      'Weekly',
      'Bread',
    ]);
  });

  test('filters by what is typed, without accents or case', () {
    expect(NoteSuggestions.of(uses, typed: 'MED', payeeId: 2), ['Médico']);
    expect(NoteSuggestions.of(uses, typed: 'medico', payeeId: 2), isEmpty);
    expect(NoteSuggestions.of(uses, typed: ''), isEmpty);
  });
}
