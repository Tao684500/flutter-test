enum TraderTag {
  topPerformer('Top Performer'),
  moneyMaker('Money Maker'),
  mostResilient('Most Resilient'),
  whaleManager('Whale Manager'),
  solidGrowth('Solid Growth'),
  lowLeverage('Low Leverage'),
  mostConsistent('Most Consistent'),
  highRisk('High Risk');

  const TraderTag(this.label);

  final String label;
}

class Trader {
  const Trader({
    required this.id,
    required this.name,
    required this.copierCount,
    required this.copierLimit,
    required this.pnl30d,
    required this.roi30d,
    required this.aum,
    required this.mdd30d,
    required this.sharpeRatio,
    required this.daysLeadingTrading,
    required this.tags,
    required this.isApiTrader,
    required this.roiHistory,
  });

  final String id;
  final String name;

  /// Number of users currently copying this trader.
  final int copierCount;

  /// Maximum number of copiers this trader accepts.
  final int copierLimit;

  /// 30-day profit and loss in USD.
  final double pnl30d;

  /// 30-day return on investment in percent.
  final double roi30d;

  /// Assets under management in USD.
  final double aum;

  /// 30-day maximum drawdown in percent.
  final double mdd30d;

  /// Risk-adjusted return ratio.
  final double sharpeRatio;

  /// Number of days the trader has been leading trades.
  final int daysLeadingTrading;
  final Set<TraderTag> tags;
  final bool isApiTrader;

  /// Values used to draw the sparkline on the card.
  final List<double> roiHistory;
}
