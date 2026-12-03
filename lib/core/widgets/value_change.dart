import 'package:material_ui/material_ui.dart';

/// A figure that changes with a quick cross-fade, the new value rising a
/// little into place. Give [child] a key of its value (a `ValueKey` of the
/// amount): a new key plays the change, the same key does nothing.
class ValueChange extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const Duration duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.25),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      child: child,
    );
  }
}
