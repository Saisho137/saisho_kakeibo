import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/widgets/catalog_icon_avatar.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/account.dart';
import 'package:saisho_kakeibo/features/accounts/domain/entities/accounts_x.dart';
import 'package:saisho_kakeibo/features/accounts/presentation/cubit/accounts_cubit.dart';

/// Settings → Balance: the "Include in Balance" switch of every active
/// account, each one followed by its pockets, which have their own.
class BalanceAccountsSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final all = context.select<AccountsCubit, List<Account>?>(
      (cubit) => cubit.state.accounts,
    );
    final active = (all ?? const <Account>[]).where((a) => !a.isArchived);
    final accounts = [
      for (final account in active)
        if (!account.isPocket) ...[account, ...active.pocketsOf(account.id)],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final account in accounts)
          SwitchListTile(
            key: ValueKey(account.id),
            contentPadding: account.isPocket
                ? const EdgeInsets.only(
                    left: AppSpacing.xl + AppSpacing.md,
                    right: AppSpacing.lg,
                  )
                : null,
            secondary: CatalogIconAvatar(
              iconKey: account.iconKey,
              color: Color(account.color),
            ),
            title: Text(account.name),
            subtitle: Text(account.currencyCode),
            value: account.includeInBalance,
            onChanged: (value) => context
                .read<AccountsCubit>()
                .setIncludeInBalance(account, value: value),
          ),
      ],
    );
  }
}
