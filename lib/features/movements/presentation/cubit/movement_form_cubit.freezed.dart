// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'movement_form_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MovementFormState {

 MovementFormStatus get status;/// The stored movement when editing; `null` when creating.
 Movement? get original; MovementType get type; int? get categoryId; int? get accountId; AmountInput get amount;/// A prefilled amount is replaced by the first digit typed.
 bool get amountSelected; String? get payeeName; String get note; LocalDate? get date; bool get startsPeriod;/// Whether the user set "Starts period"; then the date no longer
/// changes it.
 bool get startsPeriodTouched;/// A pending movement shows "Confirm" instead of "Save" (RF-06).
 bool get isPending; List<Account> get accounts; List<Category> get categories; List<Currency> get currencies; List<Payee> get payees;/// Every debt with its status.
 List<DebtWithStatus> get debts;/// The expense pays a debt I owe (the grid's Debt payment, RF-09): it
/// asks for the debt instead of the payee, and for its own category.
 bool get payingDebt;/// Whether the user picked the category; then the debt no longer does.
 bool get categoryTouched;/// The debt picked; `null` with [newDebt] or before picking.
 int? get debtId;/// The movement creates its debt (RF-09).
 bool get newDebt;/// Whether the user picked the debt; then the payee no longer does.
 bool get debtTouched;/// What a loan received leaves pending; the amount when empty.
 String get debtPendingText; Set<MovementError> get errors; bool get showErrors;/// Last failure of a save or delete, shown once by the UI.
 Failure? get failure;/// The template that repeats the movement, when known (RF-06).
 int? get templateId;/// Asks the page to open a template's form on top; cleared once it
/// closes.
 RecurringRequest? get recurring;/// Whether [saveOnPick] goes on to make the movement recurring.
 bool get makeRecurring;/// Notes already written, to suggest them.
 List<NoteUse> get noteUses; EntryPanel get panel;/// Save was tapped without a category: picking one saves.
 bool get saveOnPick;/// Whether the user picked the account; then a category no longer
/// does.
 bool get accountTouched;
/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovementFormStateCopyWith<MovementFormState> get copyWith => _$MovementFormStateCopyWithImpl<MovementFormState>(this as MovementFormState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MovementFormState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovementFormState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.amountSelected, _this.amountSelected) || other.amountSelected == _this.amountSelected)&&(identical(other.payeeName, _this.payeeName) || other.payeeName == _this.payeeName)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.startsPeriod, _this.startsPeriod) || other.startsPeriod == _this.startsPeriod)&&(identical(other.startsPeriodTouched, _this.startsPeriodTouched) || other.startsPeriodTouched == _this.startsPeriodTouched)&&(identical(other.isPending, _this.isPending) || other.isPending == _this.isPending)&&const DeepCollectionEquality().equals(other.accounts, _this.accounts)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.currencies, _this.currencies)&&const DeepCollectionEquality().equals(other.payees, _this.payees)&&const DeepCollectionEquality().equals(other.debts, _this.debts)&&(identical(other.payingDebt, _this.payingDebt) || other.payingDebt == _this.payingDebt)&&(identical(other.categoryTouched, _this.categoryTouched) || other.categoryTouched == _this.categoryTouched)&&(identical(other.debtId, _this.debtId) || other.debtId == _this.debtId)&&(identical(other.newDebt, _this.newDebt) || other.newDebt == _this.newDebt)&&(identical(other.debtTouched, _this.debtTouched) || other.debtTouched == _this.debtTouched)&&(identical(other.debtPendingText, _this.debtPendingText) || other.debtPendingText == _this.debtPendingText)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.showErrors, _this.showErrors) || other.showErrors == _this.showErrors)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.templateId, _this.templateId) || other.templateId == _this.templateId)&&(identical(other.recurring, _this.recurring) || other.recurring == _this.recurring)&&(identical(other.makeRecurring, _this.makeRecurring) || other.makeRecurring == _this.makeRecurring)&&const DeepCollectionEquality().equals(other.noteUses, _this.noteUses)&&(identical(other.panel, _this.panel) || other.panel == _this.panel)&&(identical(other.saveOnPick, _this.saveOnPick) || other.saveOnPick == _this.saveOnPick)&&(identical(other.accountTouched, _this.accountTouched) || other.accountTouched == _this.accountTouched));
}


