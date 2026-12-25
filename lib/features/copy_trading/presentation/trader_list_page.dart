import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/trader_providers.dart';
import 'copy_trading_theme.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/trader_card.dart';

const int _maxBadgeCount = 99;
const double _badgeSize = 16;
const double _filterButtonSize = 36;
const double _tabIndicatorWidth = 2;
const double _tabSpacing = CopyTradingSpacing.s20;
const double _bannerRadius = CopyTradingRadius.lg;
const double _bannerBottomSpacing = CopyTradingSpacing.s32;
const double _leadIconSize = 18;
const double _playIconSize = 20;

class TraderListPage extends ConsumerWidget {
  const TraderListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final traders = ref.watch(filteredTradersProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(CopyTradingSizes.pagePadding),
          children: <Widget>[
            const _TopBar(),
            const SizedBox(height: CopyTradingSpacing.s16),
            const _TitleBlock(),
            const SizedBox(height: CopyTradingSpacing.s16),
            const _EliteBanner(),
            const SizedBox(height: CopyTradingSpacing.s16),
            _TabBar(matchCount: traders.length),
            const SizedBox(height: CopyTradingSpacing.s12),
            const _SortRow(),
            const SizedBox(height: CopyTradingSpacing.s12),
            if (traders.isEmpty)
              const _EmptyState()
            else
              for (final trader in traders) TraderCard(trader: trader),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Text('Spot', style: CopyTradingTextStyles.bodyMdMedium),
        const Icon(Icons.arrow_drop_down, color: CopyTradingColors.textPrimary),
        const Spacer(),
        const _PlayIconButton(),
        const SizedBox(width: CopyTradingSpacing.s8),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: CopyTradingColors.brandYellow,
            foregroundColor: CopyTradingColors.textPrimary,
            elevation: 0,
            minimumSize: const Size(0, CopyTradingSizes.chipHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: CopyTradingSpacing.s12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(CopyTradingRadius.md),
            ),
          ),
          onPressed: () {},
          icon: const Icon(Icons.person_outline, size: _leadIconSize),
          label: const Text(
            'Be a Lead Trader',
            style: CopyTradingTextStyles.buttonSm,
          ),
        ),
      ],
    );
  }
}

class _PlayIconButton extends StatelessWidget {
  const _PlayIconButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(CopyTradingRadius.md),
      onTap: () {},
      child: Container(
        width: CopyTradingSizes.chipHeight,
        height: CopyTradingSizes.chipHeight,
        decoration: BoxDecoration(
          color: CopyTradingColors.surfaceGrey,
          borderRadius: BorderRadius.circular(CopyTradingRadius.md),
        ),
        child: const Icon(
          Icons.play_circle_outline,
          size: _playIconSize,
          color: CopyTradingColors.textPrimary,
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Spot Copy Trading', style: CopyTradingTextStyles.headingXl),
        SizedBox(height: CopyTradingSpacing.s20),
        Text(
          "Follow the world's top crypto traders and copy their trades with one click",
          style: CopyTradingTextStyles.headingXl,
        ),
      ],
    );
  }
}

class _EliteBanner extends StatelessWidget {
  const _EliteBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(CopyTradingSpacing.s12),
      decoration: BoxDecoration(
        color: CopyTradingColors.surfaceGrey,
        borderRadius: BorderRadius.circular(_bannerRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Join Elite Trader Program',
            style: CopyTradingTextStyles.bodyLg,
          ),
          const Text(
            'Up To 30% Profit Share!',
            style: CopyTradingTextStyles.bodyLg,
          ),
          const SizedBox(height: _bannerBottomSpacing),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () {},
                child: const Text(
                  'Join Now',
                  style: CopyTradingTextStyles.bodyMd,
                ),
              ),
              const Spacer(),
              const Text('2/2', style: CopyTradingTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.matchCount});

  final int matchCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: CopyTradingColors.borderGrey)),
      ),
      child: SizedBox(
        height: _filterButtonSize,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _Tab(label: 'Recommended', selected: true),
            const _Tab(label: 'All Portfolios'),
            const _Tab(label: 'My Favorites'),
            const Spacer(),
            Center(child: _FilterButton(matchCount: matchCount)),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: _tabSpacing),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected
                ? CopyTradingColors.brandYellow
                : Colors.transparent,
            width: _tabIndicatorWidth,
          ),
        ),
      ),
      child: Text(
        label,
        style:
            (selected
                    ? CopyTradingTextStyles.bodySmMedium
                    : CopyTradingTextStyles.bodySm)
                .copyWith(
                  color: selected
                      ? CopyTradingColors.textPrimary
                      : CopyTradingColors.textSecondary,
                ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.matchCount});

  final int matchCount;

  @override
  Widget build(BuildContext context) {
    final String badgeText = matchCount > _maxBadgeCount
        ? '$_maxBadgeCount+'
        : '$matchCount';
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        InkWell(
          borderRadius: BorderRadius.circular(CopyTradingRadius.md),
          onTap: () => showFilterBottomSheet(context),
          child: Container(
            width: _filterButtonSize,
            height: _filterButtonSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CopyTradingColors.brandYellowSoft,
              borderRadius: BorderRadius.circular(CopyTradingRadius.md),
            ),
            child: const Icon(
              Icons.filter_list,
              size: _leadIconSize,
              color: CopyTradingColors.textPrimary,
            ),
          ),
        ),
        Positioned(
          right: -_badgeSize / 3,
          top: -_badgeSize / 3,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: _badgeSize,
              minHeight: _badgeSize,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: CopyTradingSpacing.s4,
            ),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CopyTradingColors.brandYellow,
              borderRadius: BorderRadius.all(
                Radius.circular(CopyTradingRadius.full),
              ),
            ),
            child: Text(
              badgeText,
              style: CopyTradingTextStyles.caption.copyWith(
                color: CopyTradingColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text('High PnL ▾', style: CopyTradingTextStyles.bodySm),
        Spacer(),
        Text(
          'More >',
          style: CopyTradingTextStyles.bodySm.copyWith(
            color: CopyTradingColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          'No traders match these filters',
          style: TextStyle(color: CopyTradingColors.textSecondary),
        ),
      ),
    );
  }
}
