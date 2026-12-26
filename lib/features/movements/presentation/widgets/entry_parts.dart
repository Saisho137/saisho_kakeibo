import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/core/theme/app_spacing.dart';
import 'package:saisho_kakeibo/core/time/local_date.dart';
import 'package:saisho_kakeibo/core/widgets/catalog_icon_avatar.dart';
import 'package:saisho_kakeibo/features/categories/domain/entities/category.dart';
import 'package:saisho_kakeibo/features/movements/domain/rules/movement_rules.dart';
import 'package:saisho_kakeibo/l10n/l10n.dart';

/// The movement's date above its amount, small and centered, with its
/// weekday (*Tuesday, December 1*); tapping it picks another one.
class EntryDateButton extends StatelessWidget {
  const new({required this.date, required this.onChanged, super.key});

  final LocalDate date;
  final ValueChanged<LocalDate> onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final format = date.year == LocalDate.today().year
        ? DateFormat.MMMMEEEEd(locale)
        : DateFormat.yMMMMEEEEd(locale);
    final text = format.format(date.toDateTime());
    return Center(
      child: Tooltip(
        message: context.l10n.movementChooseDate,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: context.colors.onSurface,
            textStyle: context.textTheme.titleMedium,
          ),
          icon: const Icon(Icons.calendar_today_outlined, size: 20),
          label: Text(text[0].toUpperCase() + text.substring(1)),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: date.toDateTime(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) onChanged(LocalDate.fromDateTime(picked));
          },
        ),
      ),
    );
  }
}

/// The icon before a dropdown of the entry. A dropdown's value sits
/// lower than a text field's, so the icon goes down with it (measured).
class DropdownFieldIcon extends StatelessWidget {
  const new(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Transform.translate(offset: const Offset(0, 0.8), child: Icon(icon));
}

/// The note of an entry, autocompleted with the [options] for what is
/// typed (RF-07), also before typing anything.
class EntryNoteField extends StatelessWidget {
  const new({
    required this.note,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String note;
  final List<String> Function(String typed) options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: note),
      optionsBuilder: (value) => options(value.text),
      onSelected: onChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            // The keyboard's action keeps what was typed: a suggestion is
            // only taken by tapping it.
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(MovementRules.maxNoteLength),
            ],
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.draw_outlined),
              hintText: context.l10n.movementNote,
            ),
          ),
    );
  }
}

/// Lets the user pick one of [options]; the id, or `null` if dismissed.
Future<int?> showCategoryPicker(BuildContext context, List<Category> options) =>
    showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.movementChangeCategory),
        children: [
          for (final option in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(option.id),
              child: Row(
                children: [
                  CatalogIconAvatar(
                    iconKey: option.iconKey,
                    color: Color(option.color),
                    radius: 14,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(child: Text(option.name)),
                ],
              ),
            ),
        ],
      ),
    );

/// The foot of the quick entry: the keypad and, under it, the category
/// the form is shaped by, in a wide box that changes it, beside Save.
class EntryFooter extends StatelessWidget {
  const new({
    required this.category,
    required this.saveLabel,
    required this.onSave,
    this.keypad,
    super.key,
  });

  /// Hidden while the system keyboard is open.
  final Widget? keypad;
  final Widget category;
  final String saveLabel;

  /// `null` while saving.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radiusSmall);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?keypad,
            // Under the keypad's columns: three for the category, the
            // operators' one for Save.
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: category,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.brand,
                        foregroundColor: tokens.onBrand,
                        minimumSize: const Size.fromHeight(_height),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: radius),
                        textStyle: context.textTheme.titleMedium,
                      ),
                      onPressed: onSave,
                      child: FittedBox(child: Text(saveLabel)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const double _height = 56;
}

/// The category of the form, in a wide outlined box: tapping it picks
/// another one. Without one it asks for it, in red after a failed save.
class EntryCategoryButton extends StatelessWidget {
  const new({
    required this.category,
    required this.onTap,
    this.hasError = false,
    super.key,
  });

  final Category? category;
  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final category = this.category;
    final radius = BorderRadius.circular(tokens.radiusSmall);
    final color = hasError ? colors.error : colors.onSurface;
    return Tooltip(
      message: l10n.movementChangeCategory,
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: hasError ? colors.error : tokens.brandLine,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: EntryFooter._height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  if (category != null)
                    CatalogIconAvatar(
                      iconKey: category.iconKey,
                      color: Color(category.color),
                      radius: 16,
                    )
                  else
                    Icon(Icons.category_outlined, color: color),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      category?.name ??
                          (hasError
                              ? l10n.movementErrorCategory
                              : l10n.movementChooseCategory),
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: color,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_drop_down_rounded, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
