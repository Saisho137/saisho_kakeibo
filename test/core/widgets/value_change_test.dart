import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/widgets/value_change.dart';

void main() {
  Widget figure(int value) => Directionality(
    textDirection: TextDirection.ltr,
    child: ValueChange(child: Text('$value', key: ValueKey(value))),
  );

  testWidgets('a new value cross-fades in, briefly', (tester) async {
    await tester.pumpWidget(figure(1));
    await tester.pumpWidget(figure(2));

    // Both while it changes.
    await tester.pump(ValueChange.duration ~/ 2);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.text('2'), findsOneWidget);
    expect(ValueChange.duration.inMilliseconds, lessThanOrEqualTo(250));
  });

  testWidgets('the same value does not animate', (tester) async {
    await tester.pumpWidget(figure(1));
    await tester.pumpWidget(figure(1));

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('1'), findsOneWidget);
  });
}
