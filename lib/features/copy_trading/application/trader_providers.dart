import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_traders.dart';
import '../domain/trader.dart';
import 'trader_filter_notifier.dart';

/// Traders that pass the applied filter, sorted by 30-day PnL (high to low).
final Provider<List<Trader>> filteredTradersProvider = Provider<List<Trader>>((
  Ref ref,
) {
  final filter = ref.watch(traderFilterProvider);
  final List<Trader> matched = mockTraders.where(filter.matches).toList()
    ..sort((Trader a, Trader b) => b.pnl30d.compareTo(a.pnl30d));
  return matched;
});

/// Number shown on the filter button badge: count of traders passing the filter.
final Provider<int> filterBadgeCountProvider = Provider<int>((Ref ref) {
  return ref.watch(filteredTradersProvider).length;
});
