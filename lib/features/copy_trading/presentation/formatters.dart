const int _usdDecimalDigits = 2;
const int _percentDecimalDigits = 2;
const int _ratioDecimalDigits = 2;
const int _thousandsGroupSize = 3;

/// Adds thousands separators to the integer part of an already-formatted number.
String _groupThousands(String digits) {
  final bool isNegative = digits.startsWith('-');
  final String unsigned = isNegative ? digits.substring(1) : digits;
  final List<String> parts = unsigned.split('.');
  final String integerPart = parts.first;
  final StringBuffer grouped = StringBuffer();
  for (int index = 0; index < integerPart.length; index++) {
    final int remaining = integerPart.length - index;
    if (index > 0 && remaining % _thousandsGroupSize == 0) {
      grouped.write(',');
    }
    grouped.write(integerPart[index]);
  }
  final String fraction = parts.length > 1 ? '.${parts[1]}' : '';
  return '${isNegative ? '-' : ''}$grouped$fraction';
}

/// Formats a USD amount with thousands separators, e.g. `15,879.46`.
String formatUsd(double value) {
  return _groupThousands(value.toStringAsFixed(_usdDecimalDigits));
}

/// Formats a percentage, e.g. `4.46%`.
String formatPercent(double value) =>
    '${value.toStringAsFixed(_percentDecimalDigits)}%';

/// Formats an integer with thousands separators.
String formatInteger(int value) => _groupThousands(value.toString());

/// Formats a ratio with two decimals, e.g. `2.15`.
String formatRatio(double value) => value.toStringAsFixed(_ratioDecimalDigits);
