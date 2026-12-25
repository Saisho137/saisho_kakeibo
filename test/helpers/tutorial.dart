import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';
import 'package:saisho_kakeibo/features/settings/domain/repositories/settings_repository.dart';

/// Marks the tutorial as seen, so that a test of the whole app starts on a
/// free Home. Call it after `configureDependencies`.
Future<void> skipTutorial() =>
    getIt<SettingsRepository>().save(const AppSettings());
