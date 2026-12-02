import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/core/money/amount_input.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/money/money_formatter.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/widgets/form_parts.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/movement_form_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_box.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_keypad.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/entry_parts.dart';
import 'package:saisho_kakeibo/features/recurring/domain/rules/recurring_rules.dart';
import 'package:saisho_kakeibo/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The quick entry form (RF-01): a new income or expense from a category
/// or a payee, or the movement [id] to edit. It pops `true` once saved.
class MovementFormPage extends StatelessWidget {
  const new({
    this.id,
    this.type = MovementType.expense,
    this.categoryId,
    this.payeeId,
    this.debtId,
    super.key,
  });

  final int? id;
  final MovementType type;
  final int? categoryId;
  final int? payeeId;

  /// Starts the payment or collection of this debt ("Pay", RF-09).
  final int? debtId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = getIt<MovementFormCubit>();
        final settings = context.read<SettingsCubit>().state.settings;
        unawaited(
          cubit.load(
            type: type,
            categoryId: categoryId,
            payeeId: payeeId,
            debtId: debtId,
            id: id,
            minDays: settings.minDaysBetweenPeriods,
          ),
        );
        return cubit;
      },
      child: const MovementFormView(),
    );
  }
}

class MovementFormView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<MovementFormCubit, MovementFormState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) async {
            switch (state) {
              // "Save and make recurring" opens the template's form on top
              // and leaves once it closes (RF-06).
              case MovementFormState(
                status: MovementFormStatus.saved,
                makeRecurring: true,
                savedId: final id?,
              ):
                await context.push(AppRoutes.newRecurring(fromMovementId: id));
                if (context.mounted) context.pop(true);
              case MovementFormState(
                status: MovementFormStatus.saved || MovementFormStatus.deleted,
              ):
                context.pop(true);
              case _:
            }
          },
        ),
        BlocListener<MovementFormCubit, MovementFormState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.genericError))),
        ),
      ],
      child: BlocBuilder<MovementFormCubit, MovementFormState>(
        builder: (context, state) {
          final income = state.type == MovementType.income;
          return Scaffold(
            appBar: AppBar(
              leading: const BackButton(),
              title: Text(switch ((state.isEditing, income)) {
                (false, false) => l10n.movementNewExpenseTitle,
                (false, true) => l10n.movementNewIncomeTitle,
                (true, false) => l10n.movementEditExpenseTitle,
                (true, true) => l10n.movementEditIncomeTitle,
              }),
              actions: [
                // A movement of a template is already recurring; loans
                // never repeat.
                if (state.status == MovementFormStatus.editing &&
                    state.original?.recurringTemplateId == null &&
                    RecurringRules.allows(
                      state.category?.role ?? CategoryRole.custom,
                    ))
                  IconButton(
                    tooltip: l10n.movementSaveRecurring,
                    icon: const Icon(Icons.repeat_rounded),
                    onPressed: () => context.read<MovementFormCubit>().submit(
                      makeRecurring: true,
                    ),
                  ),
                if (state.isEditing) const _DeleteButton(),
              ],
            ),
            body: switch (state.status) {
              MovementFormStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
              MovementFormStatus.notFound => Center(
                child: Text(l10n.movementNotFound),
              ),
              // Read above the Scaffold, which hides the insets from its
              // body.
              _ => _MovementForm(
                state: state,
                keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
              ),
            },
          );
        },
      ),
    );
  }
}

/// The entry as in Monefy: the date, the amount on its brand box with the
/// account, wide fields with icons, and the keypad with the category and
/// Save under it.
class _MovementForm extends StatelessWidget {
  const new({required this.state, required this.keyboardOpen});

  final MovementFormState state;

