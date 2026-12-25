import 'package:flutter/material.dart';

import '../copy_trading_theme.dart';

const double _trackWidth = 52;
const double _trackHeight = 28;
const double _thumbWidth = 34;
const double _thumbBorderWidth = 2;
const double _iconInset = CopyTradingSpacing.s8;
const double _onIconWidth = 2;
const double _onIconHeight = 12;
const double _offIconSize = 12;
const Duration _animationDuration = Duration(milliseconds: 200);

/// Pill-shaped on/off toggle: green track with a bar icon when on,
/// grey track with a ring icon when off.
class CopyTradingToggle extends StatelessWidget {
  const CopyTradingToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final Color trackColor = value
        ? CopyTradingColors.switchOn
        : CopyTradingColors.switchOff;
    final Alignment thumbAlignment = value
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final Alignment iconAlignment = value
        ? Alignment.centerLeft
        : Alignment.centerRight;

    return Semantics(
      toggled: value,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: _animationDuration,
          width: _trackWidth,
          height: _trackHeight,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(CopyTradingRadius.full),
          ),
          child: Stack(
            children: <Widget>[
              Align(
                alignment: iconAlignment,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _iconInset),
                  child: _ToggleIcon(isOn: value),
                ),
              ),
              AnimatedAlign(
                duration: _animationDuration,
                alignment: thumbAlignment,
                child: Container(
                  width: _thumbWidth,
                  height: _trackHeight,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(CopyTradingRadius.full),
                    border: Border.all(
                      color: trackColor,
                      width: _thumbBorderWidth,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleIcon extends StatelessWidget {
  const _ToggleIcon({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    if (isOn) {
      return Container(
        width: _onIconWidth,
        height: _onIconHeight,
        color: Colors.white,
      );
    }
    return Container(
      width: _offIconSize,
      height: _offIconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: CopyTradingColors.switchOff,
          width: _thumbBorderWidth,
        ),
      ),
    );
  }
}
