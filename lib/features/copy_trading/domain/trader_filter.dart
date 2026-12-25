import 'trader.dart';

/// ROI buckets shown in the filter sheet. Single selection.
enum RoiBucket {
  atMostZero('≤0%', maxRoi: 0),
  atLeastTwentyFive('≥25%', minRoi: 25),
  atMostFifty('≤50%', maxRoi: 50),
  atLeastHundred('≥100%', minRoi: 100);

  const RoiBucket(this.label, {this.minRoi, this.maxRoi});

  final String label;
  final double? minRoi;
  final double? maxRoi;

  bool matches(double roi) {
    final double? lower = minRoi;
    final double? upper = maxRoi;
    if (lower != null && roi < lower) {
      return false;
    }
    if (upper != null && roi > upper) {
      return false;
    }
    return true;
  }
}

class TraderFilter {
  const TraderFilter({
    this.tags = const {},
    this.minPnl = defaultMinPnl,
    this.maxPnl = defaultMaxPnl,
    this.roiBucket,
    this.apiOnly = false,
  });

  static const double defaultMinPnl = 0;
  static const double defaultMaxPnl = 500000;

  final Set<TraderTag> tags;
  final double minPnl;
  final double maxPnl;
  final RoiBucket? roiBucket;
  final bool apiOnly;

  /// Returns true when [trader] passes every active criterion.
  ///
  /// Tags use OR logic: a trader matches when it has at least one selected tag.
  bool matches(Trader trader) {
    if (trader.pnl30d < minPnl || trader.pnl30d > maxPnl) {
      return false;
    }
    if (tags.isNotEmpty && trader.tags.intersection(tags).isEmpty) {
      return false;
    }
    final RoiBucket? bucket = roiBucket;
    if (bucket != null && !bucket.matches(trader.roi30d)) {
      return false;
    }
    return !apiOnly || trader.isApiTrader;
  }

  TraderFilter copyWith({
    Set<TraderTag>? tags,
    double? minPnl,
    double? maxPnl,
    RoiBucket? roiBucket,
    bool clearRoiBucket = false,
    bool? apiOnly,
  }) {
    return TraderFilter(
      tags: tags ?? this.tags,
      minPnl: minPnl ?? this.minPnl,
      maxPnl: maxPnl ?? this.maxPnl,
      roiBucket: clearRoiBucket ? null : (roiBucket ?? this.roiBucket),
      apiOnly: apiOnly ?? this.apiOnly,
    );
  }
}
