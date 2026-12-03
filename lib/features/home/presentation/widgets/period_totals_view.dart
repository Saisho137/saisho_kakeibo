import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/money/currency.dart';
import 'package:saisho_kakeibo/core/money/money.dart';
import 'package:saisho_kakeibo/core/money/money_formatter.dart';
import 'package:saisho_kakeibo/core/widgets/value_change.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/features/periods/domain/services/period_totals.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// Income in green, Expenses in red and Transfers in gray: the center of
/// the donut (RF-14), all in one size. Tapping one calls [onTap] with its
/// type.
class PeriodTotalsView extends StatelessWidget {
  const new({
    required this.totals,
    required this.currency,
    this.onTap,
    super.key,
  });

  final CurrencyTotals totals;
  final Currency currency;
  final ValueChanged<MovementType>? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    // One style for the three: totals with as many digits look alike.
    final style = context.textTheme.titleLarge;
    Widget line(MovementType type, String label, int amount, Color color) =>
        Semantics(
          label: label,
          button: onTap != null,
          child: InkWell(
            onTap: onTap == null ? null : () => onTap?.call(type),
            borderRadius: BorderRadius.circular(tokens.radiusSmall),
            // A 48 tall touch target each (accessibility).
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
                minWidth: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  widthFactor: 1,
                  child: ValueChange(
                    child: Text(
                      MoneyFormatter.format(
                        Money(amount, currency.code),
                        currency.format,
                      ),
                      key: ValueKey(amount),
                      style: style?.copyWith(color: color),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        line(
          MovementType.income,
          l10n.homeIncome,
          totals.income,
          tokens.income,
        ),
        line(
          MovementType.expense,
          l10n.homeExpenses,
          totals.expenses,
          tokens.expense,
        ),
        line(
          MovementType.transfer,
          l10n.homeTransfers,
          totals.transfers,
          tokens.transfer,
        ),
      ],
    );
  }
}
