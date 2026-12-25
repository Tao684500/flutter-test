import 'package:flutter/material.dart';

import '../../domain/trader.dart';
import '../copy_trading_theme.dart';
import '../formatters.dart';
import 'trader_sparkline.dart';

const double _avatarRadius = 24;
const double _memberIconSize = 12;
const double _actionButtonHeight = 36;
const double _metricValueSpacing = CopyTradingSpacing.s2;
const List<BoxShadow> _cardShadows = <BoxShadow>[
  BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
];

class TraderCard extends StatelessWidget {
  const TraderCard({super.key, required this.trader});

  final Trader trader;

  @override
  Widget build(BuildContext context) {
    final bool isApi = trader.isApiTrader;
    return Container(
      margin: const EdgeInsets.only(bottom: CopyTradingSizes.pagePadding),
      padding: const EdgeInsets.all(CopyTradingSizes.pagePadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(CopyTradingRadius.lg),
        gradient: isApi
            ? const LinearGradient(
                colors: <Color>[
                  Color.fromARGB(255, 254, 249, 228),
                  Colors.white,
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              )
            : null,
        color: isApi ? null : Colors.white,
        border: Border.all(color: CopyTradingColors.borderGrey),
        boxShadow: _cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Header(trader: trader),
          const SizedBox(height: CopyTradingSpacing.s12),
          _PnlRow(trader: trader),
          const SizedBox(height: CopyTradingSpacing.s12),
          _MetricsRow(trader: trader),
          const SizedBox(height: CopyTradingSpacing.s12),
          const _ActionRow(),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.trader});

  final Trader trader;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const CircleAvatar(
          radius: _avatarRadius,
          backgroundColor: CopyTradingColors.brandYellow,
        ),
        const SizedBox(width: CopyTradingSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                trader.name,
                style: CopyTradingTextStyles.headingMd.copyWith(
                  color: Colors.black,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: CopyTradingSpacing.s4),
              _MemberPill(
                copierCount: trader.copierCount,
                copierLimit: trader.copierLimit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MemberPill extends StatelessWidget {
  const _MemberPill({required this.copierCount, required this.copierLimit});

  final int copierCount;
  final int copierLimit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CopyTradingSpacing.s4,
        vertical: CopyTradingSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: CopyTradingColors.surfaceGrey,
        borderRadius: BorderRadius.circular(CopyTradingRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.people_outline,
            size: _memberIconSize,
            color: CopyTradingColors.textPrimary,
          ),
          const SizedBox(width: CopyTradingSpacing.s4),
          Text(
            '${formatInteger(copierCount)} / ${formatInteger(copierLimit)}',
            style: CopyTradingTextStyles.bodySm.copyWith(
              color: CopyTradingColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PnlRow extends StatelessWidget {
  const _PnlRow({required this.trader});

  final Trader trader;

  @override
  Widget build(BuildContext context) {
    final Color pnlColor = trader.pnl30d >= 0
        ? CopyTradingColors.profitGreen
        : CopyTradingColors.lossRed;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '30 Days PNL (USD)',
                style: CopyTradingTextStyles.bodySm.copyWith(
                  color: CopyTradingColors.textSecondary,
                ),
              ),
              const SizedBox(height: CopyTradingSpacing.s4),
              Text(
                formatUsd(trader.pnl30d),
                style: CopyTradingTextStyles.headingXl.copyWith(
                  color: pnlColor,
                ),
              ),
              const SizedBox(height: CopyTradingSpacing.s2),
              Row(
                children: <Widget>[
                  Text(
                    'ROI ',
                    style: CopyTradingTextStyles.bodySm.copyWith(
                      color: CopyTradingColors.textSecondary,
                    ),
                  ),
                  Text(
                    formatPercent(trader.roi30d),
                    style: CopyTradingTextStyles.bodySmMedium.copyWith(
                      color: pnlColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        TraderSparkline(values: trader.roiHistory),
      ],
    );
  }
}

class _MetricsRow extends StatelessWidget {
  const _MetricsRow({required this.trader});

  final Trader trader;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _Metric(label: 'AUM', value: formatUsd(trader.aum)),
        _Metric(label: '30 Days MDD', value: formatPercent(trader.mdd30d)),
        _Metric(
          label: 'Days Leading Trading',
          value: formatInteger(trader.daysLeadingTrading),
          valueAlignEnd: true,
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.valueAlignEnd = false,
  });

  final String label;
  final String value;
  final bool valueAlignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: valueAlignEnd
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: CopyTradingTextStyles.caption.copyWith(
              color: CopyTradingColors.textSecondary,
            ),
          ),
          const SizedBox(height: _metricValueSpacing),
          Text(
            value,
            style: CopyTradingTextStyles.bodySmMedium,
            textAlign: valueAlignEnd ? TextAlign.end : TextAlign.start,
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: _actionButtonHeight,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: CopyTradingColors.surfaceGrey,
                foregroundColor: CopyTradingColors.textPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(CopyTradingRadius.md),
                ),
              ),
              onPressed: () {},
              child: const Text('Mock', style: CopyTradingTextStyles.buttonMd),
            ),
          ),
        ),
        const SizedBox(width: CopyTradingSpacing.s8),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: _actionButtonHeight,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: CopyTradingColors.brandYellow,
                foregroundColor: CopyTradingColors.textPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(CopyTradingRadius.md),
                ),
              ),
              onPressed: () {},
              child: const Text('Copy', style: CopyTradingTextStyles.buttonMd),
            ),
          ),
        ),
      ],
    );
  }
}