@override
int get hashCode {
  final _this = this as MovementFormState;
  return Object.hashAll([runtimeType,_this.status,_this.original,_this.type,_this.categoryId,_this.accountId,_this.amount,_this.amountSelected,_this.payeeName,_this.note,_this.date,_this.startsPeriod,_this.startsPeriodTouched,_this.isPending,const DeepCollectionEquality().hash(_this.accounts),const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.currencies),const DeepCollectionEquality().hash(_this.payees),const DeepCollectionEquality().hash(_this.debts),_this.payingDebt,_this.categoryTouched,_this.debtId,_this.newDebt,_this.debtTouched,_this.debtPendingText,const DeepCollectionEquality().hash(_this.errors),_this.showErrors,_this.failure,_this.templateId,_this.recurring,_this.makeRecurring,const DeepCollectionEquality().hash(_this.noteUses),_this.panel,_this.saveOnPick,_this.accountTouched]);
}

@override
String toString() {
  final _this = this as MovementFormState;
  return 'MovementFormState(status: ${_this.status}, original: ${_this.original}, type: ${_this.type}, categoryId: ${_this.categoryId}, accountId: ${_this.accountId}, amount: ${_this.amount}, amountSelected: ${_this.amountSelected}, payeeName: ${_this.payeeName}, note: ${_this.note}, date: ${_this.date}, startsPeriod: ${_this.startsPeriod}, startsPeriodTouched: ${_this.startsPeriodTouched}, isPending: ${_this.isPending}, accounts: ${_this.accounts}, categories: ${_this.categories}, currencies: ${_this.currencies}, payees: ${_this.payees}, debts: ${_this.debts}, payingDebt: ${_this.payingDebt}, categoryTouched: ${_this.categoryTouched}, debtId: ${_this.debtId}, newDebt: ${_this.newDebt}, debtTouched: ${_this.debtTouched}, debtPendingText: ${_this.debtPendingText}, errors: ${_this.errors}, showErrors: ${_this.showErrors}, failure: ${_this.failure}, templateId: ${_this.templateId}, recurring: ${_this.recurring}, makeRecurring: ${_this.makeRecurring}, noteUses: ${_this.noteUses}, panel: ${_this.panel}, saveOnPick: ${_this.saveOnPick}, accountTouched: ${_this.accountTouched})';
}


}

