import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';

part 'app_settings.freezed.dart';

/// How the Home groups movements over time (RF-14).
enum PeriodType { dynamic, monthly, yearly }

/// Theme choice; [system] follows the device.
enum AppThemeMode { system, light, dark }

/// The app's color themes, each with a light and a dark version. [sumi]
/// (ink) is the default.
enum AppPalette { sumi, ai, fuji, urushi }

/// Accounts summed by the Home Balance (RF-17).
enum BalanceFilter { cash, bank, both }

/// User configuration. It lives in the database so it travels in backups
/// (RT-02).
@freezed
abstract class AppSettings with _$AppSettings {
  const factory({
    @Default('COP') String mainCurrencyCode,
    @Default(PeriodType.dynamic) PeriodType periodType,

    /// Start day of monthly periods and fallback of dynamic ones (RF-05).
    @Default(27) int cutoffDay,

    /// Days since the last period start before Salary suggests a new one.
    @Default(21) int minDaysBetweenPeriods,
    @Default(true) bool notificationsEnabled,

    /// Time of every reminder, in minutes after midnight (RT-11).
    @Default(8 * 60) int reminderMinutes,
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default(AppPalette.sumi) AppPalette palette,
    @Default(BalanceFilter.both) BalanceFilter balanceFilter,

    /// Whether each period starts with what the one before left, as
    /// Monefy's *Carry over* (RF-17). Off, the Balance is only the period's
    /// own movements.
    @Default(true) bool carryOver,

    /// Whether a notification asks to export a backup each month (RF-12).
    @Default(false) bool backupReminder,

    /// The day of the last backup exported, or of the one imported.
    LocalDate? lastBackup,

    /// Whether the tutorial was finished or skipped. While false, the Home
    /// shows it. A new database starts with false (its seed); anything
    /// else, such as the settings still loading, counts as seen.
    @Default(true) bool tutorialSeen,
  }) = _AppSettings;
}
