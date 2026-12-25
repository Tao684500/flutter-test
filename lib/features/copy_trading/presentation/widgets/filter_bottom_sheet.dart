import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/trader_filter_notifier.dart';
import '../../domain/trader.dart';
import '../../domain/trader_filter.dart';
import '../copy_trading_theme.dart';
import 'copy_trading_toggle.dart';
import 'filter_choice_chip.dart';

const SliverGridDelegate _tagGridDelegate =
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: CopyTradingSpacing.s8,
      crossAxisSpacing: CopyTradingSpacing.s8,
      mainAxisExtent: CopyTradingSizes.chipHeight,
    );
const double _sectionSpacing = CopyTradingSpacing.s20;
const double _valueBoxHeight = 36;
const double _sliderThumbRadius = 9;

/// Opens the filter sheet. Edits go to [draftTraderFilterProvider] and only
/// reach [traderFilterProvider] on Confirm, so callers pass nothing in.
Future<void> showFilterBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(CopyTradingRadius.xl),
      ),
    ),
    builder: (BuildContext context) => const FilterBottomSheet(),
  );
}

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  void _confirm(BuildContext context, WidgetRef ref) {
    ref
        .read(traderFilterProvider.notifier)
        .apply(ref.read(draftTraderFilterProvider));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TraderFilter draft = ref.watch(draftTraderFilterProvider);
    final DraftTraderFilterNotifier draftNotifier = ref.read(
      draftTraderFilterProvider.notifier,
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CopyTradingSizes.pagePadding,
          CopyTradingSpacing.s12,
          CopyTradingSizes.pagePadding,
          CopyTradingSizes.pagePadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const _DragHandle(),
              const SizedBox(height: CopyTradingSpacing.s12),
              const Text(
                'Advanced Filters',
                style: CopyTradingTextStyles.headingLg,
              ),
              const SizedBox(height: _sectionSpacing),
              _TagSection(
                selected: draft.tags,
                onToggle: draftNotifier.toggleTag,
              ),
              const SizedBox(height: _sectionSpacing),
              _PnlSection(
                minPnl: draft.minPnl,
                maxPnl: draft.maxPnl,
                onChanged: (double min, double max) =>
                    draftNotifier.setPnlRange(minPnl: min, maxPnl: max),
              ),
              const SizedBox(height: _sectionSpacing),
              _RoiSection(
                selected: draft.roiBucket,
                onToggle: draftNotifier.toggleRoiBucket,
              ),
              const SizedBox(height: _sectionSpacing),
              _ApiSwitchRow(
                value: draft.apiOnly,
                onChanged: (bool value) =>
                    draftNotifier.setApiOnly(apiOnly: value),
              ),
              const SizedBox(height: _sectionSpacing),
              _ActionButtons(
                onReset: draftNotifier.reset,
                onConfirm: () => _confirm(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: CopyTradingColors.borderGrey,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: CopyTradingTextStyles.bodySm.copyWith(
        color: CopyTradingColors.textSecondary,
      ),
    );
  }
}

class _TagSection extends StatelessWidget {
  const _TagSection({required this.selected, required this.onToggle});

  final Set<TraderTag> selected;
  final ValueChanged<TraderTag> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle('Tags'),
        const SizedBox(height: CopyTradingSpacing.s8),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: _tagGridDelegate,
          children: <Widget>[
            for (final TraderTag tag in TraderTag.values)
              FilterChoiceChip(
                label: tag.label,
                selected: selected.contains(tag),
                onTap: () => onToggle(tag),
              ),
          ],
        ),
      ],
    );
  }
}

class _PnlSection extends StatelessWidget {
  const _PnlSection({
    required this.minPnl,
    required this.maxPnl,
    required this.onChanged,
  });

