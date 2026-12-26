// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kakeibo';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get paletteSumi => 'Sumi';

  @override
  String get paletteSumiHint => 'Ink';

  @override
  String get paletteAi => 'Ai';

  @override
  String get paletteAiHint => 'Indigo';

  @override
  String get paletteFuji => 'Fuji';

  @override
  String get paletteFujiHint => 'Wisteria';

  @override
  String get paletteUrushi => 'Urushi';

  @override
  String get paletteUrushiHint => 'Lacquer & gold';

  @override
  String get settingsSectionPeriods => 'Periods';

  @override
  String get settingsSectionCurrencies => 'Currencies';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsMainCurrency => 'Main currency';

  @override
  String get settingsCutoffDay => 'Cutoff day';

  @override
  String get settingsCutoffDayHint =>
      'Monthly periods start on this day. Days missing in a month fall on its last day.';

  @override
  String get settingsMinDays => 'Min days between salary periods';

  @override
  String settingsMinDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsReminderTime => 'Reminder time';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsLicenses => 'Licenses';

  @override
  String get settingsLicensesHint =>
      'Kakeibo and the software it is built with';

  @override
  String get settingsLegalese =>
      '© 2026 Santiago Betancur Duque\nFree for personal use';

  @override
  String settingsVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get currencyAdd => 'Add currency';

  @override
  String get currencyBuiltIn => 'Built-in';

  @override
  String get currencyNewTitle => 'New currency';

  @override
  String currencyEditTitle(String code) {
    return 'Edit $code';
  }

  @override
  String get currencyCode => 'Code';

  @override
  String get currencyCodeHint => 'Three letters, such as EUR';

  @override
  String get currencySymbol => 'Symbol';

  @override
  String get currencyDecimals => 'Decimals';

  @override
  String get currencyDecimalsWarning =>
      'Decimals can\'t be changed after creating the currency.';

  @override
  String get currencyDecimalsLocked =>
      'Decimals can\'t be changed: every amount is stored with them.';

  @override
  String get currencyThousandsSeparator => 'Thousands separator';

  @override
  String get currencyDecimalSeparator => 'Decimal separator';

  @override
  String get currencySeparatorDot => 'Dot';

  @override
  String get currencySeparatorComma => 'Comma';

  @override
  String get currencySeparatorSpace => 'Space';

  @override
  String get currencySeparatorNone => 'None';

  @override
  String currencyPreview(String amount) {
    return 'Preview: $amount';
  }

  @override
  String get currencyErrorCode => 'Use three letters, A to Z.';

  @override
  String get currencyErrorDuplicate => 'That currency already exists.';

  @override
  String get currencyErrorSymbol => 'Use 1 to 4 characters.';

  @override
  String get currencyErrorSeparators => 'Separators must be different.';

  @override
  String get currencyDeleteTooltip => 'Delete currency';

  @override
  String currencyDeleteTitle(String code) {
    return 'Delete $code?';
  }

  @override
  String get currencyDeleteMessage => 'This can\'t be undone.';

  @override
  String get currencyBuiltInLocked => 'Built-in currencies can\'t be deleted.';

  @override
  String get currencyMainLocked => 'The main currency can\'t be deleted.';

  @override
  String get currencyNotFound => 'This currency no longer exists.';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get settingsSectionBalance => 'Balance';

  @override
  String get currencyInUseLocked =>
      'Currencies used by an account can\'t be deleted.';

  @override
  String get iconPickerTitle => 'Icon';

  @override
  String get colorPickerTitle => 'Color';

  @override
  String get iconGroupFood => 'Food';

  @override
  String get iconGroupTransport => 'Transport';

  @override
  String get iconGroupHome => 'Home';

  @override
  String get iconGroupHealth => 'Health';

  @override
  String get iconGroupShopping => 'Shopping';

  @override
  String get iconGroupLeisure => 'Leisure';

  @override
  String get iconGroupEducation => 'Education';

  @override
  String get iconGroupFinance => 'Finance';

  @override
  String get iconGroupPeople => 'People';

  @override
  String get iconGroupOther => 'Other';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsTotalBalance => 'Total balance';

  @override
  String get accountsBalance => 'Balance';

  @override
  String get currencyMenuTooltip => 'Currency';

  @override
  String get accountsShowArchived => 'Show archived';

  @override
  String accountsEmpty(String currency) {
    return 'No accounts in $currency yet.';
  }

  @override
  String get accountGroupCashAndBank => 'Cash & bank';

  @override
  String get accountGroupCreditCards => 'Credit cards';

  @override
  String get accountGroupInvestments => 'Investments';

  @override
  String get accountMainMarker => 'Main account';

  @override
  String get accountInBalanceMarker => 'Included in Balance';

  @override
  String get accountArchived => 'Archived';

  @override
  String get accountFree => 'Free';

  @override
  String accountCreditLeft(String amount) {
    return '$amount left';
  }

  @override
  String accountCreditLeftWithDay(String amount, int day) {
    return '$amount left · day $day';
  }

  @override
  String get accountNewTooltip => 'New account';

  @override
  String get accountNewTitle => 'New account';

  @override
  String accountEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get accountNotFound => 'This account no longer exists.';

  @override
  String get accountType => 'Type';

  @override
  String get accountTypeLocked =>
      'The type can\'t be changed after creating the account.';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeInvestment => 'Investment';

  @override
  String get accountTypePocket => 'Pocket';

  @override
  String get accountIconTooltip => 'Change icon';

  @override
  String get accountName => 'Name';

  @override
  String get accountErrorName => 'Enter a name.';

  @override
  String get accountChangeColor => 'Change color';

  @override
  String get accountParent => 'Parent account';

  @override
  String get accountErrorParent => 'Choose a bank account.';

  @override
  String get accountParentNone =>
      'Create a bank account first: pockets live inside one.';

  @override
  String get accountPocketCurrency =>
      'A pocket uses the currency of its parent account.';

  @override
  String get accountCurrency => 'Currency';

  @override
  String get accountCurrencyLocked =>
      'The currency can\'t be changed: the account has movements.';

  @override
  String get accountOpening => 'Opening balance';

  @override
  String get accountCurrentDebt => 'Current debt';

  @override
  String get accountOpeningBankHint => 'Money outside its pockets';

  @override
  String get accountErrorAmount => 'Enter a valid amount.';

  @override
  String get accountOpeningDate => 'Opening date';

  @override
  String get accountCreditLimit => 'Credit limit';

  @override
  String get accountErrorCreditLimit => 'Enter a limit above zero.';

  @override
  String get accountPaymentDay => 'Payment day';

  @override
  String get accountPaymentDayUnset => 'Not set';

  @override
  String get accountIncludeInBalance => 'Include in Balance';

  @override
  String get accountMain => 'Main account';

  @override
  String get accountMainHint => 'Used when a category has no history yet.';

  @override
  String get accountMainLocked =>
      'Mark another bank account as main to change it.';

  @override
  String get accountMainStays =>
      'The main account can\'t be archived or deleted.';

  @override
  String get accountArchiveTooltip => 'Archive';

  @override
  String get accountUnarchiveTooltip => 'Restore';

  @override
  String get accountDeleteTooltip => 'Delete account';

  @override
  String accountDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get accountDeleteMessage =>
      'The account will be removed. Archive it instead to keep it out of sight.';

  @override
  String accountDeleteWithPocketsMessage(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pockets',
      one: 'pocket',
    );
    return 'Its $_temp0 will be deleted too: $names. This can\'t be undone. Archive it instead to keep it out of sight.';
  }

  @override
  String get accountDeleteWithPocketsAction => 'Delete all';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryTypeExpense => 'Expense';

  @override
  String get categoryTypeIncome => 'Income';

  @override
  String get categoryTypeTransfer => 'Transfer';

  @override
  String categoriesArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String get categoriesEmpty => 'No categories yet.';

  @override
  String get categoryCoreMarker => 'Core category';

  @override
  String get categoryNoPillar => 'No pillar';

  @override
  String get categoryDebtPillar => 'By category';

  @override
  String get categoryNewTooltip => 'New category';

  @override
  String get categoryNewTitle => 'New category';

  @override
  String categoryEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get categoryNotFound => 'This category no longer exists.';

  @override
  String get categoryType => 'Type';

  @override
  String get categoryTypeLocked =>
      'The type can\'t be changed after creating the category.';

  @override
  String get categoryIconTooltip => 'Change icon';

  @override
  String get categoryName => 'Name';

  @override
  String get categoryErrorName => 'Enter a name.';

  @override
  String categoryErrorDuplicate(String type) {
    return 'Another $type category has this name.';
  }

  @override
  String get categoryChangeColor => 'Change color';

  @override
  String get categoryPillar => 'Pillar';

  @override
  String get categoryErrorPillar => 'Pick a pillar.';

  @override
  String get categoryDebtPillarHint =>
      'Each payment counts in the category you choose for it, and in its pillar.';

  @override
  String get categoryNoPillarHint =>
      'It doesn\'t belong to a pillar: it shows as No pillar in the chart.';

  @override
  String get categoryCoreHint =>
      'Core category: it can be renamed, but not archived or deleted.';

  @override
  String get categoryReset => 'Reset to default';

  @override
  String get categoryArchiveTooltip => 'Archive';

  @override
  String get categoryUnarchiveTooltip => 'Restore';

  @override
  String get categoryArchivedHint =>
      'Archived: it\'s out of the quick entry grid and keeps its history.';

  @override
  String get categoryDeleteTooltip => 'Delete category';

  @override
  String categoryDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get categoryDeleteNoMovements =>
      'It has no movements. This can\'t be undone.';

  @override
  String categoryDeleteMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count movements move',
      one: 'Its movement moves',
    );
    return '$_temp0 to the category you pick. This can\'t be undone.';
  }

  @override
  String get categoryDeleteTarget => 'Move to';

  @override
  String get pillarsTooltip => 'Pillars';

  @override
  String get pillarsTitle => 'Pillars';

  @override
  String get pillarsHint =>
      'Pillars classify expenses. Rename them or change their color.';

  @override
  String get pillarEditTitle => 'Edit pillar';

  @override
  String get pillarName => 'Name';

  @override
  String get pillarErrorName => 'Enter a name.';

  @override
  String get pillarErrorDuplicate => 'Another pillar has this name.';

  @override
  String get pillarColorInUse => 'Colors of other pillars are not available.';

  @override
  String get actionClose => 'Close';

  @override
  String get accountEditTooltip => 'Edit account';

  @override
  String get accountAdjustBalance => 'Adjust balance';

  @override
  String get accountUpdateValue => 'Update value';

  @override
  String get accountDetailNotFound => 'This account no longer exists.';

  @override
  String get adjustRealBalance => 'Real balance';

  @override
  String get adjustCurrentValue => 'Current value';

  @override
  String get adjustCurrentDebt => 'Current debt';

  @override
  String get adjustHint =>
      'The difference is saved as an adjustment: it moves no income, expense or transfer total.';

  @override
  String adjustDifference(String amount) {
    return 'Difference: $amount';
  }

  @override
  String get adjustErrorAmount => 'Enter an amount.';

  @override
  String get movementAdjustment => 'Balance adjustment';

  @override
  String get movementPending => 'Pending';

  @override
  String movementTransferTo(String name) {
    return 'To $name';
  }

  @override
  String movementTransferFrom(String name) {
    return 'From $name';
  }

  @override
  String get movementDeleteAdjustmentTitle => 'Delete this adjustment?';

  @override
  String get movementDeleteAdjustmentMessage =>
      'The balance goes back to what it was without it.';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get homeNewExpense => 'Expense';

  @override
  String get homeNewIncome => 'Income';

  @override
  String get entrySearchHint => 'Search categories and entities';

  @override
  String get entryEntities => 'Entities';

  @override
  String get entryNoMatches => 'Nothing matches.';

  @override
  String get movementAccount => 'Account';

  @override
  String get movementPayee => 'Entity';

  @override
  String get movementNote => 'Note';

  @override
  String get movementStartsPeriod => 'Starts period';

  @override
  String get movementStartsPeriodHint => 'A new period starts on this date.';

  @override
  String get movementConfirm => 'Confirm';

  @override
  String get movementChangeCategory => 'Change category';

  @override
  String get movementDeleteTooltip => 'Delete movement';

  @override
  String get movementDeleteTitle => 'Delete this movement?';

  @override
  String get movementDeleteMessage => 'This can\'t be undone.';

  @override
  String get movementDeleteRecurringToo => 'Delete its recurring movement too';

  @override
  String get movementDeleteRecurringTooHint =>
      'Otherwise it comes back with the next period.';

  @override
  String get movementNotFound => 'This movement no longer exists.';

  @override
  String get movementErrorAmount => 'Enter an amount above zero.';

  @override
  String get movementErrorAccount => 'Pick an account.';

  @override
  String get movementErrorCategory => 'Pick a category.';

  @override
  String movementResult(String amount) {
    return '= $amount';
  }

  @override
  String get keypadBackspace => 'Delete';

  @override
  String get keypadEquals => 'Equals';

  @override
  String get keypadAdd => 'Plus';

  @override
  String get keypadSubtract => 'Minus';

  @override
  String get keypadMultiply => 'Times';

  @override
  String get keypadDivide => 'Divided by';

  @override
  String get homeNewTransfer => 'Transfer';

  @override
  String get accountTransfer => 'Transfer';

  @override
  String get transferNewTitle => 'New transfer';

  @override
  String get transferEditTitle => 'Transfer';

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String get transferSent => 'Sent';

  @override
  String get transferReceived => 'Received';

  @override
  String get transferCategory => 'Category';

  @override
  String get transferErrorTo => 'Pick the account that receives it.';

  @override
  String get transferErrorSame => 'Pick two different accounts.';

  @override
  String get transferInternalHint =>
      'Between an account and its own pockets: it doesn\'t add to the Transfers total.';

  @override
  String get transferDeleteTooltip => 'Delete transfer';

  @override
  String get transferDeleteTitle => 'Delete this transfer?';

  @override
  String get settingsCarryOver => 'Carry over';

  @override
  String get settingsCarryOverHint =>
      'Each period starts with what the previous one left. Off, the Balance shows only the period\'s movements.';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get periodStartNow => 'Start new period now';

  @override
  String get periodStartNowHint =>
      'Use it only when no salary started the period.';

  @override
  String get periodStartNowTitle => 'Start a new period today?';

  @override
  String get periodStartNowMessage =>
      'Periods usually start with a salary marked \"Starts period\". You can undo this start here.';

  @override
  String get periodStartAction => 'Start';

  @override
  String get periodStarted => 'A new period starts today.';

  @override
  String get periodAlreadyStarted => 'A period already starts today.';

  @override
  String periodManualStart(String date) {
    return 'Manual start · $date';
  }

  @override
  String get periodRemoveStartTooltip => 'Undo this start';

  @override
  String periodRemoveStartTitle(String date) {
    return 'Undo the start of $date?';
  }

  @override
  String get periodRemoveStartMessage => 'Its period joins the previous one.';

  @override
  String periodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String periodSince(String start) {
    return 'Since $start';
  }

  @override
  String get accountNoMovementsInPeriod => 'No movements in this period.';

  @override
  String get homeQuickMenuTooltip => 'Quick menu';

  @override
  String get homeNavigationTooltip => 'Go to';

  @override
  String get homeIncome => 'Income';

  @override
  String get homeExpenses => 'Expenses';

  @override
  String get homeTransfers => 'Transfers';

  @override
  String get homeBalance => 'Balance';

  @override
  String get quickMenuPeriod => 'Period';

  @override
  String get periodTypeDynamic => 'Dynamic';

  @override
  String get periodTypeMonthly => 'Monthly';

  @override
  String get periodTypeYearly => 'Year';

  @override
  String get quickMenuCurrency => 'Currency';

  @override
  String get quickMenuBalance => 'Balance';

  @override
  String get balanceFilterCash => 'Cash';

  @override
  String get balanceFilterBank => 'Bank';

  @override
  String get balanceFilterBoth => 'Both';

  @override
  String get homeFilterAll => 'All accounts';

  @override
  String get homeFilterCash => 'Cash';

  @override
  String get homeFilterBank => 'Bank accounts';

  @override
  String get quickMenuTheme => 'Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get donutNoPillar => 'No pillar';

  @override
  String get homeHistoryTooltip => 'History';

  @override
  String get historyByDay => 'By day';

  @override
  String get historyByCategory => 'By category';

  @override
  String get historyCloseTooltip => 'Close the history';

  @override
  String historyDayMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements',
      one: '1 movement',
    );
    return '$_temp0';
  }

  @override
  String historyDayBalance(String amount) {
    return 'Balance of the day: $amount';
  }

  @override
  String get historyCarryOver => 'Carry over';

  @override
  String get historyEmpty => 'No movements in this period.';

  @override
  String historyCategoryShare(String percent, String type) {
    return '$percent of $type';
  }

  @override
  String get historyAllTime => 'All time';

  @override
  String get historyDebtPaymentsHint => 'Already counted above';

  @override
  String get recurringTitle => 'Recurring';

  @override
  String get recurringNewTooltip => 'New recurring';

  @override
  String get recurringEmpty =>
      'No recurring movements yet. Add your fixed expenses, transfers and incomes.';

  @override
  String get recurringNewTitle => 'New recurring';

  @override
  String get recurringEditTitle => 'Edit recurring';

  @override
  String get recurringNotFound => 'This recurring movement no longer exists.';

  @override
  String get recurringCadence => 'Creates its pending movement';

  @override
  String get recurringCadencePeriod => 'Each period';

  @override
  String get recurringCadenceMonthly => 'Each month';

  @override
  String get recurringCadencePeriodHint =>
      'When a salary or a manual start begins a period.';

  @override
  String get recurringCadenceMonthlyHint => 'On the cutoff day, every month.';

  @override
  String get recurringAmount => 'Amount';

  @override
  String get recurringToAmount => 'Received';

  @override
  String get recurringFrom => 'From';

  @override
  String get recurringTo => 'To';

  @override
  String get recurringCategory => 'Category';

  @override
  String get recurringPaysDebt => 'Pays a debt';

  @override
  String get recurringPaysDebtHint =>
      'It adds to what you have paid, and stops once the debt is paid off.';

  @override
  String get recurringDueDay => 'Due day';

  @override
  String get recurringNoDueDay => 'None';

  @override
  String recurringDueDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get recurringDueDayHint =>
      'Expenses and transfers are created at the period start; this day is for the reminder. Incomes are dated on it.';

  @override
  String get recurringClearDueDay => 'No due day';

  @override
  String get recurringRemind => 'Remind me on due day';

  @override
  String get recurringFirstHint =>
      'Its first pending movement comes with the next period.';

  @override
  String get recurringDraftHint => 'Saving it saves the movement too.';

  @override
  String get recurringPaused => 'Paused';

  @override
  String get recurringActiveTooltip => 'Active';

  @override
  String get recurringDeleteTooltip => 'Delete recurring';

  @override
  String get recurringDeleteTitle => 'Delete this recurring movement?';

  @override
  String get recurringDeleteMessage => 'The movements it already created stay.';

  @override
  String get movementMakeRecurring => 'Make recurring';

  @override
  String get movementEditRecurring => 'Edit recurring';

  @override
  String get reminderChannelName => 'Reminders';

  @override
  String get reminderChannelDescription =>
      'Due days of recurring movements, credit cards and debts, and the monthly backup.';

  @override
  String reminderRecurringTitle(String name) {
    return '$name is due today';
  }

  @override
  String reminderRecurringBody(String amount) {
    return '$amount · Confirm it in Kakeibo.';
  }

  @override
  String reminderCardTitle(String name) {
    return '$name payment day';
  }

  @override
  String get reminderCardBody => 'Pay your credit card today.';

  @override
  String get debtsTitle => 'Debts';

  @override
  String get debtsNewTooltip => 'New debt';

  @override
  String get debtsIOwe => 'I owe';

  @override
  String get debtsOwedToMe => 'Owed to me';

  @override
  String get debtsTotalPending => 'Total pending';

  @override
  String get debtsTotalPaid => 'Total paid';

  @override
  String debtsLeft(String amount) {
    return '$amount left';
  }

  @override
  String debtsPaid(String amount) {
    return '$amount paid';
  }

  @override
  String get debtsPaidCaption => 'paid';

  @override
  String debtsLoan(String amount) {
    return 'loan $amount';
  }

  @override
  String debtsDueDay(int day) {
    return 'due day $day';
  }

  @override
  String debtsDueDate(String date) {
    return 'due $date';
  }

  @override
  String get debtsCreditCards => 'Credit cards';

  @override
  String debtsPaidOff(int count) {
    return 'Paid off ($count)';
  }

  @override
  String get debtsEmptyIOwe =>
      'Nothing to pay back. Register a credit here; loans you receive show up on their own.';

  @override
  String get debtsEmptyOwedToMe =>
      'Nobody owes you. Loans you give show up here.';

  @override
  String get debtPending => 'Pending';

  @override
  String debtInitial(String amount) {
    return 'Registered with $amount';
  }

  @override
  String get debtPaidSoFar => 'Paid so far';

  @override
  String debtPaidBefore(String amount) {
    return '$amount before Kakeibo';
  }

  @override
  String get debtMarkPaidOff => 'Mark as paid off';

  @override
  String get debtReopen => 'Reopen';

  @override
  String get debtPaidOffLabel => 'Paid off';

  @override
  String get debtEditPending => 'Edit pending';

  @override
  String get debtEditPendingHint => 'What is pending now. No money moves.';

  @override
  String get debtEditTooltip => 'Edit debt';

  @override
  String get debtDeleteTooltip => 'Delete debt';

  @override
  String debtDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get debtDeleteMessage => 'It has no movements yet.';

  @override
  String get debtMovements => 'Movements';

  @override
  String get debtNoMovements => 'No payments yet.';

  @override
  String get debtNotFound => 'This debt no longer exists.';

  @override
  String get debtNewTitle => 'New debt';

  @override
  String debtEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get debtName => 'Name';

  @override
  String get debtNameHint =>
      'Its entity: find it by this name when paying. Add the bank if it helps.';

  @override
  String get debtCurrency => 'Currency';

  @override
  String get debtCurrencyLocked => 'A debt with movements keeps its currency.';

  @override
  String get debtPendingAmount => 'Pending amount';

  @override
  String get debtPendingHint => 'What is left to collect.';

  @override
  String get debtLoanAmount => 'Loan amount (optional)';

  @override
  String get debtLoanAmountHint =>
      'Only for reference: payments don\'t lower it.';

  @override
  String get debtOpeningPaid => 'Already paid (optional)';

  @override
  String get debtOpeningPaidHint =>
      'What you paid before using Kakeibo: the count starts here.';

  @override
  String get debtInstallment => 'Installment (optional)';

  @override
  String get debtInstallmentHint => 'Prefills the amount when you pay.';

  @override
  String get debtDueDay => 'Due day (optional)';

  @override
  String get debtDueDate => 'Due date (optional)';

  @override
  String get debtNone => 'None';

  @override
  String get debtClearDue => 'Clear';

  @override
  String get debtChangeColor => 'Change color';

  @override
  String get debtErrorName => 'Enter a name.';

  @override
  String debtErrorNameTooLong(int max) {
    return 'Use $max characters at most.';
  }

  @override
  String get debtErrorPending => 'Enter a valid amount.';

  @override
  String get debtErrorInstallment => 'Enter an installment above zero.';

  @override
  String get movementDebt => 'Debt';

  @override
  String get movementNoDebts => 'No open debts yet: add one';

  @override
  String get movementLeaveDebtPayment => 'Not a debt payment';

  @override
  String get movementPickPaidCategory => 'What is this payment for?';

  @override
  String get movementNewDebt => 'New debt';

  @override
  String movementDebtOption(String name, String pending) {
    return '$name · $pending left';
  }

  @override
  String movementDebtOptionPaid(String name, String paid) {
    return '$name · $paid paid';
  }

  @override
  String get movementErrorDebt => 'Pick the debt.';

  @override
  String get movementErrorDebtPayee => 'Enter who it is with.';

  @override
  String get movementErrorDebtName => 'Enter the debt\'s name.';

  @override
  String get movementDebtName => 'Debt name';

  @override
  String get movementDebtPending => 'Loan amount';

  @override
  String get movementDebtPendingHint =>
      'The whole loan; the amount received when empty.';

  @override
  String get debtPay => 'Pay';

  @override
  String get debtCollect => 'Collect';

  @override
  String get reminderDebtBody => 'Pay it in Kakeibo.';

  @override
  String reminderDebtInstallmentBody(String amount) {
    return 'Installment $amount.';
  }

  @override
  String reminderCollectTitle(String name) {
    return 'Collect $name today';
  }

  @override
  String reminderCollectBody(String amount) {
    return '$amount still owed to you.';
  }

  @override
  String get payeesTitle => 'Entities';

  @override
  String get payeesThisPeriod => 'This period';

  @override
  String get payeesAllTime => 'All time';

  @override
  String get payeesSortTooltip => 'Sort';

  @override
  String get payeesSortSpent => 'Most spent';

  @override
  String get payeesSortUsed => 'Most used';

  @override
  String get payeesSortName => 'A-Z';

  @override
  String get payeesSearchHint => 'Search entities';

  @override
  String get payeesEmptyPeriod => 'No entities with movements in this period.';

  @override
  String get payeesEmpty =>
      'No entities yet. They are created when you type them in a movement.';

  @override
  String payeesCount(int count) {
    return '×$count';
  }

  @override
  String get payeeNotFound => 'This entity no longer exists.';

  @override
  String get payeeMovementCount => 'Movements';

  @override
  String get payeeAveragePrice => 'Average price';

  @override
  String get payeeLastPrice => 'Last price';

  @override
  String get payeePriceChart => 'Price over time';

  @override
  String get payeeMovements => 'Movements';

  @override
  String get payeeMoreTooltip => 'More actions';

  @override
  String get payeeRename => 'Rename';

  @override
  String get payeeName => 'Name';

  @override
  String get payeeErrorName => 'Enter a name.';

  @override
  String get payeeErrorNameTaken =>
      'Another entity has this name: merge into it instead.';

  @override
  String payeeRenameDebt(String name) {
    return 'The debt $name is renamed too.';
  }

  @override
  String get payeeMerge => 'Merge into…';

  @override
  String payeeMergeTitle(String name) {
    return 'Merge $name into…';
  }

  @override
  String payeeMergeConfirmTitle(String name) {
    return 'Merge into $name?';
  }

  @override
  String payeeMergeMessage(String from, String into) {
    return 'The movements of $from move to $into, and $from is deleted.';
  }

  @override
  String get payeeMergeAction => 'Merge';

  @override
  String payeeDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get payeeDeleteMessage => 'Its movements stay, without entity.';

  @override
  String payeeDeleteBlocked(String name) {
    return 'It is the debt $name: rename it or merge it instead.';
  }

  @override
  String payeeIsDebt(String name) {
    return 'Debt: $name';
  }

  @override
  String donutSectionSemantics(String name, int percent) {
    return '$name, $percent%';
  }

  @override
  String get donutNewExpenseHint => 'add an expense';

  @override
  String get donutShowPillarsHint => 'show the pillars';

  @override
  String get donutShowCategoriesHint => 'show the categories';

  @override
  String colorSwatchSemantics(int number) {
    return 'Color $number';
  }

  @override
  String get debtIconTooltip => 'Change icon';

  @override
  String get payeeNoMovements =>
      'No movements in this currency. Merge or delete this entity if you no longer need it.';

  @override
  String get movementNewExpenseTitle => 'New expense';

  @override
  String get movementNewIncomeTitle => 'New income';

  @override
  String get movementEditExpenseTitle => 'Expense';

  @override
  String get movementEditIncomeTitle => 'Income';

  @override
  String get movementChooseCategory => 'Choose category';

  @override
  String get movementChooseAccount => 'Choose account';

  @override
  String get movementChooseDate => 'Change date';

  @override
  String get historySelectionClear => 'Cancel selection';

  @override
  String get entryAddCategory => 'Add';

  @override
  String get entryDebtPaymentHint => 'Pick the debt, then what it is for';

  @override
  String get movementPickToSave => 'Choose a category to save';

  @override
  String get settingsSectionHelp => 'Help';

  @override
  String get settingsTutorial => 'Repeat the tutorial';

  @override
  String get settingsTutorialHint => 'A one-minute tour of Kakeibo';

  @override
  String get tutorialSkip => 'Skip tutorial';

  @override
  String get tutorialSkipped =>
      'You can take the tutorial later from Settings.';

  @override
  String get tutorialStart => 'Start';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialBack => 'Back';

  @override
  String get tutorialFinish => 'Finish';

  @override
  String get tutorialRecord => 'Record an expense';

  @override
  String tutorialProgress(int step, int total) {
    return '$step of $total';
  }

  @override
  String get tutorialWelcomeTitle => 'Welcome to Kakeibo';

  @override
  String get tutorialWelcomeBody =>
      'See where your money goes and why you spend it. This tour takes about a minute, and you can leave it at any time.';

  @override
  String get tutorialMovementsTitle => 'Record your movements';

  @override
  String get tutorialMovementsBody =>
      'The red − is an expense and the green + an income. ⇄ moves money between your own accounts, such as paying your credit card, so it is neither of them.';

  @override
  String get tutorialChartTitle => 'See where it goes';

  @override
  String get tutorialChartBody =>
      'Each section will be a category of your expenses. The thin outer border is its pillar: Survival, Leisure, Culture or Extras.';

  @override
  String get tutorialPeriodTitle => 'From salary to salary';

  @override
  String get tutorialPeriodBody =>
      'When you record a salary, a new period can start. Tap a date or swipe the chart to see another one; ☰ changes the type of period.';

  @override
  String get tutorialBalanceTitle => 'The money you have to spend';

  @override
  String get tutorialBalanceBody =>
      'This is your Balance. Tap it to open the history.';

  @override
  String get tutorialHistoryTitle => 'Your history';

  @override
  String get tutorialHistoryBody =>
      'Tap a movement to edit it, or press and hold it to delete it. The icon next to the Balance groups them by category.';

  @override
  String get tutorialMenuTitle => 'Everything else is here';

  @override
  String get tutorialMenuBody => 'Tap ⋮, at the top right, to open the menu.';

  @override
  String get tutorialAccountsTitle => 'Start with your accounts';

  @override
  String get tutorialAccountsBody =>
      'Open Cash and Bank and tap Adjust balance to type what you have today. You can also add credit cards, investments and pockets for your savings.';

  @override
  String get tutorialDebtsTitle => 'What you owe and are owed';

  @override
  String get tutorialDebtsBody =>
      'Keep your loans here: see how much you have paid and what others owe you. A debt never changes your Balance; its payments do.';

  @override
  String get tutorialRecurringTitle => 'What repeats';

  @override
  String get tutorialRecurringBody =>
      'Rent, subscriptions, savings: Kakeibo creates them for you as pending, and you only confirm them.';

  @override
  String get tutorialDoneTitle => 'You are ready';

  @override
  String get tutorialDoneBody =>
      'Record your first expense now, or explore on your own. This tutorial is always in Settings.';

  @override
  String get settingsSectionBackup => 'Backup';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHint =>
      'Everything in one file, saved where you choose. It is not encrypted: keep it somewhere private.';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupNever => 'No backup yet';

  @override
  String get backupReminder => 'Remind me every month';

  @override
  String get backupReminderHint => 'A notification to export a new backup';

  @override
  String get backupReminderOff =>
      'Turn on Reminders in Notifications to use it';

  @override
  String get reminderBackupTitle => 'Time for a backup';

  @override
  String get reminderBackupBody => 'Export it from Settings in Kakeibo.';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportHint => 'Replaces everything in the app with a backup';

  @override
  String get backupExportCsv => 'Export movements to CSV';

  @override
  String get backupExportCsvHint =>
      'To open them in Excel or Google Sheets. It can\'t be imported back.';

  @override
  String get backupSaved => 'File saved';

  @override
  String get backupRestored => 'Backup imported';

  @override
  String get backupNotABackup => 'This file is not a Kakeibo backup.';

  @override
  String get backupNewerVersion =>
      'This backup comes from a newer version. Update Kakeibo and try again.';

  @override
  String get backupDamaged => 'This backup is damaged and can\'t be imported.';

  @override
  String get backupReplaceTitle => 'Replace everything?';

  @override
  String backupReplaceDate(String date) {
    return 'Backup of $date';
  }

  @override
  String backupReplaceMovements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements',
      one: '1 movement',
    );
    return '$_temp0';
  }

  @override
  String backupReplaceAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get backupReplaceMessage =>
      'All the movements, accounts and settings you have now will be deleted and replaced with it. If you may need them, cancel and export a backup first.';

  @override
  String get backupReplaceAction => 'Replace';
}
