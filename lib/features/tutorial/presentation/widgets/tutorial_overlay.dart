import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/features/tutorial/presentation/cubit/tutorial_cubit.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// Darkens everything but the [target] of the [step] and explains it in a
/// card beside it.
///
/// What it covers cannot be touched, nor read by a screen reader. The
/// target of an action step can be tapped, which is the same as Next, so
/// nobody gets stuck in a step.
class TutorialOverlay extends StatefulWidget {
  const new({
    required this.step,
    required this.target,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
    required this.onRecord,
    super.key,
  });

  final TutorialStep step;

  /// The widget to point at. Without one, the card goes in the middle.
  final GlobalKey? target;
  final VoidCallback onNext;

  /// Also the system's back.
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onRecord;

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay>
    with SingleTickerProviderStateMixin {
  /// Longer than the menu and the history take to open: the light follows
  /// its target until it stops. With animations off, all of them shorten
  /// alike.
  late final AnimationController _move =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 400),
        )
        ..addListener(_track)
        ..addStatusListener((status) {
          if (status.isCompleted) _trackAfterFrame();
        });
  late final Animation<double> _curve = CurvedAnimation(
    parent: _move,
    curve: Curves.easeOutCubic,
  );
  late final Animation<double> _cardOpacity = CurvedAnimation(
    parent: _move,
    curve: const Interval(0.3, 1),
  );

  /// The light: where it is and where it comes from.
  Rect? _light;
  Rect? _from;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A rotation or another text size moves the target.
    MediaQuery.sizeOf(context);
    MediaQuery.textScalerOf(context);
    _start();
  }

  @override
  void didUpdateWidget(TutorialOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) _start();
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  void _start() {
    _from = _light;
    _move.forward(from: 0);
  }

  void _track() {
    final to = _targetRect();
    setState(() {
      _light = to == null ? null : Rect.lerp(_from ?? to, to, _curve.value);
    });
  }

  /// The last frame may have moved the target once more.
  void _trackAfterFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _move.isCompleted) _track();
  });

  /// The target as last laid out, in this overlay's coordinates.
  Rect? _targetRect() {
    final target = widget.target?.currentContext?.findRenderObject();
    final overlay = context.findRenderObject();
    if (target is! RenderBox || !target.hasSize) return null;
    if (overlay is! RenderBox || !overlay.hasSize) return null;
    final origin = overlay.globalToLocal(target.localToGlobal(Offset.zero));
    final rect = (origin & target.size)
        .inflate(AppSpacing.xs)
        .intersect(Offset.zero & overlay.size);
    return rect.isEmpty ? null : rect;
  }

  @override
  Widget build(BuildContext context) {
    final light = _light;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: BlockSemantics(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () {},
                child: CustomPaint(
                  painter: _LightPainter(
                    light: light,
                    radius: Radius.circular(context.tokens.radius),
                  ),
                ),
              ),
            ),
            if (light != null && widget.step.isAction)
              Positioned.fromRect(
                rect: light,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: widget.onNext,
                ),
              ),
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _CardLayout(
                  light: light,
                  safe: MediaQuery.paddingOf(context),
                ),
                child: FadeTransition(
                  opacity: _cardOpacity,
                  child: _Card(
                    step: widget.step,
                    onNext: widget.onNext,
                    onBack: widget.onBack,
                    onSkip: widget.onSkip,
                    onRecord: widget.onRecord,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dark veil with a hole, outlined, where the light is.
class _LightPainter extends CustomPainter {
  const new({required this.light, required this.radius});

  final Rect? light;
  final Radius radius;

  static const Color _veil = Color(0xB3000000);

  @override
  void paint(Canvas canvas, Size size) {
    final veil = Path()..addRect(Offset.zero & size);
    final light = this.light;
    if (light == null) {
      canvas.drawPath(veil, Paint()..color = _veil);
      return;
    }
    final hole = RRect.fromRectAndRadius(light, radius);
    canvas
      ..drawPath(
        veil
          ..addRRect(hole)
          ..fillType = PathFillType.evenOdd,
        Paint()..color = _veil,
      )
      ..drawRRect(
        hole,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_LightPainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.radius != radius;
}

/// Puts the card above or below the light, where there is more room. When
/// the light leaves too little, the card covers its lower part.
class _CardLayout extends SingleChildLayoutDelegate {
  const new({required this.light, required this.safe});

  final Rect? light;
  final EdgeInsets safe;

  static const double _margin = AppSpacing.md;
  static const double _maxWidth = 420;

  /// Share of the screen under which a card would barely fit.
  static const double _minRoom = 0.35;

  double _above(Size size) => (light?.top ?? 0) - safe.top - 2 * _margin;

  double _below(Size size) =>
      size.height - (light?.bottom ?? 0) - safe.bottom - 2 * _margin;

  bool _fitsBeside(Size size) =>
      light != null &&
      max(_above(size), _below(size)) >= size.height * _minRoom;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    final height = _fitsBeside(size)
        ? max(_above(size), _below(size))
        : size.height - safe.vertical - 2 * _margin;
    final width = min(_maxWidth, size.width - safe.horizontal - 2 * _margin);
    return BoxConstraints(
      minWidth: max(0, width),
      maxWidth: max(0, width),
      maxHeight: max(0, height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final light = this.light;
    final bottom = size.height - safe.bottom - _margin - childSize.height;
    final double top;
    if (light == null) {
      top = (size.height - childSize.height) / 2;
    } else if (!_fitsBeside(size)) {
      top = bottom;
    } else if (_above(size) > _below(size)) {
      top = light.top - _margin - childSize.height;
    } else {
      top = light.bottom + _margin;
    }
    return Offset((size.width - childSize.width) / 2, top);
  }

  @override
  bool shouldRelayout(_CardLayout oldDelegate) =>
      oldDelegate.light != light || oldDelegate.safe != safe;
}

class _Card extends StatelessWidget {
  const new({
    required this.step,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
    required this.onRecord,
  });

  final TutorialStep step;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final textTheme = context.textTheme;
    final (title, body) = _texts(l10n);
    final number = step.number;
    return Material(
      color: colors.surfaceContainerHigh,
      elevation: 6,
      borderRadius: BorderRadius.circular(context.tokens.radius),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        // Each step starts at its title.
        key: ValueKey(step),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A screen reader says each step as it comes.
            MergeSemantics(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (number != null)
                      Text(
                        l10n.tutorialProgress(number, TutorialStep.total),
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    Text(title, style: textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(body, style: textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // One row, or as many as large text needs.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: _buttons(l10n),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buttons(AppLocalizations l10n) => switch (step) {
    .welcome => [
      TextButton(onPressed: onSkip, child: Text(l10n.tutorialSkip)),
      FilledButton(onPressed: onNext, child: Text(l10n.tutorialStart)),
    ],
    .done => [
      TextButton(onPressed: onNext, child: Text(l10n.tutorialFinish)),
      FilledButton(onPressed: onRecord, child: Text(l10n.tutorialRecord)),
    ],
    _ => [
      TextButton(onPressed: onSkip, child: Text(l10n.tutorialSkip)),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          TextButton(onPressed: onBack, child: Text(l10n.tutorialBack)),
          FilledButton(onPressed: onNext, child: Text(l10n.tutorialNext)),
        ],
      ),
    ],
  };

  (String, String) _texts(AppLocalizations l10n) => switch (step) {
    .welcome => (l10n.tutorialWelcomeTitle, l10n.tutorialWelcomeBody),
    .movements => (l10n.tutorialMovementsTitle, l10n.tutorialMovementsBody),
    .chart => (l10n.tutorialChartTitle, l10n.tutorialChartBody),
    .period => (l10n.tutorialPeriodTitle, l10n.tutorialPeriodBody),
    .balance => (l10n.tutorialBalanceTitle, l10n.tutorialBalanceBody),
    .history => (l10n.tutorialHistoryTitle, l10n.tutorialHistoryBody),
    .menu => (l10n.tutorialMenuTitle, l10n.tutorialMenuBody),
    .accounts => (l10n.tutorialAccountsTitle, l10n.tutorialAccountsBody),
    .debts => (l10n.tutorialDebtsTitle, l10n.tutorialDebtsBody),
    .recurring => (l10n.tutorialRecurringTitle, l10n.tutorialRecurringBody),
    .done => (l10n.tutorialDoneTitle, l10n.tutorialDoneBody),
  };
}
