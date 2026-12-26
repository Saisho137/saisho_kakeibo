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
import 'package:saisho_kakeibo/features/debts/domain/entities/debt.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/category_grid_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/movement_form_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_box.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_keypad.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/delete_movement_dialog.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/entry_category_grid.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/entry_parts.dart';
import 'package:saisho_kakeibo/features/recurring/domain/rules/recurring_rules.dart';
import 'package:saisho_kakeibo/features/recurring/presentation/open_recurring.dart';
import 'package:saisho_kakeibo/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The quick entry (RF-01) in one screen: a new income or expense, which
/// starts on its category grid unless it comes with a category, a payee or
/// a debt, or the movement [id] to edit. It pops `true` once saved.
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
    return MultiBlocProvider(
      providers: [
        // Loaded once the form knows its type (an edited movement's too).
        BlocProvider(create: (_) => getIt<CategoryGridCubit>()),
        BlocProvider(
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
        ),
      ],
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
          listenWhen: (previous, current) =>
              previous.status == MovementFormStatus.loading &&
              current.status == MovementFormStatus.editing,
          listener: (context, state) =>
              context.read<CategoryGridCubit>().load(state.type),
        ),
        BlocListener<MovementFormCubit, MovementFormState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            switch (state) {
              case MovementFormState(
                status: MovementFormStatus.saved || MovementFormStatus.deleted,
              ):
                context.pop(true);
              case _:
            }
          },
        ),
        // The template's form opens on top; back from it nothing is saved
        // and this one is as it was (RF-06).
        BlocListener<MovementFormCubit, MovementFormState>(
          listenWhen: (previous, current) =>
              previous.recurring == null && current.recurring != null,
          listener: (context, state) async {
            final cubit = context.read<MovementFormCubit>();
            final accepted = await openRecurring(context, state.recurring!);
            if (!cubit.isClosed) await cubit.recurringClosed(accepted);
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
                // Loans never repeat.
                if (state.status == MovementFormStatus.editing &&
                    RecurringRules.allows(
                      state.category?.role ?? CategoryRole.custom,
                    ))
                  IconButton(
                    tooltip: state.templateId == null
                        ? l10n.movementMakeRecurring
                        : l10n.movementEditRecurring,
                    icon: Icon(
                      state.templateId == null
                          ? Icons.repeat_rounded
                          : Icons.repeat_on_rounded,
                    ),
                    onPressed: context.read<MovementFormCubit>().makeRecurring,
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

/// The entry in one screen: the date and the amount on its brand box on
/// top; under them, either the category grid or, like a curtain coming
/// down once a category is picked, the category's fields, the keypad, and
/// the category beside Save. Tapping the category brings the grid back in
/// the keypad's place; back or the amount box bring the keypad back.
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
    final picking = state.panel == EntryPanel.categories;
    // From the grid, back returns to the keypad when there is something
    // to return to: a category, or a Save waiting for one.
    final backToKeypad =
        picking &&
        (state.categoryId != null || state.saveOnPick || state.payingDebt);
    return PopScope(
      canPop: !backToKeypad,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) cubit.showKeypad();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.sm),
                EntryDateButton(
                  date: state.date ?? LocalDate.today(),
                  onChanged: cubit.dateChanged,
                ),
                const SizedBox(height: AppSpacing.sm),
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
                    // The amount first: the box brings the keypad up.
                    onTap: picking ? cubit.showKeypad : null,
                    onBackspace: () => cubit.keyPressed(KeypadKey.backspace),
                  ),
                ),
                if (errors.contains(MovementError.invalidAmount))
                  FormNote(l10n.movementErrorAmount, isError: true),
                if (errors.contains(MovementError.missingAccount))
                  FormNote(l10n.movementErrorAccount, isError: true),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: _curtain,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => ClipRect(
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
              ),
              child: picking
                  ? EntryCategoryGrid(
                      key: const ValueKey(EntryPanel.categories),
                      selectedId: state.categoryId,
                      payingDebt: state.payingDebt,
                      notice: state.payingDebt
                          ? l10n.movementPickPaidCategory
                          : state.saveOnPick
                          ? l10n.movementPickToSave
                          : null,
                      onCategory: cubit.categoryPicked,
                      onPayee: cubit.payeePicked,
                      onDebt: cubit.debtPicked,
                      onDebtPayment: cubit.debtPaymentPicked,
                      onAdd: () async {
                        final grid = context.read<CategoryGridCubit>();
                        await context.push(
                          AppRoutes.newCategory(
                            state.type == MovementType.income
                                ? CategoryType.income
                                : CategoryType.expense,
                          ),
                        );
                        await grid.load(state.type);
                        await cubit.categoryAdded();
                      },
                    )
                  : _Fields(
                      key: const ValueKey(EntryPanel.keypad),
                      state: state,
                      keyboardOpen: keyboardOpen,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  static const Duration _curtain = Duration(milliseconds: 280);
}

