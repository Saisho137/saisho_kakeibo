import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// Asks to confirm the deletion of a movement. When it [repeats], it also
/// offers to delete its recurring template, which otherwise stays (RF-06).
/// `null` when cancelled.
Future<({bool alsoTemplate})?> showDeleteMovementDialog(
  BuildContext context, {
  required String title,
  required String message,
  required bool repeats,
}) => showDialog<({bool alsoTemplate})>(
  context: context,
  builder: (context) =>
      _DeleteMovementDialog(title: title, message: message, repeats: repeats),
);

class _DeleteMovementDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.message,
    required this.repeats,
  });

  final String title;
  final String message;
  final bool repeats;

  @override
  State<_DeleteMovementDialog> createState() => _DeleteMovementDialogState();
}

class _DeleteMovementDialogState extends State<_DeleteMovementDialog> {
  bool _alsoTemplate = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          if (widget.repeats)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.movementDeleteRecurringToo),
              subtitle: Text(l10n.movementDeleteRecurringTooHint),
              value: _alsoTemplate,
              onChanged: (value) =>
                  setState(() => _alsoTemplate = value ?? false),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop((alsoTemplate: _alsoTemplate)),
          child: Text(l10n.actionDelete),
        ),
      ],
    );
  }
}
