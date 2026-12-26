import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application name, shown in the task switcher and the Home bar.
  ///
  /// In en, this message translates to:
  /// **'Kakeibo'**
  String get appTitle;

  /// Fallback message for unexpected failures.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// Settings screen title and navigation entry.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// Settings section header: the color theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// Settings: the color theme picker.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Color theme name (a traditional Japanese color).
  ///
  /// In en, this message translates to:
  /// **'Sumi'**
  String get paletteSumi;

  /// What the color theme name means.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get paletteSumiHint;

  /// Color theme name (a traditional Japanese color).
  ///
  /// In en, this message translates to:
  /// **'Ai'**
  String get paletteAi;

  /// What the color theme name means.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get paletteAiHint;

  /// Color theme name (a traditional Japanese color).
  ///
  /// In en, this message translates to:
  /// **'Fuji'**
  String get paletteFuji;

  /// What the color theme name means.
  ///
  /// In en, this message translates to:
  /// **'Wisteria'**
  String get paletteFujiHint;

  /// Color theme name (a traditional Japanese color).
  ///
  /// In en, this message translates to:
  /// **'Urushi'**
  String get paletteUrushi;

  /// What the color theme name means.
  ///
  /// In en, this message translates to:
  /// **'Lacquer & gold'**
  String get paletteUrushiHint;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get settingsSectionPeriods;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get settingsSectionCurrencies;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// Setting: currency shown by default.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get settingsMainCurrency;

  /// Setting: day monthly periods start.
  ///
  /// In en, this message translates to:
  /// **'Cutoff day'**
  String get settingsCutoffDay;

  /// Explains the cutoff day.
  ///
  /// In en, this message translates to:
  /// **'Monthly periods start on this day. Days missing in a month fall on its last day.'**
  String get settingsCutoffDayHint;

  /// Setting: days before Salary suggests a new period.
  ///
  /// In en, this message translates to:
  /// **'Min days between salary periods'**
  String get settingsMinDays;

  /// Number of days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String settingsMinDaysValue(int count);

  /// Setting: global switch for notifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// Setting: time every reminder arrives.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsReminderTime;

  /// About: app version label.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// About: opens the licenses of the app, its fonts and its packages.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get settingsLicenses;

  /// About: under Licenses.
  ///
  /// In en, this message translates to:
  /// **'Kakeibo and the software it is built with'**
  String get settingsLicensesHint;

  /// Licenses page: copyright line.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Santiago Betancur Duque\nFree for personal use'**
  String get settingsLegalese;

  /// App version and build number.
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String settingsVersionValue(String version, String build);

  /// Action to create a currency.
  ///
  /// In en, this message translates to:
  /// **'Add currency'**
  String get currencyAdd;

  /// Marks COP and USD, which cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get currencyBuiltIn;

  /// Currency form title when creating.
  ///
  /// In en, this message translates to:
  /// **'New currency'**
  String get currencyNewTitle;

  /// Currency form title when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit {code}'**
  String currencyEditTitle(String code);

  /// Currency code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get currencyCode;

  /// Hint of the currency code field.
  ///
  /// In en, this message translates to:
  /// **'Three letters, such as EUR'**
  String get currencyCodeHint;

  /// Currency symbol field.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get currencySymbol;

  /// Currency decimals field.
  ///
  /// In en, this message translates to:
  /// **'Decimals'**
  String get currencyDecimals;

  /// Warning shown when creating a currency.
  ///
  /// In en, this message translates to:
  /// **'Decimals can\'t be changed after creating the currency.'**
  String get currencyDecimalsWarning;

  /// Shown when editing a currency.
  ///
  /// In en, this message translates to:
  /// **'Decimals can\'t be changed: every amount is stored with them.'**
  String get currencyDecimalsLocked;

  /// Currency field.
  ///
  /// In en, this message translates to:
  /// **'Thousands separator'**
  String get currencyThousandsSeparator;

  /// Currency field.
  ///
  /// In en, this message translates to:
  /// **'Decimal separator'**
  String get currencyDecimalSeparator;

  /// Separator option: a dot (.).
  ///
  /// In en, this message translates to:
  /// **'Dot'**
  String get currencySeparatorDot;

  /// Separator option: a comma (,).
  ///
  /// In en, this message translates to:
  /// **'Comma'**
  String get currencySeparatorComma;

  /// Separator option: a space.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get currencySeparatorSpace;

  /// Separator option: no separator.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get currencySeparatorNone;

  /// Live preview of the currency format.
  ///
  /// In en, this message translates to:
  /// **'Preview: {amount}'**
  String currencyPreview(String amount);

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Use three letters, A to Z.'**
  String get currencyErrorCode;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'That currency already exists.'**
  String get currencyErrorDuplicate;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Use 1 to 4 characters.'**
  String get currencyErrorSymbol;

  /// Validation error.
  ///
  /// In en, this message translates to:
  /// **'Separators must be different.'**
  String get currencyErrorSeparators;

  /// Tooltip of the delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete currency'**
  String get currencyDeleteTooltip;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete {code}?'**
  String currencyDeleteTitle(String code);

  /// Confirmation dialog body.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get currencyDeleteMessage;

  /// Why a currency can't be deleted.
  ///
  /// In en, this message translates to:
  /// **'Built-in currencies can\'t be deleted.'**
  String get currencyBuiltInLocked;

  /// Why a currency can't be deleted.
  ///
  /// In en, this message translates to:
  /// **'The main currency can\'t be deleted.'**
  String get currencyMainLocked;

  /// Shown when the edited currency is missing.
  ///
  /// In en, this message translates to:
  /// **'This currency no longer exists.'**
  String get currencyNotFound;

  /// Generic save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Generic cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Generic delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Settings section header: accounts included in the Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get settingsSectionBalance;

  /// Why a currency in use has no delete action.
  ///
  /// In en, this message translates to:
  /// **'Currencies used by an account can\'t be deleted.'**
  String get currencyInUseLocked;

  /// Icon picker dialog title.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconPickerTitle;

  /// Color picker dialog title.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorPickerTitle;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get iconGroupFood;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get iconGroupTransport;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get iconGroupHome;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get iconGroupHealth;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get iconGroupShopping;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Leisure'**
  String get iconGroupLeisure;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get iconGroupEducation;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get iconGroupFinance;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get iconGroupPeople;

  /// Icon picker group.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get iconGroupOther;

  /// Accounts screen title.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// Sum of every account of the selected currency.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get accountsTotalBalance;

  /// Sum of the accounts included in the Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accountsBalance;

  /// Tooltip of the currency picker of a screen.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyMenuTooltip;

  /// Menu option that also lists archived accounts.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get accountsShowArchived;

  /// Accounts screen without accounts in the selected currency.
  ///
  /// In en, this message translates to:
  /// **'No accounts in {currency} yet.'**
  String accountsEmpty(String currency);

  /// Accounts group header.
  ///
  /// In en, this message translates to:
  /// **'Cash & bank'**
  String get accountGroupCashAndBank;

  /// Accounts group header.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get accountGroupCreditCards;

  /// Accounts group header.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get accountGroupInvestments;

  /// Accessibility label of the star next to the main account.
  ///
  /// In en, this message translates to:
  /// **'Main account'**
  String get accountMainMarker;

  /// Accessibility label of the dot next to accounts included in the Balance.
  ///
  /// In en, this message translates to:
  /// **'Included in Balance'**
  String get accountInBalanceMarker;

  /// Label of an archived account.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountArchived;

  /// Money of an account outside its pockets.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get accountFree;

  /// Credit limit left on a card.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String accountCreditLeft(String amount);

  /// Credit limit left and the card's payment day.
  ///
  /// In en, this message translates to:
  /// **'{amount} left · day {day}'**
  String accountCreditLeftWithDay(String amount, int day);

  /// Tooltip of the button that creates an account.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNewTooltip;

  /// Account form title when creating.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNewTitle;

  /// Account form title when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String accountEditTitle(String name);

  /// Shown when the edited account was deleted.
  ///
  /// In en, this message translates to:
  /// **'This account no longer exists.'**
  String get accountNotFound;

  /// Account type field.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get accountType;

  /// Note under the read-only type.
  ///
  /// In en, this message translates to:
  /// **'The type can\'t be changed after creating the account.'**
  String get accountTypeLocked;

  /// Account type.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// Account type.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// Account type.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get accountTypeCreditCard;

  /// Account type.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get accountTypeInvestment;

  /// Account type: a part of a bank account, such as an emergency fund.
  ///
  /// In en, this message translates to:
  /// **'Pocket'**
  String get accountTypePocket;

  /// Tooltip of the account icon in the form.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get accountIconTooltip;

  /// Account name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// Error when the account name is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get accountErrorName;

  /// Button that opens the color picker.
  ///
  /// In en, this message translates to:
  /// **'Change color'**
  String get accountChangeColor;

  /// Bank account that holds a pocket.
  ///
  /// In en, this message translates to:
  /// **'Parent account'**
  String get accountParent;

  /// Error when a pocket has no valid parent.
  ///
  /// In en, this message translates to:
  /// **'Choose a bank account.'**
  String get accountErrorParent;

  /// Note when there is no bank account for a pocket.
  ///
  /// In en, this message translates to:
  /// **'Create a bank account first: pockets live inside one.'**
  String get accountParentNone;

  /// Note under the pocket's parent field.
  ///
  /// In en, this message translates to:
  /// **'A pocket uses the currency of its parent account.'**
  String get accountPocketCurrency;

  /// Account currency field.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountCurrency;

  /// Note under a locked currency.
  ///
  /// In en, this message translates to:
  /// **'The currency can\'t be changed: the account has movements.'**
  String get accountCurrencyLocked;

  /// Opening balance field.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get accountOpening;

  /// Opening balance field of a credit card: what is owed when it is created.
  ///
  /// In en, this message translates to:
  /// **'Current debt'**
  String get accountCurrentDebt;

  /// Hint under a bank account's opening balance.
  ///
  /// In en, this message translates to:
  /// **'Money outside its pockets'**
  String get accountOpeningBankHint;

  /// Error when an amount can't be read.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get accountErrorAmount;

  /// Date of the opening balance.
  ///
  /// In en, this message translates to:
  /// **'Opening date'**
  String get accountOpeningDate;

  /// Credit card limit field.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get accountCreditLimit;

  /// Error when a card has no valid limit.
  ///
  /// In en, this message translates to:
  /// **'Enter a limit above zero.'**
  String get accountErrorCreditLimit;

  /// Day of the month the card is paid.
  ///
  /// In en, this message translates to:
  /// **'Payment day'**
  String get accountPaymentDay;

  /// Payment day before choosing one.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get accountPaymentDayUnset;

  /// Switch that adds the account to the main Balance.
  ///
  /// In en, this message translates to:
  /// **'Include in Balance'**
  String get accountIncludeInBalance;

  /// Switch that makes a bank account the main one.
  ///
  /// In en, this message translates to:
  /// **'Main account'**
  String get accountMain;

  /// What the main account is for.
  ///
  /// In en, this message translates to:
  /// **'Used when a category has no history yet.'**
  String get accountMainHint;

  /// Why the main switch can't be turned off.
  ///
  /// In en, this message translates to:
  /// **'Mark another bank account as main to change it.'**
  String get accountMainLocked;

  /// Why the main account has no archive or delete action.
  ///
  /// In en, this message translates to:
  /// **'The main account can\'t be archived or deleted.'**
  String get accountMainStays;

  /// Tooltip of the archive action.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get accountArchiveTooltip;

  /// Tooltip of the action that restores an archived account.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get accountUnarchiveTooltip;

  /// Tooltip of the delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTooltip;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String accountDeleteTitle(String name);

  /// Delete confirmation message.
  ///
  /// In en, this message translates to:
  /// **'The account will be removed. Archive it instead to keep it out of sight.'**
  String get accountDeleteMessage;

  /// Delete confirmation message of an account that has pockets.
  ///
  /// In en, this message translates to:
  /// **'Its {count, plural, =1{pocket} other{{count} pockets}} will be deleted too: {names}. This can\'t be undone. Archive it instead to keep it out of sight.'**
  String accountDeleteWithPocketsMessage(int count, String names);

  /// Confirm button that deletes an account and its pockets.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get accountDeleteWithPocketsAction;

  /// Title of the Categories screen.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Expense category type and tab.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryTypeExpense;

  /// Income category type and tab.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryTypeIncome;

  /// Transfer category type and tab.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get categoryTypeTransfer;

  /// Header of the archived categories of a tab.
  ///
  /// In en, this message translates to:
  /// **'Archived ({count})'**
  String categoriesArchived(int count);

  /// Shown when a tab has no active categories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get categoriesEmpty;

  /// Semantic label of the lock shown on core categories.
  ///
  /// In en, this message translates to:
  /// **'Core category'**
  String get categoryCoreMarker;

  /// Pillar label of Loan given and Uncategorized.
  ///
  /// In en, this message translates to:
  /// **'No pillar'**
  String get categoryNoPillar;

  /// Pillar label of Debt payment, whose payments count in their own category.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get categoryDebtPillar;

  /// Tooltip of the add button.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewTooltip;

  /// Title of the form that creates a category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewTitle;

  /// Title of the form that edits a category.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String categoryEditTitle(String name);

  /// Shown when the edited category is missing.
  ///
  /// In en, this message translates to:
  /// **'This category no longer exists.'**
  String get categoryNotFound;

  /// Label of the category type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoryType;

  /// Why the type of a stored category is read-only.
  ///
  /// In en, this message translates to:
  /// **'The type can\'t be changed after creating the category.'**
  String get categoryTypeLocked;

  /// Tooltip of the category icon in the form.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get categoryIconTooltip;

  /// Label of the category name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryName;

  /// Error of an empty category name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get categoryErrorName;

  /// Error of a repeated name inside a type.
  ///
  /// In en, this message translates to:
  /// **'Another {type} category has this name.'**
  String categoryErrorDuplicate(String type);

  /// Subtle button that opens the color picker.
  ///
  /// In en, this message translates to:
  /// **'Change color'**
  String get categoryChangeColor;

  /// Label of the pillar picker.
  ///
  /// In en, this message translates to:
  /// **'Pillar'**
  String get categoryPillar;

  /// Error of a custom expense without a pillar.
  ///
  /// In en, this message translates to:
  /// **'Pick a pillar.'**
  String get categoryErrorPillar;

  /// Note of the Debt payment category.
  ///
  /// In en, this message translates to:
  /// **'Each payment counts in the category you choose for it, and in its pillar.'**
  String get categoryDebtPillarHint;

  /// Note of Loan given and Uncategorized.
  ///
  /// In en, this message translates to:
  /// **'It doesn\'t belong to a pillar: it shows as No pillar in the chart.'**
  String get categoryNoPillarHint;

  /// Note shown on core categories.
  ///
  /// In en, this message translates to:
  /// **'Core category: it can be renamed, but not archived or deleted.'**
  String get categoryCoreHint;

  /// Button that restores the default name, icon and color of a core category.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get categoryReset;

  /// Tooltip of the archive action.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoryArchiveTooltip;

  /// Tooltip of the action that restores an archived category.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get categoryUnarchiveTooltip;

  /// Note shown on an archived category.
  ///
  /// In en, this message translates to:
  /// **'Archived: it\'s out of the quick entry grid and keeps its history.'**
  String get categoryArchivedHint;

  /// Tooltip of the delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoryDeleteTooltip;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String categoryDeleteTitle(String name);

  /// Delete confirmation of a category without movements.
  ///
  /// In en, this message translates to:
  /// **'It has no movements. This can\'t be undone.'**
  String get categoryDeleteNoMovements;

  /// Delete confirmation of a category with movements.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its movement moves} other{Its {count} movements move}} to the category you pick. This can\'t be undone.'**
  String categoryDeleteMovements(int count);

  /// Label of the picker of the category that receives the movements.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get categoryDeleteTarget;

  /// Tooltip of the button that opens the pillars.
  ///
  /// In en, this message translates to:
  /// **'Pillars'**
  String get pillarsTooltip;

  /// Title of the pillars dialog.
  ///
  /// In en, this message translates to:
  /// **'Pillars'**
  String get pillarsTitle;

  /// Explanation in the pillars dialog.
  ///
  /// In en, this message translates to:
  /// **'Pillars classify expenses. Rename them or change their color.'**
  String get pillarsHint;

  /// Title of the dialog that edits a pillar.
  ///
  /// In en, this message translates to:
  /// **'Edit pillar'**
  String get pillarEditTitle;

  /// Label of the pillar name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pillarName;

  /// Error of an empty pillar name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get pillarErrorName;

  /// Error of a repeated pillar name.
  ///
  /// In en, this message translates to:
  /// **'Another pillar has this name.'**
  String get pillarErrorDuplicate;

  /// Note under the pillar colors.
  ///
  /// In en, this message translates to:
  /// **'Colors of other pillars are not available.'**
  String get pillarColorInUse;

  /// Generic close button.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// Tooltip of the edit action on the account detail.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEditTooltip;

  /// Action that corrects an account balance.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get accountAdjustBalance;

  /// Action that corrects the value of an investment.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get accountUpdateValue;

  /// Shown when the account of the detail screen is missing.
  ///
  /// In en, this message translates to:
  /// **'This account no longer exists.'**
  String get accountDetailNotFound;

  /// Label of the real balance field.
  ///
  /// In en, this message translates to:
  /// **'Real balance'**
  String get adjustRealBalance;

  /// Label of the current value field of an investment.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get adjustCurrentValue;

  /// Label of the real debt field of a credit card.
  ///
  /// In en, this message translates to:
  /// **'Current debt'**
  String get adjustCurrentDebt;

  /// Explanation in the adjust balance dialog.
  ///
  /// In en, this message translates to:
  /// **'The difference is saved as an adjustment: it moves no income, expense or transfer total.'**
  String get adjustHint;

  /// Difference between the real balance and the app's.
  ///
  /// In en, this message translates to:
  /// **'Difference: {amount}'**
  String adjustDifference(String amount);

  /// Error of an unreadable amount in the adjust dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get adjustErrorAmount;

  /// Title of an adjustment in a list.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get movementAdjustment;

  /// Marker of a movement waiting for confirmation.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get movementPending;

  /// Subtitle of an outgoing transfer.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String movementTransferTo(String name);

  /// Subtitle of an incoming transfer.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String movementTransferFrom(String name);

  /// Title of the dialog that deletes an adjustment.
  ///
  /// In en, this message translates to:
  /// **'Delete this adjustment?'**
  String get movementDeleteAdjustmentTitle;

  /// Message of the dialog that deletes an adjustment.
  ///
  /// In en, this message translates to:
  /// **'The balance goes back to what it was without it.'**
  String get movementDeleteAdjustmentMessage;

  /// Header of today's movements.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// Header of yesterday's movements.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// Home button that starts an expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get homeNewExpense;

  /// Home button that starts an income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeNewIncome;

  /// Hint of the search field of the category grid.
  ///
  /// In en, this message translates to:
  /// **'Search categories and entities'**
  String get entrySearchHint;

  /// Header of the payees found by the search.
  ///
  /// In en, this message translates to:
  /// **'Entities'**
  String get entryEntities;

  /// Shown when the search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get entryNoMatches;

  /// Label of the account picker.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get movementAccount;

  /// Label of the payee field.
  ///
  /// In en, this message translates to:
  /// **'Entity'**
  String get movementPayee;

  /// Label of the note field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get movementNote;

  /// Switch that makes a salary start a new period.
  ///
  /// In en, this message translates to:
  /// **'Starts period'**
  String get movementStartsPeriod;

  /// Subtitle of the starts period switch.
  ///
  /// In en, this message translates to:
  /// **'A new period starts on this date.'**
  String get movementStartsPeriodHint;

  /// Button that confirms a pending movement.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get movementConfirm;

  /// Tooltip of the category in the form title.
  ///
  /// In en, this message translates to:
  /// **'Change category'**
  String get movementChangeCategory;

  /// Tooltip of the delete action of the form.
  ///
  /// In en, this message translates to:
  /// **'Delete movement'**
  String get movementDeleteTooltip;

  /// Title of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this movement?'**
  String get movementDeleteTitle;

  /// Message of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get movementDeleteMessage;

  /// Checkbox of the delete confirmation of a movement that repeats.
  ///
  /// In en, this message translates to:
  /// **'Delete its recurring movement too'**
  String get movementDeleteRecurringToo;

  /// Hint of that checkbox.
  ///
  /// In en, this message translates to:
  /// **'Otherwise it comes back with the next period.'**
  String get movementDeleteRecurringTooHint;

  /// Shown when the edited movement is missing.
  ///
  /// In en, this message translates to:
  /// **'This movement no longer exists.'**
  String get movementNotFound;

  /// Error of a missing or invalid amount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get movementErrorAmount;

  /// Error of a missing account.
  ///
  /// In en, this message translates to:
  /// **'Pick an account.'**
  String get movementErrorAccount;

  /// Error of a missing category.
  ///
  /// In en, this message translates to:
  /// **'Pick a category.'**
  String get movementErrorCategory;

  /// Result of the operations typed on the keypad.
  ///
  /// In en, this message translates to:
  /// **'= {amount}'**
  String movementResult(String amount);

  /// Semantic label of the keypad backspace key.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get keypadBackspace;

  /// Semantic label of the keypad equals key, which resolves the operations.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get keypadEquals;

  /// Semantic label of the keypad plus key.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get keypadAdd;

  /// Semantic label of the keypad minus key.
  ///
  /// In en, this message translates to:
  /// **'Minus'**
  String get keypadSubtract;

  /// Semantic label of the keypad times key.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get keypadMultiply;

  /// Semantic label of the keypad divide key.
  ///
  /// In en, this message translates to:
  /// **'Divided by'**
  String get keypadDivide;

  /// Home button that starts a transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get homeNewTransfer;

  /// Account detail action that starts a transfer from the account.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get accountTransfer;

  /// Title of the form that creates a transfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get transferNewTitle;

  /// Title of the form that edits a transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferEditTitle;

  /// Label of the account that sends the transfer.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// Label of the account that receives the transfer.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// Label of the amount that leaves the source account.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get transferSent;

  /// Label of the amount that arrives between currencies.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get transferReceived;

  /// Label of the transfer category picker.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transferCategory;

  /// Error of a transfer without destination.
  ///
  /// In en, this message translates to:
  /// **'Pick the account that receives it.'**
  String get transferErrorTo;

  /// Error of a transfer to the same account.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts.'**
  String get transferErrorSame;

  /// Note of a transfer inside one account.
  ///
  /// In en, this message translates to:
  /// **'Between an account and its own pockets: it doesn\'t add to the Transfers total.'**
  String get transferInternalHint;

  /// Tooltip of the delete action of a transfer.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer'**
  String get transferDeleteTooltip;

  /// Title of the transfer delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this transfer?'**
  String get transferDeleteTitle;

  /// Switch that starts each period with what the previous one left.
  ///
  /// In en, this message translates to:
  /// **'Carry over'**
  String get settingsCarryOver;

  /// Explains the carry over switch.
  ///
  /// In en, this message translates to:
  /// **'Each period starts with what the previous one left. Off, the Balance shows only the period\'s movements.'**
  String get settingsCarryOverHint;

  /// Collapsed group of rarely used period actions.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvanced;

  /// Action: starts a dynamic period today.
  ///
  /// In en, this message translates to:
  /// **'Start new period now'**
  String get periodStartNow;

  /// Subtitle of the start new period action.
  ///
  /// In en, this message translates to:
  /// **'Use it only when no salary started the period.'**
  String get periodStartNowHint;

  /// Title of the start new period confirmation.
  ///
  /// In en, this message translates to:
  /// **'Start a new period today?'**
  String get periodStartNowTitle;

  /// Message of the start new period confirmation.
  ///
  /// In en, this message translates to:
  /// **'Periods usually start with a salary marked \"Starts period\". You can undo this start here.'**
  String get periodStartNowMessage;

  /// Confirms starting a new period.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get periodStartAction;

  /// Snackbar after starting a period.
  ///
  /// In en, this message translates to:
  /// **'A new period starts today.'**
  String get periodStarted;

  /// Snackbar when today already starts a period.
  ///
  /// In en, this message translates to:
  /// **'A period already starts today.'**
  String get periodAlreadyStarted;

  /// A manual period start in Settings.
  ///
  /// In en, this message translates to:
  /// **'Manual start · {date}'**
  String periodManualStart(String date);

  /// Tooltip of the button that removes a manual period start.
  ///
  /// In en, this message translates to:
  /// **'Undo this start'**
  String get periodRemoveStartTooltip;

  /// Title of the remove manual start confirmation.
  ///
  /// In en, this message translates to:
  /// **'Undo the start of {date}?'**
  String periodRemoveStartTitle(String date);

  /// Message of the remove manual start confirmation.
  ///
  /// In en, this message translates to:
  /// **'Its period joins the previous one.'**
  String get periodRemoveStartMessage;

  /// A period from its first to its last day.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String periodRange(String start, String end);

  /// The latest dynamic period, open until the next start.
  ///
  /// In en, this message translates to:
  /// **'Since {start}'**
  String periodSince(String start);

  /// Empty period in the account detail.
  ///
  /// In en, this message translates to:
  /// **'No movements in this period.'**
  String get accountNoMovementsInPeriod;

  /// Tooltip of the ☰ button that opens the quick menu.
  ///
  /// In en, this message translates to:
  /// **'Quick menu'**
  String get homeQuickMenuTooltip;

  /// Tooltip of the ⋮ button that opens the navigation.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get homeNavigationTooltip;

  /// Income total of the period.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get homeIncome;

  /// Expenses total of the period.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get homeExpenses;

  /// Transfers total of the period.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get homeTransfers;

  /// Label of the Home Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get homeBalance;

  /// Quick menu group: period type.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get quickMenuPeriod;

  /// Period from salary to salary.
  ///
  /// In en, this message translates to:
  /// **'Dynamic'**
  String get periodTypeDynamic;

  /// Period from the cutoff day.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get periodTypeMonthly;

  /// Calendar year period.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodTypeYearly;

  /// Quick menu group: active currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get quickMenuCurrency;

  /// Quick menu group: accounts in the Balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get quickMenuBalance;

  /// Balance filter: cash accounts only.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get balanceFilterCash;

  /// Balance filter: accounts other than cash.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get balanceFilterBank;

  /// Balance filter: every account in the Balance.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get balanceFilterBoth;

  /// Under the app name in the Home bar: the quick menu's filter keeps every account.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get homeFilterAll;

  /// Under the app name in the Home bar: only the cash accounts are shown.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get homeFilterCash;

  /// Under the app name in the Home bar: only the non-cash accounts are shown.
  ///
  /// In en, this message translates to:
  /// **'Bank accounts'**
  String get homeFilterBank;

  /// Quick menu group: light, dark or the device's mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get quickMenuTheme;

  /// Theme that follows the device.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Donut group of expenses without a pillar (Loan given, Uncategorized).
  ///
  /// In en, this message translates to:
  /// **'No pillar'**
  String get donutNoPillar;

  /// Opens the period's history from the Balance.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get homeHistoryTooltip;

  /// History view: movements grouped by day.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get historyByDay;

  /// History view: totals by category.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get historyByCategory;

  /// Tooltip of the Balance atop the history, which closes it.
  ///
  /// In en, this message translates to:
  /// **'Close the history'**
  String get historyCloseTooltip;

  /// Screen reader label of a day's movement count badge in the history.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 movement} other{{count} movements}}'**
  String historyDayMovements(int count);

  /// Screen reader label of a day's balance in the history.
  ///
  /// In en, this message translates to:
  /// **'Balance of the day: {amount}'**
  String historyDayBalance(String amount);

  /// Row of the history with what the period carried over from the one before.
  ///
  /// In en, this message translates to:
  /// **'Carry over'**
  String get historyCarryOver;

  /// Empty history.
  ///
  /// In en, this message translates to:
  /// **'No movements in this period.'**
  String get historyEmpty;

  /// Share of a category in the history, such as "45% of Expenses".
  ///
  /// In en, this message translates to:
  /// **'{percent} of {type}'**
  String historyCategoryShare(String percent, String type);

  /// Total of a category since the first movement, under its movements of the period.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get historyAllTime;

  /// Under the Debt payment line of the history by category, which adds nothing to the total.
  ///
  /// In en, this message translates to:
  /// **'Already counted above'**
  String get historyDebtPaymentsHint;

  /// Title of the Recurring screen and its menu item.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringTitle;

  /// Tooltip of the button that creates a template.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get recurringNewTooltip;

  /// Empty Recurring screen.
  ///
  /// In en, this message translates to:
  /// **'No recurring movements yet. Add your fixed expenses, transfers and incomes.'**
  String get recurringEmpty;

  /// Title of the template form when creating.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get recurringNewTitle;

  /// Title of the template form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get recurringEditTitle;

  /// Template not found.
  ///
  /// In en, this message translates to:
  /// **'This recurring movement no longer exists.'**
  String get recurringNotFound;

  /// Label of the cadence selector.
  ///
  /// In en, this message translates to:
  /// **'Creates its pending movement'**
  String get recurringCadence;

  /// Cadence: at each salary or manual period start.
  ///
  /// In en, this message translates to:
  /// **'Each period'**
  String get recurringCadencePeriod;

  /// Cadence: at each monthly period start, on the cutoff day.
  ///
  /// In en, this message translates to:
  /// **'Each month'**
  String get recurringCadenceMonthly;

  /// Explains the period cadence.
  ///
  /// In en, this message translates to:
  /// **'When a salary or a manual start begins a period.'**
  String get recurringCadencePeriodHint;

  /// Explains the monthly cadence.
  ///
  /// In en, this message translates to:
  /// **'On the cutoff day, every month.'**
  String get recurringCadenceMonthlyHint;

  /// Label of the template amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get recurringAmount;

  /// Label of the amount a cross-currency template transfer adds.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get recurringToAmount;

  /// Label of the sending account of a template transfer.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get recurringFrom;

  /// Label of the receiving account of a template transfer.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get recurringTo;

  /// Label of the template category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recurringCategory;

  /// Switch of a recurring expense that pays a debt.
  ///
  /// In en, this message translates to:
  /// **'Pays a debt'**
  String get recurringPaysDebt;

  /// Hint of that switch.
  ///
  /// In en, this message translates to:
  /// **'It adds to what you have paid, and stops once the debt is paid off.'**
  String get recurringPaysDebtHint;

  /// Label of the optional day of the month.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get recurringDueDay;

  /// No due day.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get recurringNoDueDay;

  /// A due day.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String recurringDueDayValue(int day);

  /// Explains the due day.
  ///
  /// In en, this message translates to:
  /// **'Expenses and transfers are created at the period start; this day is for the reminder. Incomes are dated on it.'**
  String get recurringDueDayHint;

  /// Action that clears the due day.
  ///
  /// In en, this message translates to:
  /// **'No due day'**
  String get recurringClearDueDay;

  /// Switch of the due-day reminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me on due day'**
  String get recurringRemind;

  /// Note under a new template.
  ///
  /// In en, this message translates to:
  /// **'Its first pending movement comes with the next period.'**
  String get recurringFirstHint;

  /// Note of a recurring form opened from a movement that is not saved yet.
  ///
  /// In en, this message translates to:
  /// **'Saving it saves the movement too.'**
  String get recurringDraftHint;

  /// Marks a paused template.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringPaused;

  /// Tooltip of the switch that pauses or resumes a template.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get recurringActiveTooltip;

  /// Tooltip of the template delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete recurring'**
  String get recurringDeleteTooltip;

  /// Title of the template delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this recurring movement?'**
  String get recurringDeleteTitle;

  /// Message of the template delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'The movements it already created stay.'**
  String get recurringDeleteMessage;

  /// Tooltip of the form's repeat action: it opens a recurring template started from the movement.
  ///
  /// In en, this message translates to:
  /// **'Make recurring'**
  String get movementMakeRecurring;

  /// Tooltip of the form's repeat action when the movement already repeats.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get movementEditRecurring;

  /// Android notification channel of the reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannelName;

  /// Android notification channel description.
  ///
  /// In en, this message translates to:
  /// **'Due days of recurring movements, credit cards and debts, and the monthly backup.'**
  String get reminderChannelDescription;

  /// Notification on the due day of a recurring movement.
  ///
  /// In en, this message translates to:
  /// **'{name} is due today'**
  String reminderRecurringTitle(String name);

  /// Body of a recurring reminder.
  ///
  /// In en, this message translates to:
  /// **'{amount} · Confirm it in Kakeibo.'**
  String reminderRecurringBody(String amount);

  /// Notification on the payment day of a credit card.
  ///
  /// In en, this message translates to:
  /// **'{name} payment day'**
  String reminderCardTitle(String name);

  /// Body of a credit card reminder.
  ///
  /// In en, this message translates to:
  /// **'Pay your credit card today.'**
  String get reminderCardBody;

  /// Title of the Debts screen and its menu item.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debtsTitle;

  /// Tooltip of the button that registers a debt.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get debtsNewTooltip;

  /// Tab of the debts I pay back.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtsIOwe;

  /// Tab of the money owed to me.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get debtsOwedToMe;

  /// Sum of what is left on the active debts owed to me.
  ///
  /// In en, this message translates to:
  /// **'Total pending'**
  String get debtsTotalPending;

  /// Sum of what was paid on the active debts I owe.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get debtsTotalPaid;

  /// What is left on a debt owed to me.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String debtsLeft(String amount);

  /// What was paid on a debt I owe.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String debtsPaid(String amount);

  /// Under the amount paid on a debt I owe, in the list.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get debtsPaidCaption;

  /// Amount of the loan of a debt I owe, only for reference.
  ///
  /// In en, this message translates to:
  /// **'loan {amount}'**
  String debtsLoan(String amount);

  /// Monthly due day of a debt or card.
  ///
  /// In en, this message translates to:
  /// **'due day {day}'**
  String debtsDueDay(int day);

  /// Single due date of a debt owed to me.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String debtsDueDate(String date);

  /// Read-only section of the credit card accounts.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get debtsCreditCards;

  /// Collapsed section of settled debts.
  ///
  /// In en, this message translates to:
  /// **'Paid off ({count})'**
  String debtsPaidOff(int count);

  /// Empty I owe tab.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay back. Register a credit here; loans you receive show up on their own.'**
  String get debtsEmptyIOwe;

  /// Empty Owed to me tab.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you. Loans you give show up here.'**
  String get debtsEmptyOwedToMe;

  /// Label of what is pending on a debt.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get debtPending;

  /// Initial pending of a debt.
  ///
  /// In en, this message translates to:
  /// **'Registered with {amount}'**
  String debtInitial(String amount);

  /// Under everything paid on a debt I owe.
  ///
  /// In en, this message translates to:
  /// **'Paid so far'**
  String get debtPaidSoFar;

  /// Part of what was paid that came before the debt was registered.
  ///
  /// In en, this message translates to:
  /// **'{amount} before Kakeibo'**
  String debtPaidBefore(String amount);

  /// Closes a debt I owe.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid off'**
  String get debtMarkPaidOff;

  /// Opens again a debt marked as paid off.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get debtReopen;

  /// Marks a settled or closed debt.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get debtPaidOffLabel;

  /// Action that corrects what is pending without moving money.
  ///
  /// In en, this message translates to:
  /// **'Edit pending'**
  String get debtEditPending;

  /// Explains Edit pending.
  ///
  /// In en, this message translates to:
  /// **'What is pending now. No money moves.'**
  String get debtEditPendingHint;

  /// Tooltip of the debt edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit debt'**
  String get debtEditTooltip;

  /// Tooltip of the debt delete button.
  ///
  /// In en, this message translates to:
  /// **'Delete debt'**
  String get debtDeleteTooltip;

  /// Title of the debt delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String debtDeleteTitle(String name);

  /// Message of the debt delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'It has no movements yet.'**
  String get debtDeleteMessage;

  /// Section with the payments of a debt.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get debtMovements;

  /// Debt without movements.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get debtNoMovements;

  /// Debt not found.
  ///
  /// In en, this message translates to:
  /// **'This debt no longer exists.'**
  String get debtNotFound;

  /// Title of the debt form when creating.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get debtNewTitle;

  /// Title of the debt form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String debtEditTitle(String name);

  /// Label of the debt name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get debtName;

  /// Explains that the debt name is also its entity.
  ///
  /// In en, this message translates to:
  /// **'Its entity: find it by this name when paying. Add the bank if it helps.'**
  String get debtNameHint;

  /// Label of the debt currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get debtCurrency;

  /// Why the currency can't change.
  ///
  /// In en, this message translates to:
  /// **'A debt with movements keeps its currency.'**
  String get debtCurrencyLocked;

  /// Label of the pending amount when registering a debt owed to me.
  ///
  /// In en, this message translates to:
  /// **'Pending amount'**
  String get debtPendingAmount;

  /// Explains the pending amount.
  ///
  /// In en, this message translates to:
  /// **'What is left to collect.'**
  String get debtPendingHint;

  /// Label of the amount of the loan of a debt I owe.
  ///
  /// In en, this message translates to:
  /// **'Loan amount (optional)'**
  String get debtLoanAmount;

  /// Explains the loan amount.
  ///
  /// In en, this message translates to:
  /// **'Only for reference: payments don\'t lower it.'**
  String get debtLoanAmountHint;

  /// Label of what was paid on a debt before registering it.
  ///
  /// In en, this message translates to:
  /// **'Already paid (optional)'**
  String get debtOpeningPaid;

  /// Explains the already paid amount.
  ///
  /// In en, this message translates to:
  /// **'What you paid before using Kakeibo: the count starts here.'**
  String get debtOpeningPaidHint;

  /// Label of the installment amount.
  ///
  /// In en, this message translates to:
  /// **'Installment (optional)'**
  String get debtInstallment;

  /// Explains the installment.
  ///
  /// In en, this message translates to:
  /// **'Prefills the amount when you pay.'**
  String get debtInstallmentHint;

  /// Label of the monthly due day.
  ///
  /// In en, this message translates to:
  /// **'Due day (optional)'**
  String get debtDueDay;

  /// Label of the single due date.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get debtDueDate;

  /// No due day or date.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get debtNone;

  /// Clears the due day or date.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get debtClearDue;

  /// Opens the color picker of a debt.
  ///
  /// In en, this message translates to:
  /// **'Change color'**
  String get debtChangeColor;

  /// Missing debt name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get debtErrorName;

  /// Debt name too long.
  ///
  /// In en, this message translates to:
  /// **'Use {max} characters at most.'**
  String debtErrorNameTooLong(int max);

  /// Invalid pending, loan or already paid amount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get debtErrorPending;

  /// Invalid installment.
  ///
  /// In en, this message translates to:
  /// **'Enter an installment above zero.'**
  String get debtErrorInstallment;

  /// Label of the debt a movement pays, collects or adds to.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get movementDebt;

  /// Debt picker of a payment when there are no open debts in the currency.
  ///
  /// In en, this message translates to:
  /// **'No open debts yet: add one'**
  String get movementNoDebts;

  /// Tooltip of the button that turns a debt payment into an ordinary expense.
  ///
  /// In en, this message translates to:
  /// **'Not a debt payment'**
  String get movementLeaveDebtPayment;

  /// Shown above the category grid of a debt payment: it counts in that category.
  ///
  /// In en, this message translates to:
  /// **'What is this payment for?'**
  String get movementPickPaidCategory;

  /// Option that makes a loan given create its debt.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get movementNewDebt;

  /// A debt owed to me in the picker.
  ///
  /// In en, this message translates to:
  /// **'{name} · {pending} left'**
  String movementDebtOption(String name, String pending);

  /// A debt I owe in the picker.
  ///
  /// In en, this message translates to:
  /// **'{name} · {paid} paid'**
  String movementDebtOptionPaid(String name, String paid);

  /// Missing debt of a debt category.
  ///
  /// In en, this message translates to:
  /// **'Pick the debt.'**
  String get movementErrorDebt;

  /// Missing payee of a new debt.
  ///
  /// In en, this message translates to:
  /// **'Enter who it is with.'**
  String get movementErrorDebtPayee;

  /// Missing name of the debt a loan received creates.
  ///
  /// In en, this message translates to:
  /// **'Enter the debt\'s name.'**
  String get movementErrorDebtName;

  /// Label of the name of the debt a loan creates.
  ///
  /// In en, this message translates to:
  /// **'Debt name'**
  String get movementDebtName;

  /// Amount of the loan of a received loan.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get movementDebtPending;

  /// Explains the loan amount of a loan received.
  ///
  /// In en, this message translates to:
  /// **'The whole loan; the amount received when empty.'**
  String get movementDebtPendingHint;

  /// Starts the payment of a debt I owe.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get debtPay;

  /// Starts the collection of a debt owed to me.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get debtCollect;

  /// Body of a debt payment reminder without installment.
  ///
  /// In en, this message translates to:
  /// **'Pay it in Kakeibo.'**
  String get reminderDebtBody;

  /// Body of a debt payment reminder.
  ///
  /// In en, this message translates to:
  /// **'Installment {amount}.'**
  String reminderDebtInstallmentBody(String amount);

  /// Notification on the due date of a debt owed to me.
  ///
  /// In en, this message translates to:
  /// **'Collect {name} today'**
  String reminderCollectTitle(String name);

  /// Body of a debt collection reminder.
  ///
  /// In en, this message translates to:
  /// **'{amount} still owed to you.'**
  String reminderCollectBody(String amount);

  /// Title of the Entities screen.
  ///
  /// In en, this message translates to:
  /// **'Entities'**
  String get payeesTitle;

  /// Scope of the current period.
  ///
  /// In en, this message translates to:
  /// **'This period'**
  String get payeesThisPeriod;

  /// Scope of every movement.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get payeesAllTime;

  /// Tooltip of the sort menu.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get payeesSortTooltip;

  /// Sort by expenses.
  ///
  /// In en, this message translates to:
  /// **'Most spent'**
  String get payeesSortSpent;

  /// Sort by number of movements.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get payeesSortUsed;

  /// Sort alphabetically.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get payeesSortName;

  /// Hint of the entity search.
  ///
  /// In en, this message translates to:
  /// **'Search entities'**
  String get payeesSearchHint;

  /// Empty list in the period.
  ///
  /// In en, this message translates to:
  /// **'No entities with movements in this period.'**
  String get payeesEmptyPeriod;

  /// Empty list overall.
  ///
  /// In en, this message translates to:
  /// **'No entities yet. They are created when you type them in a movement.'**
  String get payeesEmpty;

  /// How many movements an entity has.
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String payeesCount(int count);

  /// Missing entity.
  ///
  /// In en, this message translates to:
  /// **'This entity no longer exists.'**
  String get payeeNotFound;

  /// Label of the number of movements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get payeeMovementCount;

  /// Label of the mean price.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get payeeAveragePrice;

  /// Label of the latest price.
  ///
  /// In en, this message translates to:
  /// **'Last price'**
  String get payeeLastPrice;

  /// Header of the price chart.
  ///
  /// In en, this message translates to:
  /// **'Price over time'**
  String get payeePriceChart;

  /// Header of the entity's movements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get payeeMovements;

  /// Tooltip of the entity menu.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get payeeMoreTooltip;

  /// Rename action.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get payeeRename;

  /// Label of the entity name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get payeeName;

  /// Empty entity name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get payeeErrorName;

  /// Name of another entity.
  ///
  /// In en, this message translates to:
  /// **'Another entity has this name: merge into it instead.'**
  String get payeeErrorNameTaken;

  /// A debt shares the entity.
  ///
  /// In en, this message translates to:
  /// **'The debt {name} is renamed too.'**
  String payeeRenameDebt(String name);

  /// Merge action.
  ///
  /// In en, this message translates to:
  /// **'Merge into…'**
  String get payeeMerge;

  /// Title of the merge target picker.
  ///
  /// In en, this message translates to:
  /// **'Merge {name} into…'**
  String payeeMergeTitle(String name);

  /// Title of the merge confirmation.
  ///
  /// In en, this message translates to:
  /// **'Merge into {name}?'**
  String payeeMergeConfirmTitle(String name);

  /// Explains a merge.
  ///
  /// In en, this message translates to:
  /// **'The movements of {from} move to {into}, and {from} is deleted.'**
  String payeeMergeMessage(String from, String into);

  /// Confirms a merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get payeeMergeAction;

  /// Title of the entity delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String payeeDeleteTitle(String name);

  /// Explains deleting an entity.
  ///
  /// In en, this message translates to:
  /// **'Its movements stay, without entity.'**
  String get payeeDeleteMessage;

  /// Why an entity can't be deleted.
  ///
  /// In en, this message translates to:
  /// **'It is the debt {name}: rename it or merge it instead.'**
  String payeeDeleteBlocked(String name);

  /// Link to the debt that is this entity.
  ///
  /// In en, this message translates to:
  /// **'Debt: {name}'**
  String payeeIsDebt(String name);

  /// Screen reader label of a donut section.
  ///
  /// In en, this message translates to:
  /// **'{name}, {percent}%'**
  String donutSectionSemantics(String name, int percent);

  /// Screen reader hint of tapping a category.
  ///
  /// In en, this message translates to:
  /// **'add an expense'**
  String get donutNewExpenseHint;

  /// Screen reader hint of tapping a pillar.
  ///
  /// In en, this message translates to:
  /// **'show the pillars'**
  String get donutShowPillarsHint;

  /// Screen reader hint of tapping an inverted pillar.
  ///
  /// In en, this message translates to:
  /// **'show the categories'**
  String get donutShowCategoriesHint;

  /// Screen reader label of a color swatch.
  ///
  /// In en, this message translates to:
  /// **'Color {number}'**
  String colorSwatchSemantics(int number);

  /// Tooltip of the debt icon.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get debtIconTooltip;

  /// Entity detail without movements.
  ///
  /// In en, this message translates to:
  /// **'No movements in this currency. Merge or delete this entity if you no longer need it.'**
  String get payeeNoMovements;

  /// Title of the form of a new expense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get movementNewExpenseTitle;

  /// Title of the form of a new income.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get movementNewIncomeTitle;

  /// Title of the form of a stored expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get movementEditExpenseTitle;

  /// Title of the form of a stored income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get movementEditIncomeTitle;

  /// Category button of the form before a category is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get movementChooseCategory;

  /// Account selector of the amount box: tooltip, and its label before an account is picked.
  ///
  /// In en, this message translates to:
  /// **'Choose account'**
  String get movementChooseAccount;

  /// Tooltip of the date above the amount.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get movementChooseDate;

  /// Back button of the Home's bar while a movement of the history is selected.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get historySelectionClear;

  /// Last tile of the entry's category grid: adds a category.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get entryAddCategory;

  /// Under Debt payment in the category grid.
  ///
  /// In en, this message translates to:
  /// **'Pick the debt, then what it is for'**
  String get entryDebtPaymentHint;

  /// Above the entry's category grid after Save was tapped without one: picking it saves.
  ///
  /// In en, this message translates to:
  /// **'Choose a category to save'**
  String get movementPickToSave;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsSectionHelp;

  /// Settings: starts the tutorial again.
  ///
  /// In en, this message translates to:
  /// **'Repeat the tutorial'**
  String get settingsTutorial;

  /// Settings: under the tutorial entry.
  ///
  /// In en, this message translates to:
  /// **'A one-minute tour of Kakeibo'**
  String get settingsTutorialHint;

  /// Tutorial: leaves the whole tour.
  ///
  /// In en, this message translates to:
  /// **'Skip tutorial'**
  String get tutorialSkip;

  /// Snack bar after skipping the tutorial.
  ///
  /// In en, this message translates to:
  /// **'You can take the tutorial later from Settings.'**
  String get tutorialSkipped;

  /// Tutorial: begins the tour.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tutorialStart;

  /// Tutorial: goes to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// Tutorial: returns to the previous step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tutorialBack;

  /// Tutorial: ends the tour from its last step.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get tutorialFinish;

  /// Tutorial: ends the tour and opens a new expense.
  ///
  /// In en, this message translates to:
  /// **'Record an expense'**
  String get tutorialRecord;

  /// Tutorial: position in the tour.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String tutorialProgress(int step, int total);

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Kakeibo'**
  String get tutorialWelcomeTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'See where your money goes and why you spend it. This tour takes about a minute, and you can leave it at any time.'**
  String get tutorialWelcomeBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'Record your movements'**
  String get tutorialMovementsTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'The red − is an expense and the green + an income. ⇄ moves money between your own accounts, such as paying your credit card, so it is neither of them.'**
  String get tutorialMovementsBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'See where it goes'**
  String get tutorialChartTitle;

  /// Tutorial step: text. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Each section will be a category of your expenses. The thin outer border is its pillar: Survival, Leisure, Culture or Extras.'**
  String get tutorialChartBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'From salary to salary'**
  String get tutorialPeriodTitle;

  /// Tutorial step: text. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'When you record a salary, a new period can start. Tap a date or swipe the chart to see another one; ☰ changes the type of period.'**
  String get tutorialPeriodBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'The money you have to spend'**
  String get tutorialBalanceTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'This is your Balance. Tap it to open the history.'**
  String get tutorialBalanceBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'Your history'**
  String get tutorialHistoryTitle;

  /// Tutorial step: text. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Tap a movement to edit it, or press and hold it to delete it. The icon next to the Balance groups them by category.'**
  String get tutorialHistoryBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'Everything else is here'**
  String get tutorialMenuTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'Tap ⋮, at the top right, to open the menu.'**
  String get tutorialMenuBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'Start with your accounts'**
  String get tutorialAccountsTitle;

  /// Tutorial step: text. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Open Cash and Bank and tap Adjust balance to type what you have today. You can also add credit cards, investments and pockets for your savings.'**
  String get tutorialAccountsBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'What you owe and are owed'**
  String get tutorialDebtsTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'Keep your loans here: see how much you have paid and what others owe you. A debt never changes your Balance; its payments do.'**
  String get tutorialDebtsBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'What repeats'**
  String get tutorialRecurringTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'Rent, subscriptions, savings: Kakeibo creates them for you as pending, and you only confirm them.'**
  String get tutorialRecurringBody;

  /// Tutorial step: title.
  ///
  /// In en, this message translates to:
  /// **'You are ready'**
  String get tutorialDoneTitle;

  /// Tutorial step: text. Keep it to two short sentences.
  ///
  /// In en, this message translates to:
  /// **'Record your first expense now, or explore on your own. This tutorial is always in Settings.'**
  String get tutorialDoneBody;

  /// Settings section header.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsSectionBackup;

  /// Settings → Backup: saves everything to a file.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// Settings → Backup: under Export backup.
  ///
  /// In en, this message translates to:
  /// **'Everything in one file, saved where you choose. It is not encrypted: keep it somewhere private.'**
  String get backupExportHint;

  /// Settings → Backup: day of the last backup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String backupLast(String date);

  /// Settings → Backup: nothing was exported yet.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNever;

  /// Settings → Backup: switch of the monthly notification.
  ///
  /// In en, this message translates to:
  /// **'Remind me every month'**
  String get backupReminder;

  /// Settings → Backup: under Remind me every month.
  ///
  /// In en, this message translates to:
  /// **'A notification to export a new backup'**
  String get backupReminderHint;

  /// Settings → Backup: the switch is off because every notification is.
  ///
  /// In en, this message translates to:
  /// **'Turn on Reminders in Notifications to use it'**
  String get backupReminderOff;

  /// Monthly backup notification.
  ///
  /// In en, this message translates to:
  /// **'Time for a backup'**
  String get reminderBackupTitle;

  /// Body of the monthly backup notification.
  ///
  /// In en, this message translates to:
  /// **'Export it from Settings in Kakeibo.'**
  String get reminderBackupBody;

  /// Settings → Backup: replaces the data with a backup.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get backupImport;

  /// Settings → Backup: under Import backup.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything in the app with a backup'**
  String get backupImportHint;

  /// Settings → Backup: saves a table for spreadsheets.
  ///
  /// In en, this message translates to:
  /// **'Export movements to CSV'**
  String get backupExportCsv;

  /// Settings → Backup: under Export movements to CSV.
  ///
  /// In en, this message translates to:
  /// **'To open them in Excel or Google Sheets. It can\'t be imported back.'**
  String get backupExportCsvHint;

  /// Snack bar after exporting.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get backupSaved;

  /// Snack bar after importing a backup.
  ///
  /// In en, this message translates to:
  /// **'Backup imported'**
  String get backupRestored;

  /// Import error.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Kakeibo backup.'**
  String get backupNotABackup;

  /// Import error.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer version. Update Kakeibo and try again.'**
  String get backupNewerVersion;

  /// Import error.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged and can\'t be imported.'**
  String get backupDamaged;

  /// Import confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Replace everything?'**
  String get backupReplaceTitle;

  /// Import confirmation: when the backup was made.
  ///
  /// In en, this message translates to:
  /// **'Backup of {date}'**
  String backupReplaceDate(String date);

  /// Import confirmation: what the backup holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 movement} other{{count} movements}}'**
  String backupReplaceMovements(int count);

  /// Import confirmation: what the backup holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String backupReplaceAccounts(int count);

  /// Import confirmation warning.
  ///
  /// In en, this message translates to:
  /// **'All the movements, accounts and settings you have now will be deleted and replaced with it. If you may need them, cancel and export a backup first.'**
  String get backupReplaceMessage;

  /// Import confirmation button.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplaceAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