  final double minPnl;
  final double maxPnl;
  final void Function(double min, double max) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle('30D PnL'),
        const SizedBox(height: CopyTradingSpacing.s8),
        Row(
          children: <Widget>[
            Expanded(
              child: _ValueBox(
                value: minPnl,
                lowerBound: TraderFilter.defaultMinPnl,
                upperBound: maxPnl,
                onChanged: (double value) => onChanged(value, maxPnl),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: CopyTradingSpacing.s8),
              child: Text('-'),
            ),
            Expanded(
              child: _ValueBox(
                value: maxPnl,
                lowerBound: minPnl,
                upperBound: TraderFilter.defaultMaxPnl,
                onChanged: (double value) => onChanged(minPnl, value),
              ),
            ),
          ],
        ),
        const SizedBox(height: CopyTradingSpacing.s16),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 0.5,
            activeTrackColor: CopyTradingColors.textPrimary,
            inactiveTrackColor: CopyTradingColors.borderGrey,
            thumbColor: CopyTradingColors.brandYellow,
            rangeThumbShape: const RoundRangeSliderThumbShape(
              enabledThumbRadius: _sliderThumbRadius,
            ),
            overlayColor: Colors.transparent,
            overlayShape: SliderComponentShape.noOverlay,
          ),
          child: RangeSlider(
            min: TraderFilter.defaultMinPnl,
            max: TraderFilter.defaultMaxPnl,
            values: RangeValues(minPnl, maxPnl),
            onChanged: (RangeValues values) =>
                onChanged(values.start, values.end),
          ),
        ),
      ],
    );
  }
}

class _ValueBox extends StatefulWidget {
  const _ValueBox({
    required this.value,
    required this.lowerBound,
    required this.upperBound,
    required this.onChanged,
  });

  final double value;
  final double lowerBound;
  final double upperBound;
  final ValueChanged<double> onChanged;

  @override
  State<_ValueBox> createState() => _ValueBoxState();
}

class _ValueBoxState extends State<_ValueBox> {
  late final TextEditingController _controller = TextEditingController(
    text: _formatPnlValue(widget.value),
  );
  late final FocusNode _focusNode = FocusNode()
    ..addListener(_handleFocusChanged);

  @override
  void didUpdateWidget(_ValueBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Slider moves change the value from outside, so refresh the text too.
    if (widget.value != oldWidget.value &&
        double.tryParse(_controller.text) != widget.value) {
      _controller.text = _formatPnlValue(widget.value);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Blocks any keystroke that would exceed the upper bound. The lower bound is
  /// checked on unfocus, so partial input like "4" can still be typed.
  TextEditingValue _boundedValue(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final double? parsed = double.tryParse(newValue.text);
    if (parsed != null && parsed > widget.upperBound) {
      return oldValue;
    }
    return newValue;
  }

  bool _isInBounds(double value) =>
      value >= widget.lowerBound && value <= widget.upperBound;

  void _handleChanged(String text) {
    final double? parsed = double.tryParse(text);
    if (parsed != null && _isInBounds(parsed)) {
      widget.onChanged(parsed);
    }
  }

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) {
      return;
    }
    final double? parsed = double.tryParse(_controller.text);
    if (parsed == null || !_isInBounds(parsed)) {
      _controller.text = _formatPnlValue(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _valueBoxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: CopyTradingColors.borderGrey),
        borderRadius: BorderRadius.circular(CopyTradingRadius.md),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
          TextInputFormatter.withFunction(_boundedValue),
        ],
        textAlign: TextAlign.center,
        style: CopyTradingTextStyles.bodyMd,
        decoration: const InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
        ),
        onChanged: _handleChanged,
      ),
    );
  }
}

String _formatPnlValue(double value) => value.toStringAsFixed(0);

class _RoiSection extends StatelessWidget {
  const _RoiSection({required this.selected, required this.onToggle});

  final RoiBucket? selected;
  final ValueChanged<RoiBucket> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionTitle('ROI'),
        const SizedBox(height: CopyTradingSpacing.s8),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: _tagGridDelegate,
          children: <Widget>[
            for (final RoiBucket bucket in RoiBucket.values)
              FilterChoiceChip(
                label: bucket.label,
                selected: selected == bucket,
                onTap: () => onToggle(bucket),
              ),
          ],
        ),
      ],
    );
  }
}

class _ApiSwitchRow extends StatelessWidget {
  const _ApiSwitchRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: _SectionTitle('API')),
        CopyTradingToggle(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.onReset, required this.onConfirm});

  final VoidCallback onReset;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CopyTradingColors.surfaceGrey,
              foregroundColor: CopyTradingColors.textPrimary,
            ),
            onPressed: onReset,
            child: const Text('Reset'),
          ),
        ),
        const SizedBox(width: CopyTradingSpacing.s12),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CopyTradingColors.brandYellow,
              foregroundColor: CopyTradingColors.textPrimary,
            ),
            onPressed: onConfirm,
            child: const Text('Confirm'),
          ),
        ),
      ],
    );
  }
}
