import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:saisho_kakeibo/core/extensions/build_context_x.dart';
import 'package:saisho_kakeibo/features/periods/domain/entities/period.dart';
import 'package:saisho_kakeibo/features/periods/presentation/widgets/period_label.dart';

/// One page per period, newest first: swiping right goes back in time,
/// like a photo gallery. Above, a strip with the periods' dates that
/// scrolls on its own; tapping one goes to it. It opens on
/// [initialIndex]; give it a new key to open there again, such as when the
/// period type changes. A new [index] moves it there, so that two of them
/// show the same period, such as the Home and its history.
class PeriodPageView extends StatefulWidget {
  const new({
    required this.periods,
    required this.initialIndex,
    required this.itemBuilder,
    this.index,
    this.onPageChanged,
    this.strip = true,
    this.stripKey,
    this.pagesKey,
    super.key,
  });

  final List<Period> periods;
  final int initialIndex;

  /// The period to show, when something else picks it.
  final int? index;

  /// Whether the strip of dates goes above the pages.
  final bool strip;

  /// Find the strip and the pages on screen, such as for the tutorial.
  final Key? stripKey;
  final Key? pagesKey;
  final Widget Function(BuildContext context, Period period) itemBuilder;
  final ValueChanged<Period>? onPageChanged;

  @override
  State<PeriodPageView> createState() => _PeriodPageViewState();
}

class _PeriodPageViewState extends State<PeriodPageView> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void didUpdateWidget(PeriodPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.index;
    if (index == null || index == _index) return;
    // After the frame, as moving reports the page to whoever builds this.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients && index != _index) {
        _controller.jumpToPage(index);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pageChanged(int index) {
    setState(() => _index = index);
    widget.onPageChanged?.call(widget.periods[index]);
  }

  /// A neighbor slides in; a far period comes at once, instead of sliding
  /// through every page between.
  void _go(int index) {
    if ((index - _index).abs() > 1) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final periods = widget.periods;
    final pages = PageView.builder(
      key: widget.pagesKey,
      controller: _controller,
      reverse: true,
      itemCount: periods.length,
      onPageChanged: _pageChanged,
      itemBuilder: (context, index) =>
          widget.itemBuilder(context, periods[index]),
    );
    if (!widget.strip) return pages;
    return Column(
      children: [
        PeriodStrip(
          key: widget.stripKey,
          periods: periods,
          selected: _index,
          onSelected: _go,
        ),
        Expanded(child: pages),
      ],
    );
  }
}

/// The periods' dates in a row, newest on the right like their pages,
/// with [selected] centered and its neighbors peeking at the sides. It
/// scrolls freely, without changing the period; tapping a date calls
/// [onSelected].
class PeriodStrip extends StatefulWidget {
  const new({
    required this.periods,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<Period> periods;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<PeriodStrip> createState() => _PeriodStripState();
}

class _PeriodStripState extends State<PeriodStrip> {
  final ScrollController _controller = ScrollController();

  /// Width of a date, as a share of the strip.
  static const double _share = 0.5;

  double _itemWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _center(jump: true));
  }

  @override
  void didUpdateWidget(PeriodStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _center());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Brings the selected date to the middle.
  void _center({bool jump = false}) {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final offset = min(widget.selected * _itemWidth, position.maxScrollExtent);
    if (jump) {
      _controller.jumpTo(offset);
    } else {
      _controller.animateTo(
        offset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colors = context.colors;
    return SizedBox(
      height: kMinInteractiveDimension,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          _itemWidth = width * _share;
          return ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            // Newest on the right, as swiping right goes back in time.
            reverse: true,
            padding: EdgeInsets.symmetric(horizontal: (width - _itemWidth) / 2),
            itemExtent: _itemWidth,
            itemCount: widget.periods.length,
            itemBuilder: (context, index) {
              final selected = index == widget.selected;
              return Semantics(
                button: true,
                selected: selected,
                child: InkWell(
                  onTap: () => widget.onSelected(index),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        periodLabel(context, widget.periods[index]),
                        maxLines: 1,
                        style: selected
                            ? textTheme.titleMedium
                            : textTheme.titleSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
