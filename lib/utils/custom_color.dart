import 'package:flutter/material.dart';

/// App palette — BANKGATE brand, measured from the logo: royal blue primary
/// (#1D3FC7), azure accent (#1E9BFF), violet gradient end (#7B2FF7) and the
/// logo's deep navy for dark surfaces. Primary CTAs use [brandGradient]
/// (blue -> violet, like the logo's "B"). Variable names are legacy
/// (e.g. brightGreenColor is now azure).
///
/// Names are load-bearing (referenced across ~400 files) — refine VALUES only,
/// never rename.
class CustomColor {
  // NOTE: the codebase uses primaryDarkColor interchangeably with
  // primaryLightColor in light-mode UI (they were historically the same
  // value), so they MUST stay equal — otherwise light screens render
  // unreadable neon text. Use brightGreenColor explicitly for neon accents.
  static Color primaryDarkColor = const Color(0xFF1D3FC7);
  static const Color secondaryDarkColor = Color(0xFF050A1F);
  static const Color primaryBGDarkColor = Color(0xFF0E1638);
  static const Color primaryDarkScaffoldBackgroundColor = Color(0xFF050A1F);
  static const Color primaryDarkTextColor = Color(0xFFEEF2FF);
  static const Color secondaryDarkTextColor = Color(0xFF2A2B3D);

  // Light theme: brand indigo-navy carries headers, borders, active states
  // (headers, borders, active states) — dark enough for white-on-primary.
  static Color primaryLightColor = const Color(0xFF1D3FC7);
  static const Color secondaryLightColor = Color(0xFF0D2982);
  static const Color primaryBGLightColor = Color(0xFFEEF1FA);
  static const Color primaryLightScaffoldBackgroundColor = Color(0xFFF6F7FC);
  static const Color primaryLightTextColor = Color(0xFF1A1C2E);
  static const Color primaryTextColor = Color(0xFF0C0E1A);
  static const Color secondaryLightTextColor = Color(0xFF5B34D6);
  static const Color cardLightTextColor = Color(0xFFD9D9D9);

  static const Color whiteColor = Color(0xFFffffff);
  static const Color redColor = Color(0xFFE5484D);
  static const Color yellowColor = Color(0xFFF4AB2A);
  static const Color greenColor = Color(0xFF16A34A);
  static const Color blackColor = Color(0xFF000000);
  static const Color currencyColor = Color(0xFF2563EB);
  static const Color thirdColor = Color(0xFFE555E0);
  static const Color transparent = Colors.transparent;
  static const Color successColor = Color(0xFF00BB78);
  static const Color pendingColor = Color(0xFFFF9C09);
  static const Color kDarkBlue = Color(0xFFE3EAFF);

  // Brand accent (logo azure): dark-mode highlights and active states.
  static const Color brightGreenColor = Color(0xFF1E9BFF);

  // Gradient companion for the primary (headers, hero cards): logo violet.
  static const Color primaryGradientEnd = Color(0xFF7B2FF7);

  // Logo blue -> violet gradient for primary CTAs (white label).
  static const Color brandGradientStart = Color(0xFF1673F2);
  static const Color brandGradientEnd = Color(0xFF7B2FF7);
  static const LinearGradient brandGradient = LinearGradient(
    colors: [brandGradientStart, brandGradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Subtle stroke for cards/inputs on light surfaces.
  static const Color borderLightColor = Color(0xFFDCE0EE);
}
