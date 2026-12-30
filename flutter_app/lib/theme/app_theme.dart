import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Maroon and cream palette, plus the neutral tones of the forms.
abstract final class AppColors {
  static const maroon = Color(0xFF5A1020);
  static const maroonDark = Color(0xFF390812);
  static const ivory = Color(0xFFF3E6D8);
  static const paper = Color(0xFFFCF7F0);
  static const ink = Color(0xFF4A2A2E);

  static const stone50 = Color(0xFFFAFAF9);
  static const stone100 = Color(0xFFF5F5F4);
  static const stone200 = Color(0xFFE7E5E4);
  static const stone300 = Color(0xFFD6D3D1);
  static const stone400 = Color(0xFFA8A29E);
  static const stone500 = Color(0xFF78716C);
  static const stone600 = Color(0xFF57534E);
  static const stone700 = Color(0xFF44403C);
  static const stone800 = Color(0xFF292524);
  static const stone900 = Color(0xFF1C1917);

  static const rose50 = Color(0xFFFFF1F2);
  static const rose200 = Color(0xFFFECDD3);
  static const rose600 = Color(0xFFE11D48);
  static const rose700 = Color(0xFFBE123C);
  static const rose800 = Color(0xFF9F1239);

  static const emerald50 = Color(0xFFECFDF5);
  static const emerald200 = Color(0xFFA7F3D0);
  static const emerald800 = Color(0xFF065F46);

  static const focusRing = Color(0xFFB4637A);
}

abstract final class AppCurves {
  /// Soft ease-out used by most entrances.
  static const elegant = Cubic(0.22, 1, 0.36, 1);

  /// Used by the envelope panels.
  static const cinematic = Cubic(0.43, 0.13, 0.23, 0.96);
}

/// Text style factories. [tracking] is in em, like CSS `letter-spacing`.
abstract final class AppText {
  /// Size of all the text in the card: 1 is the original size, 0.9 is 10%
  /// smaller.
  static const scale = 0.9;

  /// Text is never scaled below this, so that it stays readable.
  static const _smallest = 10.0;

  /// Flowing script for names and headings. The font has a single weight, so
  /// the engine thickens it for the bolder ones.
  static TextStyle script(
    double size, {
    Color color = AppColors.maroon,
    double height = 1.2,
    FontWeight weight = FontWeight.w600,
  }) => _style('Allura', size, color, weight: weight, height: height);

  /// Serif for most of the card. Large headings use a fine display face; text
  /// uses a sturdier one that stays readable on a phone.
  static TextStyle serif(
    double size, {
    Color color = AppColors.maroon,
    double tracking = 0,
    double height = 1.3,
  }) {
    final heading = size >= 40;
    return _style(
      heading ? 'ViaodaLibre' : 'PlayfairDisplay',
      size,
      color,
      weight: heading ? FontWeight.w400 : FontWeight.w500,
      tracking: tracking,
      height: height,
    ).copyWith(
      fontFeatures: const [
        FontFeature.liningFigures(),
        // Keeps "fl" as two clear letters, as in "Zulkifli".
        FontFeature.disable('liga'),
      ],
    );
  }

  /// Italic for asides, such as "dengan pilihan hatinya".
  static TextStyle italic(double size, {Color color = AppColors.maroon}) =>
      _style(
        'PlayfairDisplay',
        size,
        color,
        weight: FontWeight.w500,
        tracking: 0.02,
        style: FontStyle.italic,
      );

  /// Sturdy, spaced serif for parents' names and the programme.
  static TextStyle slab(
    double size, {
    Color color = AppColors.maroon,
    double tracking = 0.04,
  }) =>
      _style('Eczar', size, color, weight: FontWeight.w600, tracking: tracking);

  /// Countdown digits and their captions.
  static TextStyle digits(double size) =>
      _style('Tinos', size, AppColors.maroon, height: 1);

  /// Plain text: calendar, forms, buttons and the doa.
  static TextStyle sans(
    double size, {
    Color color = AppColors.stone600,
    FontWeight weight = FontWeight.w400,
    double tracking = 0,
    double height = 1.5,
    FontStyle? style,
  }) => _style(
    'OpenSans',
    size,
    color,
    weight: weight,
    tracking: tracking,
    height: height,
    style: style,
  );

  static TextStyle arabic(double size) =>
      _style('Amiri', size, AppColors.maroon, height: 1.8);

  static TextStyle _style(
    String family,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double tracking = 0,
    double height = 1.5,
    FontStyle? style,
  }) {
    final scaled = math.max(size * scale, math.min(size, _smallest));
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: const ['Amiri'],
      fontSize: scaled,
      color: color,
      fontWeight: weight,
      // The variable fonts take their weight from here.
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      letterSpacing: tracking * scaled,
      height: height,
      leadingDistribution: TextLeadingDistribution.even,
      fontStyle: style,
    );
  }
}

ThemeData buildAppTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.maroon,
    surface: AppColors.paper,
  ),
  scaffoldBackgroundColor: AppColors.paper,
  fontFamily: 'OpenSans',
  fontFamilyFallback: const ['Amiri'],
);

/// Responsive breakpoints matching the original design (640 / 768 px).
extension Breakpoints on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// A phone turned on its side: too low to show a whole section at once.
  bool get isSideways => screenHeight < 480 && screenWidth > screenHeight;

  /// Small phones, where every bit of space counts.
  bool get isTiny => screenWidth < 340 || screenHeight < 600;
  bool get isSm => screenWidth >= 640 && !isSideways;
  bool get isMd => screenWidth >= 768 && !isSideways;

  /// Picks [sm] on wide screens, [base] on phones.
  T responsive<T>(T base, T sm) => isSm ? sm : base;
}