/// @nodoc
abstract mixin class $MovementFormStateCopyWith<$Res>  {
  factory $MovementFormStateCopyWith(MovementFormState value, $Res Function(MovementFormState) _then) = _$MovementFormStateCopyWithImpl;
@useResult
$Res call({
 MovementFormStatus status, Movement? original, MovementType type, int? categoryId, int? accountId, AmountInput amount, bool amountSelected, String? payeeName, String note, LocalDate? date, bool startsPeriod, bool startsPeriodTouched, bool isPending, List<Account> accounts, List<Category> categories, List<Currency> currencies, List<Payee> payees, List<DebtWithStatus> debts, bool payingDebt, bool categoryTouched, int? debtId, bool newDebt, bool debtTouched, String debtPendingText, Set<MovementError> errors, bool showErrors, Failure? failure, int? templateId, RecurringRequest? recurring, bool makeRecurring, List<NoteUse> noteUses, EntryPanel panel, bool saveOnPick, bool accountTouched
});


$MovementCopyWith<$Res>? get original;

}
/// @nodoc
class _$MovementFormStateCopyWithImpl<$Res>
    implements $MovementFormStateCopyWith<$Res> {
  _$MovementFormStateCopyWithImpl(this._self, this._then);

  final MovementFormState _self;
  final $Res Function(MovementFormState) _then;

/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? original = freezed,Object? type = null,Object? categoryId = freezed,Object? accountId = freezed,Object? amount = null,Object? amountSelected = null,Object? payeeName = freezed,Object? note = null,Object? date = freezed,Object? startsPeriod = null,Object? startsPeriodTouched = null,Object? isPending = null,Object? accounts = null,Object? categories = null,Object? currencies = null,Object? payees = null,Object? debts = null,Object? payingDebt = null,Object? categoryTouched = null,Object? debtId = freezed,Object? newDebt = null,Object? debtTouched = null,Object? debtPendingText = null,Object? errors = null,Object? showErrors = null,Object? failure = freezed,Object? templateId = freezed,Object? recurring = freezed,Object? makeRecurring = null,Object? noteUses = null,Object? panel = null,Object? saveOnPick = null,Object? accountTouched = null,}) {
  return _then(MovementFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MovementFormStatus,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Movement?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MovementType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as AmountInput,amountSelected: null == amountSelected ? _self.amountSelected : amountSelected // ignore: cast_nullable_to_non_nullable
as bool,payeeName: freezed == payeeName ? _self.payeeName : payeeName // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LocalDate?,startsPeriod: null == startsPeriod ? _self.startsPeriod : startsPeriod // ignore: cast_nullable_to_non_nullable
as bool,startsPeriodTouched: null == startsPeriodTouched ? _self.startsPeriodTouched : startsPeriodTouched // ignore: cast_nullable_to_non_nullable
as bool,isPending: null == isPending ? _self.isPending : isPending // ignore: cast_nullable_to_non_nullable
as bool,accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,currencies: null == currencies ? _self.currencies : currencies // ignore: cast_nullable_to_non_nullable
as List<Currency>,payees: null == payees ? _self.payees : payees // ignore: cast_nullable_to_non_nullable
as List<Payee>,debts: null == debts ? _self.debts : debts // ignore: cast_nullable_to_non_nullable
as List<DebtWithStatus>,payingDebt: null == payingDebt ? _self.payingDebt : payingDebt // ignore: cast_nullable_to_non_nullable
as bool,categoryTouched: null == categoryTouched ? _self.categoryTouched : categoryTouched // ignore: cast_nullable_to_non_nullable
as bool,debtId: freezed == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as int?,newDebt: null == newDebt ? _self.newDebt : newDebt // ignore: cast_nullable_to_non_nullable
as bool,debtTouched: null == debtTouched ? _self.debtTouched : debtTouched // ignore: cast_nullable_to_non_nullable
as bool,debtPendingText: null == debtPendingText ? _self.debtPendingText : debtPendingText // ignore: cast_nullable_to_non_nullable
as String,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Set<MovementError>,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as int?,recurring: freezed == recurring ? _self.recurring : recurring // ignore: cast_nullable_to_non_nullable
as RecurringRequest?,makeRecurring: null == makeRecurring ? _self.makeRecurring : makeRecurring // ignore: cast_nullable_to_non_nullable
as bool,noteUses: null == noteUses ? _self.noteUses : noteUses // ignore: cast_nullable_to_non_nullable
as List<NoteUse>,panel: null == panel ? _self.panel : panel // ignore: cast_nullable_to_non_nullable
as EntryPanel,saveOnPick: null == saveOnPick ? _self.saveOnPick : saveOnPick // ignore: cast_nullable_to_non_nullable
as bool,accountTouched: null == accountTouched ? _self.accountTouched : accountTouched // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $MovementCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}


/// Adds pattern-matching-related methods to [MovementFormState].
extension MovementFormStatePatterns on MovementFormState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MovementFormState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MovementFormState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MovementFormState value)  $default,){
final _that = this;
switch (_that) {
case _MovementFormState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MovementFormState value)?  $default,){
final _that = this;
switch (_that) {
case _MovementFormState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MovementFormStatus status,  Movement? original,  MovementType type,  int? categoryId,  int? accountId,  AmountInput amount,  bool amountSelected,  String? payeeName,  String note,  LocalDate? date,  bool startsPeriod,  bool startsPeriodTouched,  bool isPending,  List<Account> accounts,  List<Category> categories,  List<Currency> currencies,  List<Payee> payees,  List<DebtWithStatus> debts,  bool payingDebt,  bool categoryTouched,  int? debtId,  bool newDebt,  bool debtTouched,  String debtPendingText,  Set<MovementError> errors,  bool showErrors,  Failure? failure,  int? templateId,  RecurringRequest? recurring,  bool makeRecurring,  List<NoteUse> noteUses,  EntryPanel panel,  bool saveOnPick,  bool accountTouched)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MovementFormState() when $default != null:
return $default(_that.status,_that.original,_that.type,_that.categoryId,_that.accountId,_that.amount,_that.amountSelected,_that.payeeName,_that.note,_that.date,_that.startsPeriod,_that.startsPeriodTouched,_that.isPending,_that.accounts,_that.categories,_that.currencies,_that.payees,_that.debts,_that.payingDebt,_that.categoryTouched,_that.debtId,_that.newDebt,_that.debtTouched,_that.debtPendingText,_that.errors,_that.showErrors,_that.failure,_that.templateId,_that.recurring,_that.makeRecurring,_that.noteUses,_that.panel,_that.saveOnPick,_that.accountTouched);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MovementFormStatus status,  Movement? original,  MovementType type,  int? categoryId,  int? accountId,  AmountInput amount,  bool amountSelected,  String? payeeName,  String note,  LocalDate? date,  bool startsPeriod,  bool startsPeriodTouched,  bool isPending,  List<Account> accounts,  List<Category> categories,  List<Currency> currencies,  List<Payee> payees,  List<DebtWithStatus> debts,  bool payingDebt,  bool categoryTouched,  int? debtId,  bool newDebt,  bool debtTouched,  String debtPendingText,  Set<MovementError> errors,  bool showErrors,  Failure? failure,  int? templateId,  RecurringRequest? recurring,  bool makeRecurring,  List<NoteUse> noteUses,  EntryPanel panel,  bool saveOnPick,  bool accountTouched)  $default,) {final _that = this;
switch (_that) {
case _MovementFormState():
return $default(_that.status,_that.original,_that.type,_that.categoryId,_that.accountId,_that.amount,_that.amountSelected,_that.payeeName,_that.note,_that.date,_that.startsPeriod,_that.startsPeriodTouched,_that.isPending,_that.accounts,_that.categories,_that.currencies,_that.payees,_that.debts,_that.payingDebt,_that.categoryTouched,_that.debtId,_that.newDebt,_that.debtTouched,_that.debtPendingText,_that.errors,_that.showErrors,_that.failure,_that.templateId,_that.recurring,_that.makeRecurring,_that.noteUses,_that.panel,_that.saveOnPick,_that.accountTouched);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MovementFormStatus status,  Movement? original,  MovementType type,  int? categoryId,  int? accountId,  AmountInput amount,  bool amountSelected,  String? payeeName,  String note,  LocalDate? date,  bool startsPeriod,  bool startsPeriodTouched,  bool isPending,  List<Account> accounts,  List<Category> categories,  List<Currency> currencies,  List<Payee> payees,  List<DebtWithStatus> debts,  bool payingDebt,  bool categoryTouched,  int? debtId,  bool newDebt,  bool debtTouched,  String debtPendingText,  Set<MovementError> errors,  bool showErrors,  Failure? failure,  int? templateId,  RecurringRequest? recurring,  bool makeRecurring,  List<NoteUse> noteUses,  EntryPanel panel,  bool saveOnPick,  bool accountTouched)?  $default,) {final _that = this;
switch (_that) {
case _MovementFormState() when $default != null:
return $default(_that.status,_that.original,_that.type,_that.categoryId,_that.accountId,_that.amount,_that.amountSelected,_that.payeeName,_that.note,_that.date,_that.startsPeriod,_that.startsPeriodTouched,_that.isPending,_that.accounts,_that.categories,_that.currencies,_that.payees,_that.debts,_that.payingDebt,_that.categoryTouched,_that.debtId,_that.newDebt,_that.debtTouched,_that.debtPendingText,_that.errors,_that.showErrors,_that.failure,_that.templateId,_that.recurring,_that.makeRecurring,_that.noteUses,_that.panel,_that.saveOnPick,_that.accountTouched);case _:
  return null;

}
}

}

