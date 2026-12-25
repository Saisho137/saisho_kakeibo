import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saisho_kakeibo/core/config/licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lists the licenses of the app and its fonts', () async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    registerLicenses();

    final texts = {
      await for (final entry in LicenseRegistry.licenses)
        entry.packages.single: entry.paragraphs.map((p) => p.text).join('\n'),
    };

    expect(texts.keys, ['Kakeibo', 'Manrope', 'Courgette']);
    expect(texts['Kakeibo'], contains('PolyForm Strict License 1.0.0'));
    expect(texts['Manrope'], contains('SIL OPEN FONT LICENSE'));
    expect(texts['Courgette'], contains('SIL OPEN FONT LICENSE'));
  });
}
