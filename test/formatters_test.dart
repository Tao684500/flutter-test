import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_app/features/copy_trading/presentation/formatters.dart';

void main() {
  group('formatUsd', () {
    test('groups thousands and keeps two decimals', () {
      expect(formatUsd(15879.46), '15,879.46');
      expect(formatUsd(1204300), '1,204,300.00');
    });

    test('handles small, zero, and negative values', () {
      expect(formatUsd(0), '0.00');
      expect(formatUsd(999.5), '999.50');
      expect(formatUsd(-12750), '-12,750.00');
    });
  });

  test('formatPercent keeps two decimals and sign', () {
    expect(formatPercent(4.46), '4.46%');
    expect(formatPercent(-3.1), '-3.10%');
  });
}
