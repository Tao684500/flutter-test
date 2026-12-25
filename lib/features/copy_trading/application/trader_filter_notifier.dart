import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trader.dart';
import '../domain/trader_filter.dart';

/// Holds the applied filter.
///
/// Uses [NotifierProvider] rather than an autoDispose provider, so the state
/// survives leaving and re-entering the list page or closing the sheet.
class TraderFilterNotifier extends Notifier<TraderFilter> {
  @override
  TraderFilter build() => const TraderFilter();

  void apply(TraderFilter filter) {
    state = filter;
  }

  void reset() {
    state = const TraderFilter();
  }
}

final NotifierProvider<TraderFilterNotifier, TraderFilter>
traderFilterProvider = NotifierProvider<TraderFilterNotifier, TraderFilter>(
  TraderFilterNotifier.new,
);

/// Holds edits made in the filter sheet until Confirm.
///
/// Autodispose, so each time the sheet opens it starts from the applied filter
/// and unconfirmed edits are dropped when the sheet closes.
class DraftTraderFilterNotifier extends Notifier<TraderFilter> {
  @override
  TraderFilter build() => ref.read(traderFilterProvider);

  void toggleTag(TraderTag tag) {
    final Set<TraderTag> tags = Set<TraderTag>.of(state.tags);
    if (!tags.remove(tag)) {
      tags.add(tag);
    }
    state = state.copyWith(tags: tags);
  }

  void toggleRoiBucket(RoiBucket bucket) {
    state = state.roiBucket == bucket
        ? state.copyWith(clearRoiBucket: true)
        : state.copyWith(roiBucket: bucket);
  }

  void setPnlRange({required double minPnl, required double maxPnl}) {
    state = state.copyWith(minPnl: minPnl, maxPnl: maxPnl);
  }

  void setApiOnly({required bool apiOnly}) {
    state = state.copyWith(apiOnly: apiOnly);
  }

  void reset() {
    state = const TraderFilter();
  }
}

final NotifierProvider<DraftTraderFilterNotifier, TraderFilter>
draftTraderFilterProvider =
    NotifierProvider.autoDispose<DraftTraderFilterNotifier, TraderFilter>(
      DraftTraderFilterNotifier.new,
    );