/// @nodoc


class _MovementFormState extends MovementFormState {
  const _MovementFormState({this.status = MovementFormStatus.loading, this.original, this.type = MovementType.expense, this.categoryId, this.accountId, this.amount = const AmountInput(), this.amountSelected = false, this.payeeName, this.note = '', this.date, this.startsPeriod = false, this.startsPeriodTouched = false, this.isPending = false,  List<Account> accounts = const <Account>[],  List<Category> categories = const <Category>[],  List<Currency> currencies = const <Currency>[],  List<Payee> payees = const <Payee>[],  List<DebtWithStatus> debts = const <DebtWithStatus>[], this.payingDebt = false, this.categoryTouched = false, this.debtId, this.newDebt = false, this.debtTouched = false, this.debtPendingText = '',  Set<MovementError> errors = const <MovementError>{}, this.showErrors = false, this.failure, this.templateId, this.recurring, this.makeRecurring = false,  List<NoteUse> noteUses = const <NoteUse>[], this.panel = EntryPanel.keypad, this.saveOnPick = false, this.accountTouched = false}): _accounts = accounts,_categories = categories,_currencies = currencies,_payees = payees,_debts = debts,_errors = errors,_noteUses = noteUses,super._();
  

@override@JsonKey() final  MovementFormStatus status;
/// The stored movement when editing; `null` when creating.
@override final  Movement? original;
@override@JsonKey() final  MovementType type;
@override final  int? categoryId;
@override final  int? accountId;
@override@JsonKey() final  AmountInput amount;
/// A prefilled amount is replaced by the first digit typed.
@override@JsonKey() final  bool amountSelected;
@override final  String? payeeName;
@override@JsonKey() final  String note;
@override final  LocalDate? date;
@override@JsonKey() final  bool startsPeriod;
/// Whether the user set "Starts period"; then the date no longer
/// changes it.
@override@JsonKey() final  bool startsPeriodTouched;
/// A pending movement shows "Confirm" instead of "Save" (RF-06).
@override@JsonKey() final  bool isPending;
 final  List<Account> _accounts;
@override@JsonKey() List<Account> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}

 final  List<Category> _categories;
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<Currency> _currencies;
@override@JsonKey() List<Currency> get currencies {
  if (_currencies is EqualUnmodifiableListView) return _currencies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_currencies);
}

 final  List<Payee> _payees;
