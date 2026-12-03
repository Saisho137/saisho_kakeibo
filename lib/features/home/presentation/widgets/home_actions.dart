import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/app/router/app_routes.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/features/movements/domain/entities/movement.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The Expense, Transfer and Income rings at the foot of the Home, visible
/// with the history open too.
class HomeActions extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    // Above the system's gesture bar.
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _RingButton(
            size: _mainRing,
            color: tokens.expenseAccent,
            icon: Icons.remove_rounded,
            tooltip: l10n.homeNewExpense,
            onPressed: () =>
                context.push(AppRoutes.newMovement(MovementType.expense)),
          ),
          _RingButton(
            size: _transferRing,
            color: tokens.transfer,
            icon: Icons.swap_horiz_rounded,
            tooltip: l10n.homeNewTransfer,
            onPressed: () => context.push(AppRoutes.newTransfer()),
          ),
          _RingButton(
            size: _mainRing,
            color: tokens.incomeAccent,
            icon: Icons.add_rounded,
            tooltip: l10n.homeNewIncome,
            onPressed: () =>
                context.push(AppRoutes.newMovement(MovementType.income)),
          ),
        ],
      ),
    );
  }

  static const double _mainRing = 96;
  static const double _transferRing = 56;
}

/// A round button drawn as a ring, without text: its [tooltip] names it,
/// for screen readers too (accessibility). It sinks a little while
/// pressed.
class _RingButton extends StatefulWidget {
  const new({
    required this.size,
    required this.color,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final double size;
  final Color color;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_RingButton> createState() => _RingButtonState();
}

class _RingButtonState extends State<_RingButton> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final color = widget.color;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        label: widget.tooltip,
        excludeSemantics: true,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: (_) => _press(true),
            onTapUp: (_) => _press(false),
            onTapCancel: () => _press(false),
            customBorder: const CircleBorder(),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: size * 0.06),
              ),
              child: Icon(widget.icon, color: color, size: size * 0.45),
            ),
          ),
        ),
      ),
    );
  }
}