  /// The system keyboard takes the keypad's place while a text field is
  /// focused.
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovementFormCubit>();
    final errors = state.showErrors ? state.errors : const <MovementError>{};
    final result = state.result;
    final code = state.currency?.code ?? '';
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            children: [
              const SizedBox(height: AppSpacing.sm),
              EntryDateButton(
                date: state.date ?? LocalDate.today(),
                onChanged: cubit.dateChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              UnfocusOnPointer(
                child: AmountBox(
                  textKey: const Key('movementAmount'),
                  account: state.account,
                  code: code,
                  text: state.amount.isEmpty
                      ? '0'
                      : state.amount.display(state.format),
                  result: result == null
                      ? null
                      : l10n.movementResult(
                          MoneyFormatter.format(
                            Money(result, code),
                            state.format,
                          ),
                        ),
                  accounts: state.accountOptions,
                  onAccountChanged: cubit.accountChanged,
                  highlighted: state.amountSelected,
                  hasError: errors.contains(MovementError.invalidAmount),
                  onBackspace: () => cubit.keyPressed(KeypadKey.backspace),
                ),
              ),
              if (errors.contains(MovementError.invalidAmount))
                FormNote(l10n.movementErrorAmount, isError: true),
              if (errors.contains(MovementError.missingAccount))
                FormNote(l10n.movementErrorAccount, isError: true),
              const SizedBox(height: AppSpacing.sm),
              if (state.showsPayee) _PayeeField(state: state),
              if (state.debtType != null) _DebtSection(state: state),
              TextFormField(
                initialValue: state.note,
                onChanged: cubit.noteChanged,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(MovementRules.maxNoteLength),
                ],
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.draw_outlined),
                  labelText: l10n.movementNote,
                ),
              ),
              if (state.isSalary)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.flag_outlined),
                  title: Text(l10n.movementStartsPeriod),
                  subtitle: Text(l10n.movementStartsPeriodHint),
                  value: state.startsPeriod,
                  onChanged: (value) => cubit.startsPeriodChanged(value: value),
                ),
            ],
          ),
        ),
        EntryFooter(
          keypad: keyboardOpen
              ? null
              : AmountKeypad(format: state.format, onKey: cubit.keyPressed),
          category: EntryCategoryButton(
            category: state.category,
            hasError: errors.contains(MovementError.missingCategory),
            onTap: () async {
              final picked = await showCategoryPicker(
                context,
                state.categoryOptions,
              );
              if (picked != null) cubit.categoryChanged(picked);
            },
          ),
          saveLabel: state.isPending ? l10n.movementConfirm : l10n.actionSave,
          onSave: state.status == MovementFormStatus.saving
              ? null
              : cubit.submit,
        ),
      ],
    );
  }
}

/// The payee field, autocompleted with the stored payees (RF-07). A loan
/// received names its debt here, since the debt is its own payee (RF-09).
class _PayeeField extends StatelessWidget {
  const new({required this.state});

  final MovementFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovementFormCubit>();
    final missing =
        state.showErrors &&
        state.createsDebt &&
        state.errors.contains(MovementError.missingDebt);
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: state.payeeName ?? ''),
      optionsBuilder: (value) => state.payeeOptions(value.text),
      onSelected: cubit.payeeChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            onChanged: cubit.payeeChanged,
            onFieldSubmitted: (_) => onSubmitted(),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.storefront_outlined),
              labelText: state.alwaysNewDebt
                  ? l10n.movementDebtName
                  : l10n.movementPayee,
              errorText: !missing
                  ? null
                  : state.alwaysNewDebt
                  ? l10n.movementErrorDebtName
                  : l10n.movementErrorDebtPayee,
            ),
          ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: l10n.movementDeleteTooltip,
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: () async {
        final cubit = context.read<MovementFormCubit>();
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.movementDeleteTitle),
            content: Text(l10n.movementDeleteMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.actionCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.actionDelete),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await cubit.delete();
      },
    );
  }
}

/// The debt of a debt category (RF-09): the one paid, collected or added
/// to, or the fields of the debt the movement creates.
class _DebtSection extends StatelessWidget {
  const new({required this.state});

  final MovementFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovementFormCubit>();
    final errors = state.showErrors ? state.errors : const <MovementError>{};
    final missing = errors.contains(MovementError.missingDebt);
    String left(int pending) => MoneyFormatter.format(
      Money(pending, state.currency?.code ?? ''),
      state.format,
    );
    final picker = state.alwaysNewDebt
        ? null
        : UnfocusOnPointer(
            child: DropdownButtonFormField<int?>(
              key: ValueKey(('debt', state.debtId, state.newDebt)),
              initialValue: state.createsDebt ? null : state.debtId,
              isExpanded: true,
              items: [
                for (final line in state.debtOptions)
                  DropdownMenuItem(
                    value: line.debt.id,
                    child: Text(
                      l10n.movementDebtOption(
                        line.debt.name,
                        left(line.status.pending),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (state.mayCreateDebt)
                  DropdownMenuItem(child: Text(l10n.movementNewDebt)),
              ],
              onChanged: cubit.debtChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.handshake_outlined),
                labelText: l10n.movementDebt,
                errorText: missing && !state.createsDebt
                    ? l10n.movementErrorDebt
                    : null,
              ),
            ),
          );
    return Column(
      children: [
        ?picker,
        if (state.alwaysNewDebt) ...[
          TextFormField(
            key: const ValueKey('debtPending'),
            initialValue: state.debtPendingText,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
            ],
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.pending_outlined),
              labelText: l10n.movementDebtPending,
              helperText: l10n.movementDebtPendingHint,
            ),
            onChanged: cubit.debtPendingChanged,
          ),
          UnfocusOnPointer(
            child: DropdownButtonFormField<int>(
              key: ValueKey(('debtPillar', state.debtPillarId)),
              initialValue: state.debtPillarId,
              items: [
                for (final p in state.pillars)
                  DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              onChanged: cubit.debtPillarChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.view_column_outlined),
                labelText: l10n.movementDebtPillar,
                errorText: errors.contains(MovementError.missingDebtPillar)
                    ? l10n.movementErrorDebtPillar
                    : null,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