@override@JsonKey() List<Payee> get payees {
  if (_payees is EqualUnmodifiableListView) return _payees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payees);
}

/// Every debt with its status.
 final  List<DebtWithStatus> _debts;
/// Every debt with its status.
@override@JsonKey() List<DebtWithStatus> get debts {
  if (_debts is EqualUnmodifiableListView) return _debts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_debts);
}

/// The expense pays a debt I owe (the grid's Debt payment, RF-09): it
/// asks for the debt instead of the payee, and for its own category.
@override@JsonKey() final  bool payingDebt;
/// Whether the user picked the category; then the debt no longer does.
@override@JsonKey() final  bool categoryTouched;
/// The debt picked; `null` with [newDebt] or before picking.
@override final  int? debtId;
/// The movement creates its debt (RF-09).
@override@JsonKey() final  bool newDebt;
/// Whether the user picked the debt; then the payee no longer does.
@override@JsonKey() final  bool debtTouched;
/// What a loan received leaves pending; the amount when empty.
@override@JsonKey() final  String debtPendingText;
 final  Set<MovementError> _errors;
@override@JsonKey() Set<MovementError> get errors {
  if (_errors is EqualUnmodifiableSetView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_errors);
}

@override@JsonKey() final  bool showErrors;
/// Last failure of a save or delete, shown once by the UI.
@override final  Failure? failure;
/// The template that repeats the movement, when known (RF-06).
@override final  int? templateId;
/// Asks the page to open a template's form on top; cleared once it
/// closes.
@override final  RecurringRequest? recurring;
/// Whether [saveOnPick] goes on to make the movement recurring.
@override@JsonKey() final  bool makeRecurring;
/// Notes already written, to suggest them.
 final  List<NoteUse> _noteUses;
/// Notes already written, to suggest them.
@override@JsonKey() List<NoteUse> get noteUses {
  if (_noteUses is EqualUnmodifiableListView) return _noteUses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_noteUses);
}

@override@JsonKey() final  EntryPanel panel;
/// Save was tapped without a category: picking one saves.
@override@JsonKey() final  bool saveOnPick;
/// Whether the user picked the account; then a category no longer
/// does.
@override@JsonKey() final  bool accountTouched;

