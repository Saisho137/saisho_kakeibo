import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('a prefix icon is centered on its text', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
            TextField(
              decoration: InputDecoration(
                hintText: 'Note',
                prefixIcon: Icon(Icons.draw_outlined),
              ),
            ),
          ],
        ),
      ),
    );

    for (final (icon, hint) in [
      (Icons.search_rounded, 'Search'),
      (Icons.draw_outlined, 'Note'),
    ]) {
      // A taller icon would push the text, aligned to the top, above it.
      expect(
        tester.getCenter(find.byIcon(icon)).dy,
        moreOrLessEquals(tester.getCenter(find.text(hint)).dy, epsilon: 0.5),
        reason: hint,
      );
    }
  });
}
