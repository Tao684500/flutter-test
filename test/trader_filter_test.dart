import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_app/features/copy_trading/application/trader_filter_notifier.dart';
import 'package:flutter_test_app/features/copy_trading/application/trader_providers.dart';
import 'package:flutter_test_app/features/copy_trading/domain/trader.dart';
import 'package:flutter_test_app/features/copy_trading/domain/trader_filter.dart';

Trader _trader({
  double pnl = 1000,
  double roi = 10,
  Set<TraderTag> tags = const {},
  bool isApi = false,
}) {
  return Trader(
    id: 'test',
    name: 'Test',
    copierCount: 1,
    copierLimit: 10,
    pnl30d: pnl,
    roi30d: roi,
    aum: 0,
    mdd30d: 0,
    sharpeRatio: 0,
    daysLeadingTrading: 0,
    tags: tags,
    isApiTrader: isApi,
    roiHistory: const <double>[],
  );
}

void main() {
  group('TraderFilter.matches', () {
    test('default filter excludes negative PnL and above-range PnL', () {
      const TraderFilter filter = TraderFilter();

      expect(filter.matches(_trader(pnl: -1)), isFalse);
      expect(filter.matches(_trader(pnl: 500001)), isFalse);
      expect(filter.matches(_trader(pnl: 500000)), isTrue);
    });

    test('tags use OR logic', () {
      final TraderFilter filter = const TraderFilter().copyWith(
        tags: {TraderTag.moneyMaker, TraderTag.lowLeverage},
      );

      expect(filter.matches(_trader(tags: {TraderTag.lowLeverage})), isTrue);
      expect(filter.matches(_trader(tags: {TraderTag.topPerformer})), isFalse);
      expect(filter.matches(_trader()), isFalse);
    });

    test('ROI bucket applies its threshold', () {
      final TraderFilter filter = const TraderFilter().copyWith(
        roiBucket: RoiBucket.atLeastTwentyFive,
      );

      expect(filter.matches(_trader(roi: 25)), isTrue);
      expect(filter.matches(_trader(roi: 24.9)), isFalse);
    });

    test('apiOnly keeps only API traders', () {
      final TraderFilter filter = const TraderFilter().copyWith(apiOnly: true);

      expect(filter.matches(_trader(isApi: true)), isTrue);
      expect(filter.matches(_trader()), isFalse);
    });
  });

  group('filter providers', () {
    test('badge count follows applied filter and resets to all matches', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final int allMatches = container.read(filterBadgeCountProvider);
      container
          .read(traderFilterProvider.notifier)
          .apply(const TraderFilter(apiOnly: true));
      final int apiMatches = container.read(filterBadgeCountProvider);

      expect(apiMatches, lessThan(allMatches));
      expect(
        container
            .read(filteredTradersProvider)
            .every((Trader trader) => trader.isApiTrader),
        isTrue,
      );

      container.read(traderFilterProvider.notifier).reset();
      expect(container.read(filterBadgeCountProvider), allMatches);
    });

    test('filtered list is sorted by 30-day PnL, high to low', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final List<double> pnls = container
          .read(filteredTradersProvider)
          .map((Trader trader) => trader.pnl30d)
          .toList();

      final List<double> sorted = List<double>.of(pnls)
        ..sort((double a, double b) => b.compareTo(a));
      expect(pnls, sorted);
    });
  });
}