/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovementFormStateCopyWith<_MovementFormState> get copyWith => __$MovementFormStateCopyWithImpl<_MovementFormState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovementFormState&&(identical(other.status, status) || other.status == status)&&(identical(other.original, original) || other.original == original)&&(identical(other.type, type) || other.type == type)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.amountSelected, amountSelected) || other.amountSelected == amountSelected)&&(identical(other.payeeName, payeeName) || other.payeeName == payeeName)&&(identical(other.note, note) || other.note == note)&&(identical(other.date, date) || other.date == date)&&(identical(other.startsPeriod, startsPeriod) || other.startsPeriod == startsPeriod)&&(identical(other.startsPeriodTouched, startsPeriodTouched) || other.startsPeriodTouched == startsPeriodTouched)&&(identical(other.isPending, isPending) || other.isPending == isPending)&&const DeepCollectionEquality().equals(other.accounts, _accounts)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.currencies, _currencies)&&const DeepCollectionEquality().equals(other.payees, _payees)&&const DeepCollectionEquality().equals(other.debts, _debts)&&(identical(other.payingDebt, payingDebt) || other.payingDebt == payingDebt)&&(identical(other.categoryTouched, categoryTouched) || other.categoryTouched == categoryTouched)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.newDebt, newDebt) || other.newDebt == newDebt)&&(identical(other.debtTouched, debtTouched) || other.debtTouched == debtTouched)&&(identical(other.debtPendingText, debtPendingText) || other.debtPendingText == debtPendingText)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.showErrors, showErrors) || other.showErrors == showErrors)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.templateId, templateId) || other.templateId == templateId)&&(identical(other.recurring, recurring) || other.recurring == recurring)&&(identical(other.makeRecurring, makeRecurring) || other.makeRecurring == makeRecurring)&&const DeepCollectionEquality().equals(other.noteUses, _noteUses)&&(identical(other.panel, panel) || other.panel == panel)&&(identical(other.saveOnPick, saveOnPick) || other.saveOnPick == saveOnPick)&&(identical(other.accountTouched, accountTouched) || other.accountTouched == accountTouched));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,status,original,type,categoryId,accountId,amount,amountSelected,payeeName,note,date,startsPeriod,startsPeriodTouched,isPending,const DeepCollectionEquality().hash(_accounts),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_currencies),const DeepCollectionEquality().hash(_payees),const DeepCollectionEquality().hash(_debts),payingDebt,categoryTouched,debtId,newDebt,debtTouched,debtPendingText,const DeepCollectionEquality().hash(_errors),showErrors,failure,templateId,recurring,makeRecurring,const DeepCollectionEquality().hash(_noteUses),panel,saveOnPick,accountTouched]);
}

@override
String toString() {
    return 'MovementFormState(status: $status, original: $original, type: $type, categoryId: $categoryId, accountId: $accountId, amount: $amount, amountSelected: $amountSelected, payeeName: $payeeName, note: $note, date: $date, startsPeriod: $startsPeriod, startsPeriodTouched: $startsPeriodTouched, isPending: $isPending, accounts: $accounts, categories: $categories, currencies: $currencies, payees: $payees, debts: $debts, payingDebt: $payingDebt, categoryTouched: $categoryTouched, debtId: $debtId, newDebt: $newDebt, debtTouched: $debtTouched, debtPendingText: $debtPendingText, errors: $errors, showErrors: $showErrors, failure: $failure, templateId: $templateId, recurring: $recurring, makeRecurring: $makeRecurring, noteUses: $noteUses, panel: $panel, saveOnPick: $saveOnPick, accountTouched: $accountTouched)';
}


}

