import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds to the licenses page what Flutter does not collect by itself: the
/// app's own license and those of the bundled fonts. The ones of the
/// packages are already there.
void registerLicenses([AssetBundle? bundle]) {
  LicenseRegistry.addLicense(() async* {
    for (final (name, asset) in const [
      ('Kakeibo', 'LICENSE.md'),
      ('Manrope', 'assets/fonts/manrope/OFL.txt'),
      ('Courgette', 'assets/fonts/courgette/OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await (bundle ?? rootBundle).loadString(asset));
    }
  });
}