/// What comes down with the category: its fields, the keypad, and the
/// category beside Save.
class _Fields extends StatelessWidget {
  const new({required this.state, required this.keyboardOpen, super.key});

  final MovementFormState state;
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovementFormCubit>();
    final errors = state.showErrors ? state.errors : const <MovementError>{};
    return Column(
      children: [
        Expanded(
          child: ListView(
            // Clear of the amount box, which is heavy.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              0,
            ),
            children: [
              // Rebuilt with the category, which may bring a payee.
              if (state.showsPayee)
                _PayeeField(
                  key: ValueKey(('payee', state.categoryId)),
                  state: state,
                ),
              if (state.debtType != null) _DebtSection(state: state),
              const SizedBox(height: AppSpacing.sm),
              // Rebuilt with the payee, whose notes it suggests.
              EntryNoteField(
                key: ValueKey(('note', state.payeeId, state.categoryId)),
                note: state.note,
                options: state.noteOptions,
                onChanged: cubit.noteChanged,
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
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              cubit.showCategories();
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
  const new({required this.state, super.key});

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
              hintText: state.alwaysNewDebt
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
        final repeats = await cubit.repeats();
        if (!context.mounted) return;
        final confirmed = await showDeleteMovementDialog(
          context,
          title: l10n.movementDeleteTitle,
          message: l10n.movementDeleteMessage,
          repeats: repeats,
        );
        if (confirmed != null) {
          await cubit.delete(alsoTemplate: confirmed.alsoTemplate);
        }
      },
    );
  }
}

/// The debt of a movement (RF-09): the one paid, collected or added to,
/// or the fields of the debt the movement creates.
class _DebtSection extends StatelessWidget {
  const new({required this.state});

  final MovementFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<MovementFormCubit>();
    final errors = state.showErrors ? state.errors : const <MovementError>{};
    final missing = errors.contains(MovementError.missingDebt);
    String money(int amount) => MoneyFormatter.format(
      Money(amount, state.currency?.code ?? ''),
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
                      line.debt.iOwe
                          ? l10n.movementDebtOptionPaid(
                              line.debt.name,
                              money(line.status.paid),
                            )
                          : l10n.movementDebtOption(
                              line.debt.name,
                              money(line.status.pending),
                            ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (state.mayCreateDebt)
                  DropdownMenuItem(child: Text(l10n.movementNewDebt)),
              ],
              // Beside its buttons only the name fits: what was paid goes
              // under it.
              selectedItemBuilder: state.payingDebt
                  ? (_) => [
                      for (final line in state.debtOptions)
                        Text(line.debt.name, overflow: TextOverflow.ellipsis),
                    ]
                  : null,
              onChanged: cubit.debtChanged,
              decoration: InputDecoration(
                prefixIcon: const DropdownFieldIcon(Icons.handshake_outlined),
                hintText: state.payingDebt && state.debtOptions.isEmpty
                    ? l10n.movementNoDebts
                    : l10n.movementDebt,
                helperText: switch (state.debt) {
                  final line? when state.payingDebt => l10n.debtsPaid(
                    money(line.status.paid),
                  ),
                  _ => null,
                },
                errorText: missing && !state.createsDebt
                    ? l10n.movementErrorDebt
                    : null,
              ),
            ),
          );
    return Column(
      children: [
        if (state.payingDebt)
          Row(
            children: [
              Expanded(child: picker!),
              IconButton(
                tooltip: l10n.debtsNewTooltip,
                icon: const Icon(Icons.add_rounded),
                onPressed: () async {
                  await context.push(AppRoutes.newDebt(DebtType.iOwe));
                  if (!cubit.isClosed) await cubit.debtAdded();
                },
              ),
              IconButton(
                tooltip: l10n.movementLeaveDebtPayment,
                icon: const Icon(Icons.close_rounded),
                onPressed: cubit.debtPaymentLeft,
              ),
            ],
          )
        else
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
              hintText: l10n.movementDebtPending,
              helperText: l10n.movementDebtPendingHint,
            ),
            onChanged: cubit.debtPendingChanged,
          ),
        ],
      ],
    );
  }
}