/// @nodoc
abstract mixin class _$MovementFormStateCopyWith<$Res> implements $MovementFormStateCopyWith<$Res> {
  factory _$MovementFormStateCopyWith(_MovementFormState value, $Res Function(_MovementFormState) _then) = __$MovementFormStateCopyWithImpl;
@override @useResult
$Res call({
 MovementFormStatus status, Movement? original, MovementType type, int? categoryId, int? accountId, AmountInput amount, bool amountSelected, String? payeeName, String note, LocalDate? date, bool startsPeriod, bool startsPeriodTouched, bool isPending, List<Account> accounts, List<Category> categories, List<Currency> currencies, List<Payee> payees, List<DebtWithStatus> debts, bool payingDebt, bool categoryTouched, int? debtId, bool newDebt, bool debtTouched, String debtPendingText, Set<MovementError> errors, bool showErrors, Failure? failure, int? templateId, RecurringRequest? recurring, bool makeRecurring, List<NoteUse> noteUses, EntryPanel panel, bool saveOnPick, bool accountTouched
});


@override $MovementCopyWith<$Res>? get original;

}
/// @nodoc
class __$MovementFormStateCopyWithImpl<$Res>
    implements _$MovementFormStateCopyWith<$Res> {
  __$MovementFormStateCopyWithImpl(this._self, this._then);

  final _MovementFormState _self;
  final $Res Function(_MovementFormState) _then;

/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? original = freezed,Object? type = null,Object? categoryId = freezed,Object? accountId = freezed,Object? amount = null,Object? amountSelected = null,Object? payeeName = freezed,Object? note = null,Object? date = freezed,Object? startsPeriod = null,Object? startsPeriodTouched = null,Object? isPending = null,Object? accounts = null,Object? categories = null,Object? currencies = null,Object? payees = null,Object? debts = null,Object? payingDebt = null,Object? categoryTouched = null,Object? debtId = freezed,Object? newDebt = null,Object? debtTouched = null,Object? debtPendingText = null,Object? errors = null,Object? showErrors = null,Object? failure = freezed,Object? templateId = freezed,Object? recurring = freezed,Object? makeRecurring = null,Object? noteUses = null,Object? panel = null,Object? saveOnPick = null,Object? accountTouched = null,}) {
  return _then(_MovementFormState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MovementFormStatus,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Movement?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MovementType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as AmountInput,amountSelected: null == amountSelected ? _self.amountSelected : amountSelected // ignore: cast_nullable_to_non_nullable
as bool,payeeName: freezed == payeeName ? _self.payeeName : payeeName // ignore: cast_nullable_to_non_nullable
as String?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as LocalDate?,startsPeriod: null == startsPeriod ? _self.startsPeriod : startsPeriod // ignore: cast_nullable_to_non_nullable
as bool,startsPeriodTouched: null == startsPeriodTouched ? _self.startsPeriodTouched : startsPeriodTouched // ignore: cast_nullable_to_non_nullable
as bool,isPending: null == isPending ? _self.isPending : isPending // ignore: cast_nullable_to_non_nullable
as bool,accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,currencies: null == currencies ? _self._currencies : currencies // ignore: cast_nullable_to_non_nullable
as List<Currency>,payees: null == payees ? _self._payees : payees // ignore: cast_nullable_to_non_nullable
as List<Payee>,debts: null == debts ? _self._debts : debts // ignore: cast_nullable_to_non_nullable
as List<DebtWithStatus>,payingDebt: null == payingDebt ? _self.payingDebt : payingDebt // ignore: cast_nullable_to_non_nullable
as bool,categoryTouched: null == categoryTouched ? _self.categoryTouched : categoryTouched // ignore: cast_nullable_to_non_nullable
as bool,debtId: freezed == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as int?,newDebt: null == newDebt ? _self.newDebt : newDebt // ignore: cast_nullable_to_non_nullable
as bool,debtTouched: null == debtTouched ? _self.debtTouched : debtTouched // ignore: cast_nullable_to_non_nullable
as bool,debtPendingText: null == debtPendingText ? _self.debtPendingText : debtPendingText // ignore: cast_nullable_to_non_nullable
as String,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Set<MovementError>,showErrors: null == showErrors ? _self.showErrors : showErrors // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,templateId: freezed == templateId ? _self.templateId : templateId // ignore: cast_nullable_to_non_nullable
as int?,recurring: freezed == recurring ? _self.recurring : recurring // ignore: cast_nullable_to_non_nullable
as RecurringRequest?,makeRecurring: null == makeRecurring ? _self.makeRecurring : makeRecurring // ignore: cast_nullable_to_non_nullable
as bool,noteUses: null == noteUses ? _self._noteUses : noteUses // ignore: cast_nullable_to_non_nullable
as List<NoteUse>,panel: null == panel ? _self.panel : panel // ignore: cast_nullable_to_non_nullable
as EntryPanel,saveOnPick: null == saveOnPick ? _self.saveOnPick : saveOnPick // ignore: cast_nullable_to_non_nullable
as bool,accountTouched: null == accountTouched ? _self.accountTouched : accountTouched // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MovementFormState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MovementCopyWith<$Res>? get original {
    if (_self.original == null) {
    return null;
  }

  return $MovementCopyWith<$Res>(_self.original!, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

// dart format on
