import 'package:flutter/material.dart';

abstract final class CopyTradingColors {
  static const Color brandYellow = Color(0xFFF0B90B);
  static const Color brandYellowSoft = Color(0xFFFEF6D8);
  static const Color profitGreen = Color(0xFF0ECB81);
  static const Color lossRed = Color(0xFFF6465D);
  static const Color textPrimary = Color(0xFF1E2329);
  static const Color textSecondary = Color(0xFF707A8A);
  static const Color surfaceGrey = Color(0xFFF5F5F5);
  static const Color borderGrey = Color(0xFFEAECEF);
  static const Color scrimGrey = Color(0x66000000);
  static const Color switchOn = Color(0xFF66C266);
  static const Color switchOff = Color(0xFFC4C4C6);
}

/// Typography tokens from the design spec (font family: Inter).
abstract final class CopyTradingTextStyles {
  static const String fontFamily = 'Inter';

  static const TextStyle headingXl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
  );
  static const TextStyle headingLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );
  static const TextStyle headingMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );
  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 22 / 16,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );
  static const TextStyle bodyMdMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );
  static const TextStyle bodySmMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: 14 / 10,
  );
  static const TextStyle buttonLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );
  static const TextStyle buttonMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
  );
  static const TextStyle buttonSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
  );
}

/// Spacing tokens (spacing.2 … spacing.32).
abstract final class CopyTradingSpacing {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
}

/// Border radius tokens (radius.none … radius.full).
abstract final class CopyTradingRadius {
  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double full = 999;
}

abstract final class CopyTradingSizes {
  static const double pagePadding = CopyTradingSpacing.s16;
  static const double chipHeight = 36;
  static const double sparklineWidth = 72;
  static const double sparklineHeight = 36;
}
