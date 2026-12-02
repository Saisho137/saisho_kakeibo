import 'package:material_ui/material_ui.dart';

/// An amount with its currency code before it, small (`COP 5.500`): how
/// the lists show money.
class MoneyText extends StatelessWidget {
  const new({required this.amount, required this.code, this.style, super.key});

  /// The amount, already formatted.
  final String amount;
  final String code;
  final TextStyle? style;

  /// How big the code is next to the amount.
  static const double codeScale = 0.7;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$code ',
            style: TextStyle(fontSize: (base.fontSize ?? 14) * codeScale),
          ),
          TextSpan(text: amount),
        ],
      ),
      style: style,
    );
  }
}
