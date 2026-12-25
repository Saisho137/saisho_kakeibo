import 'package:drift/drift.dart';
import 'package:saisho_kakeibo/core/database/app_database.dart';
import 'package:saisho_kakeibo/core/settings/app_settings.dart';

extension SettingsRowMapper on SettingsRow {
  AppSettings toEntity() => AppSettings(
    mainCurrencyCode: mainCurrencyCode,
    periodType: periodType,
    cutoffDay: cutoffDay,
    minDaysBetweenPeriods: minDaysBetweenPeriods,
    notificationsEnabled: notificationsEnabled,
    reminderMinutes: reminderMinutes,
    themeMode: themeMode,
    palette: palette,
    balanceFilter: balanceFilter,
    backupReminder: backupReminder,
    lastBackup: lastBackup,
    carryOver: carryOver,
    tutorialSeen: tutorialSeen,
  );
}

extension SettingsCompanionMapper on AppSettings {
  SettingsTableCompanion toCompanion() => SettingsTableCompanion(
    mainCurrencyCode: Value(mainCurrencyCode),
    periodType: Value(periodType),
    cutoffDay: Value(cutoffDay),
    minDaysBetweenPeriods: Value(minDaysBetweenPeriods),
    notificationsEnabled: Value(notificationsEnabled),
    reminderMinutes: Value(reminderMinutes),
    themeMode: Value(themeMode),
    palette: Value(palette),
    balanceFilter: Value(balanceFilter),
    backupReminder: Value(backupReminder),
    lastBackup: Value(lastBackup),
    carryOver: Value(carryOver),
    tutorialSeen: Value(tutorialSeen),
  );
}
