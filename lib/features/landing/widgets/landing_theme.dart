import 'package:flutter/material.dart';
import 'package:juslegal/core/core.dart';

/// Editorial palette & typography scoped to the public landing page.
///
/// Reuses [AppColors.deepNavy] from the core app theme for brand continuity,
/// paired with crisp archival legal-paper surfaces, Judicial Maroon ([maroon])
/// as the single confident accent, bundled `NotoSerif` for official record
/// headings, and bundled `IBMPlexSans` for legible body & UI text.
class LandingPalette {
  LandingPalette._();

  static const Color navy = AppColors.deepNavy;
  static const Color navyDeep = AppColors.deepNavyDark;
  static const Color paper = Color(0xFFF6F7F9);
  static const Color sheet = Color(0xFFFFFFFF);
  static const Color sheetTint = Color(0xFFF1F4F8);

  /// Single confident accent color inspired by Indian judicial binding & seals.
  static const Color maroon = Color(0xFF841B2D);
  static const Color maroonDark = Color(0xFF661422);
  static const Color maroonTint = Color(0xFFF8EEF0);

  static const Color inkPrimary = AppColors.deepNavy;
  static const Color inkSecondary = Color(0xFF3E526B);
  static const Color inkMuted = Color(0xFF5D7087);

  static const Color rule = Color(0xFFCFD8E3);
  static const Color ruleStrong = Color(0xFF162B49);

  static const Color onDarkPrimary = Color(0xFFFFFFFF);
  static const Color onDarkSecondary = Color(0xFFD5DFEC);
  static const Color onDarkRule = Color(0xFF2D476B);
}

class LandingTypography {
  LandingTypography._();

  static const String _serifFamily = 'NotoSerif';
  static const List<String> _serifFallback = ['Georgia', 'Times New Roman', 'serif'];

  static const String _sansFamily = 'IBMPlexSans';
  static const List<String> _sansFallback = ['NotoSansDevanagari', 'sans-serif'];

  static TextStyle display(double size, {Color color = LandingPalette.inkPrimary}) {
    return TextStyle(
      fontFamily: _serifFamily,
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.14,
      letterSpacing: -0.25,
      color: color,
    );
  }

  static TextStyle heading(double size, {Color color = LandingPalette.inkPrimary}) {
    return TextStyle(
      fontFamily: _serifFamily,
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.24,
      color: color,
    );
  }

  static TextStyle subheading(double size, {Color color = LandingPalette.inkPrimary}) {
    return TextStyle(
      fontFamily: _sansFamily,
      fontFamilyFallback: _sansFallback,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: color,
    );
  }

  static TextStyle body(double size, {Color color = LandingPalette.inkSecondary}) {
    return TextStyle(
      fontFamily: _sansFamily,
      fontFamilyFallback: _sansFallback,
      fontSize: size,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: color,
    );
  }

  static TextStyle bodyStrong(double size, {Color color = LandingPalette.inkPrimary}) {
    return TextStyle(
      fontFamily: _sansFamily,
      fontFamilyFallback: _sansFallback,
      fontSize: size,
      fontWeight: FontWeight.w600,
      height: 1.5,
      color: color,
    );
  }

  static TextStyle button(double size, {Color color = Colors.white}) {
    return TextStyle(
      fontFamily: _sansFamily,
      fontFamilyFallback: _sansFallback,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: color,
    );
  }
}
