import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/icons/icon_catalog.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The amount of the quick entry on a solid brand box (RF-01): the account
/// it moves on the left, with its currency code, a tap away from another
/// one; the typed amount centered in outlined white ink, with the result
/// of its operations under it; and backspace on the right.
class AmountBox extends StatelessWidget {
  const new({
    required this.account,
    required this.code,
    required this.text,
    required this.onBackspace,
    this.result,
    this.accounts = const [],
    this.onAccountChanged,
    this.highlighted = false,
    this.hasError = false,
    this.focused = false,
    this.onTap,
    this.textKey,
    super.key,
  });

  /// `null` before an account is picked.
  final Account? account;

  /// The currency code shown under the account.
  final String code;

  /// The typed amount, with its operations.
  final String text;

  /// The evaluated amount (`= 15.000`), when it has operations.
  final String? result;

  /// What the account menu offers.
  final List<Account> accounts;

  /// Picks another account; `null` shows the account without a menu.
  final ValueChanged<int>? onAccountChanged;

  /// A prefilled amount, which the first digit replaces.
  final bool highlighted;
  final bool hasError;

  /// The box the keypad types into, when the form has two.
  final bool focused;
  final VoidCallback? onTap;
  final VoidCallback onBackspace;
  final Key? textKey;

  static const double _height = 84;

  /// Most accounts the menu shows before it scrolls.
  static const double _menuMaxHeight = 320;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = context.textTheme;
    final ink = tokens.onBrand;
    final shadows = tokens.onBrandShadows;
    final radius = BorderRadius.circular(tokens.radiusSmall);
    final side = hasError
        ? BorderSide(color: context.colors.error, width: 2)
        : focused
        ? BorderSide(color: ink, width: 2)
        : BorderSide.none;
    return LayoutBuilder(
      builder: (context, constraints) {
        final accountSide = _AccountSide(account: account, code: code);
        return Material(
          color: tokens.brand,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: radius, side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: _height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onAccountChanged case final changed?)
                    PopupMenuButton<int>(
                      tooltip: l10n.movementChooseAccount,
                      initialValue: account?.id,
                      onSelected: changed,
                      position: PopupMenuPosition.under,
                      color: tokens.brand,
                      shape: RoundedRectangleBorder(borderRadius: radius),
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth * 0.85,
                        maxWidth: constraints.maxWidth * 0.85,
                        maxHeight: _menuMaxHeight,
                      ),
                      itemBuilder: (context) => [
                        for (final option in accounts)
                          PopupMenuItem(
                            value: option.id,
                            child: _AccountOption(account: option),
                          ),
                      ],
                      child: accountSide,
                    )
                  else
                    accountSide,
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    indent: AppSpacing.sm,
                    endIndent: AppSpacing.sm,
                    color: ink.withValues(alpha: 0.7),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      // The amount and its result shrink together to fit.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              text,
                              key: textKey,
                              maxLines: 1,
                              style: textTheme.displaySmall?.copyWith(
                                color: ink,
                                shadows: shadows,
                                backgroundColor: highlighted
                                    ? ink.withValues(alpha: 0.25)
                                    : null,
                              ),
                            ),
                            if (result case final value?)
                              Text(
                                value,
                                style: textTheme.titleMedium?.copyWith(
                                  color: ink,
                                  shadows: shadows,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.keypadBackspace,
                    onPressed: onBackspace,
                    icon: Icon(
                      Icons.backspace_outlined,
                      color: ink,
                      shadows: shadows,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The account's line icon over its currency code; a wallet and a
/// question mark before one is picked.
class _AccountSide extends StatelessWidget {
  const new({required this.account, required this.code});

  final Account? account;
  final String code;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final account = this.account;
    return SizedBox(
      width: 72,
      // Shrinks to the box's height with large text.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              account == null
                  ? Icons.account_balance_wallet_outlined
                  : IconCatalog.resolve(account.iconKey).icon,
              size: 32,
              color: tokens.onBrand,
              shadows: tokens.onBrandShadows,
            ),
            Text(
              account == null ? '?' : code,
              style: context.textTheme.labelMedium?.copyWith(
                color: tokens.onBrand,
                shadows: tokens.onBrandShadows,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An account of the menu: its icon, its name (a pocket under its
/// parent's) and its currency.
class _AccountOption extends StatelessWidget {
  const new({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = context.textTheme;
    final ink = tokens.onBrand;
    final shadows = tokens.onBrandShadows;
    return Row(
      children: [
        Icon(
          IconCatalog.resolve(account.iconKey).icon,
          size: 28,
          color: ink,
          shadows: shadows,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                account.isPocket ? '↳ ${account.name}' : account.name,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  color: ink,
                  shadows: shadows,
                ),
              ),
              Text(
                account.currencyCode,
                style: textTheme.labelMedium?.copyWith(
                  color: ink,
                  shadows: shadows,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
