import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/money/money_formatter.dart';
import 'package:saisho_kakeibo/core/widgets/catalog_icon_avatar.dart';
import 'package:saisho_kakeibo/core/widgets/money_text.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/payees/domain/entities/payee.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// What tells [movement] apart, as seen from [accountId]: the other side
/// of a transfer, its payee and its note.
List<String> movementDetails(
  BuildContext context, {
  required Movement movement,
  required int accountId,
  Payee? payee,
  Account? otherAccount,
}) {
  final l10n = context.l10n;
  final other = otherAccount?.name;
  return [
    if (movement.type == MovementType.transfer && other != null)
      if (movement.accountId == accountId)
        l10n.movementTransferTo(other)
      else
        l10n.movementTransferFrom(other),
    ?payee?.name,
    ?movement.note,
    if (movement.isPending) l10n.movementPending,
  ];
}

/// A movement as seen from [accountId]: what it is and how much it moved
/// that account's balance. Pending movements are dimmed (RF-06).
class MovementTile extends StatelessWidget {
  const new({
    required this.movement,
    required this.accountId,
    required this.currency,
    this.category,
    this.payee,
    this.otherAccount,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.dot = false,
    super.key,
  });

  final Movement movement;
  final int accountId;
  final Currency currency;
  final Category? category;
  final Payee? payee;

  /// The other side of a transfer.
  final Account? otherAccount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Held down to act on it, such as deleting it from the history.
  final bool selected;

  /// A compact row led by a dot of its type's color instead of the
  /// category icon, its amount in plain ink: the history's view by day.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final isAdjustment = movement.type == MovementType.adjustment;
    final effect = movement.type == MovementType.income && movement.isPending
        ? movement.amount
        : movement.effectOn(accountId);
    final color = switch (movement.type) {
      MovementType.income => tokens.income,
      MovementType.expense => tokens.expense,
      MovementType.transfer => tokens.transfer,
      MovementType.adjustment => context.colors.onSurfaceVariant,
    };
    final sign = effect > 0 ? '+' : '';
    final details = movementDetails(
      context,
      movement: movement,
      accountId: accountId,
      payee: payee,
      otherAccount: otherAccount,
    );
    final amount = MoneyFormatter.format(
      Money(effect, currency.code),
      currency.format,
    );
    final tile = ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      selectedColor: context.colors.onSurface,
      selectedTileColor: tokens.brand.withValues(alpha: 0.3),
      visualDensity: dot ? VisualDensity.compact : null,
      minLeadingWidth: dot ? 16 : null,
      leading: dot
          ? MovementDot(type: movement.type)
          : isAdjustment
          ? SizedBox.square(
              dimension: 40,
              child: Icon(
                Icons.tune_outlined,
                color: tokens.transfer,
                size: 30,
              ),
            )
          : CatalogIconAvatar(
              iconKey: category?.iconKey ?? '',
              color: Color(category?.color ?? tokens.neutral.toARGB32()),
            ),
      title: Text(
        isAdjustment ? l10n.movementAdjustment : category?.name ?? '',
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: details.isEmpty
          ? null
          : Text(details.join(' · '), overflow: TextOverflow.ellipsis),
      trailing: MoneyText(
        amount: '$sign$amount',
        code: currency.code,
        style: context.textTheme.titleSmall?.copyWith(
          color: dot ? context.colors.onSurface : color,
        ),
      ),
    );
    return movement.isPending ? Opacity(opacity: 0.6, child: tile) : tile;
  }
}

/// A dot of the color of a movement's type, leading its row.
class MovementDot extends StatelessWidget {
  const new({required this.type, super.key});

  final MovementType type;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = switch (type) {
      MovementType.income => tokens.incomeAccent,
      MovementType.expense => tokens.expenseAccent,
      _ => tokens.transfer,
    };
    return SizedBox.square(
      dimension: 16,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 10),
        ),
      ),
    );
  }
}
