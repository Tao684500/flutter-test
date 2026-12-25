import 'package:flutter/material.dart';

import '../copy_trading_theme.dart';

/// Rectangular selectable option used for tags and ROI buckets.
class FilterChoiceChip extends StatelessWidget {
  const FilterChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(CopyTradingRadius.md),
      onTap: onTap,
      child: Container(
        height: CopyTradingSizes.chipHeight,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: CopyTradingSpacing.s8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(CopyTradingRadius.md),
          border: Border.all(
            color: selected
                ? CopyTradingColors.textPrimary
                : CopyTradingColors.borderGrey,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: CopyTradingTextStyles.bodySm.copyWith(
            color: CopyTradingColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
