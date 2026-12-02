import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/di/injector.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/money/amount_input.dart';
import 'package:saisho_kakeibo/core/money/currency_format.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/money/money_formatter.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/widgets/form_parts.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/features/movements/presentation/cubit/transfer_form_cubit.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_box.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/amount_keypad.dart';
import 'package:saisho_kakeibo/features/movements/presentation/widgets/entry_parts.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// A new transfer from [fromAccountId], or the transfer [id] to edit.
class TransferFormPage extends StatelessWidget {
  const new({this.id, this.fromAccountId, super.key});

  final int? id;
  final int? fromAccountId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<TransferFormCubit>();
        unawaited(cubit.load(fromAccountId: fromAccountId, id: id));
        return cubit;
      },
      child: const TransferFormView(),
    );
  }
}

class TransferFormView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TransferFormCubit, TransferFormState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) async {
            switch (state) {
              // "Save and make recurring" opens the template's form on top
              // and leaves once it closes (RF-06).
              case TransferFormState(
                status: TransferFormStatus.saved,
                makeRecurring: true,
                savedId: final id?,
              ):
                await context.push(AppRoutes.newRecurring(fromMovementId: id));
                if (context.mounted) context.pop(true);
              case TransferFormState(
                status: TransferFormStatus.saved || TransferFormStatus.deleted,
              ):
                context.pop(true);
              case _:
            }
          },
        ),
        BlocListener<TransferFormCubit, TransferFormState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.genericError))),
        ),
      ],
      child: BlocBuilder<TransferFormCubit, TransferFormState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: Text(
              state.isEditing ? l10n.transferEditTitle : l10n.transferNewTitle,
            ),
            actions: [
              // A movement of a template is already recurring.
              if (state.status == TransferFormStatus.editing &&
                  state.original?.recurringTemplateId == null)
                IconButton(
                  tooltip: l10n.movementSaveRecurring,
                  icon: const Icon(Icons.repeat_rounded),
                  onPressed: () => context.read<TransferFormCubit>().submit(
                    makeRecurring: true,
                  ),
                ),
              if (state.isEditing) const _DeleteButton(),
            ],
          ),
          body: switch (state.status) {
            TransferFormStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            TransferFormStatus.notFound => Center(
              child: Text(l10n.movementNotFound),
            ),
            // Read above the Scaffold, which hides the insets from its body.
            _ => _TransferForm(
              state: state,
              keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
            ),
          },
        ),
      ),
    );
  }
}

/// The transfer as the quick entry: the date, what leaves on the brand box
/// with the account it leaves from, what arrives on a second box when the
/// currencies differ, the account it goes to, and the keypad with the
/// category and Save under it.
class _TransferForm extends StatelessWidget {
  const new({required this.state, required this.keyboardOpen});

  final TransferFormState state;
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<TransferFormCubit>();
    final errors = state.showErrors ? state.errors : const <MovementError>{};
    final invalidAmount = errors.contains(MovementError.invalidAmount);
    final twoAmounts = !state.sameCurrency;
    String? result(AmountInput input, String code, CurrencyFormat format) {
      final value = input.hasOperator ? input.evaluate(format) : null;
      return value == null
          ? null
          : l10n.movementResult(
              MoneyFormatter.format(Money(value, code), format),
            );
    }

    void backspace({required bool to}) {
      cubit
        ..editingToChanged(value: to)
        ..keyPressed(KeypadKey.backspace);
    }

    final fromCode = state.fromCurrency?.code ?? '';
    final toCode = state.toCurrency?.code ?? '';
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
              if (twoAmounts) _BoxLabel(l10n.transferSent),
              UnfocusOnPointer(
                child: AmountBox(
                  account: state.from,
                  code: fromCode,
                  text: _text(state.amount, state.fromFormat),
                  result: result(state.amount, fromCode, state.fromFormat),
                  accounts: state.accountOptions,
                  onAccountChanged: cubit.fromChanged,
                  hasError: invalidAmount,
                  focused: twoAmounts && !state.editingTo,
                  onTap: () => cubit.editingToChanged(value: false),
                  onBackspace: () => backspace(to: false),
                ),
              ),
              if (twoAmounts) ...[
                const SizedBox(height: AppSpacing.md),
                _BoxLabel(l10n.transferReceived),
                AmountBox(
                  account: state.to,
                  code: toCode,
                  text: _text(state.toAmount, state.toFormat),
                  result: result(state.toAmount, toCode, state.toFormat),
                  hasError: invalidAmount,
                  focused: state.editingTo,
                  onTap: () => cubit.editingToChanged(value: true),
                  onBackspace: () => backspace(to: true),
                ),
              ],
              if (invalidAmount)
                FormNote(l10n.movementErrorAmount, isError: true),
              if (errors.contains(MovementError.missingAccount) &&
                  state.from == null)
                FormNote(l10n.movementErrorAccount, isError: true),
              const SizedBox(height: AppSpacing.sm),
              _AccountPicker(
                label: l10n.transferTo,
                value: state.toAccountId,
                options: state.accountOptions,
                errorText:
                    errors.contains(MovementError.missingAccount) &&
                        state.to == null
                    ? l10n.transferErrorTo
                    : errors.contains(MovementError.sameAccounts)
                    ? l10n.transferErrorSame
                    : null,
                onChanged: cubit.toChanged,
              ),
              if (state.isInternal) FormNote(l10n.transferInternalHint),
              TextFormField(
                initialValue: state.note,
                onChanged: cubit.noteChanged,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(MovementRules.maxNoteLength),
                ],
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.draw_outlined),
                  hintText: l10n.movementNote,
                ),
              ),
            ],
          ),
        ),
        EntryFooter(
          keypad: keyboardOpen
              ? null
              : AmountKeypad(
                  format: state.editingTo ? state.toFormat : state.fromFormat,
                  onKey: cubit.keyPressed,
                ),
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
          onSave: state.status == TransferFormStatus.saving
              ? null
              : cubit.submit,
        ),
      ],
    );
  }

  static String _text(AmountInput input, CurrencyFormat format) =>
      input.isEmpty ? '0' : input.display(format);
}

/// What a box of a transfer between currencies holds: sent or received.
class _BoxLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.textTheme.labelLarge,
      ),
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final int? value;
  final List<Account> options;
  final ValueChanged<int> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return UnfocusOnPointer(
      child: DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        items: [
          for (final account in options)
            DropdownMenuItem(
              value: account.id,
              child: Text(
                account.isPocket
                    ? '↳ ${account.name}'
                    : '${account.name} · ${account.currencyCode}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (id) {
          if (id != null) onChanged(id);
        },
        decoration: InputDecoration(
          prefixIcon: const DropdownFieldIcon(Icons.call_received_rounded),
          hintText: label,
          errorText: errorText,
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
      tooltip: l10n.transferDeleteTooltip,
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: () async {
        final cubit = context.read<TransferFormCubit>();
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.transferDeleteTitle),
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
