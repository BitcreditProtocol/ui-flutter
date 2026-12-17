import 'package:bitcr_ui/src/theme/fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The Material [TextTheme] of the Bitcredit type scale, for apps that style
/// text through `Theme.of(context).textTheme`.
abstract final class BitcrTypography {
  static const _scale = TextTheme(
    // onboarding-scale headings: text-[40px] font-normal tracking-[-0.8px]
    displayLarge: TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w400,
      letterSpacing: -1,
      height: 1.1,
    ),
    displayMedium: TextStyle(
      fontSize: 44,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.9,
      height: 1.1,
    ),
    displaySmall: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.8,
      height: 1.1,
    ),

    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    // page titles: text-[24px] font-medium
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w500,
      height: 1.25,
    ),

    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.4,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.5,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
    ),

    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    // text-sm font-normal leading-5, the workhorse body size
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.33,
    ),

    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.33,
    ),
    // bottom-nav captions: text-[10px] font-medium leading-[14px]
    labelSmall: TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      height: 1.4,
    ),
  );

  static TextTheme resolve(Color color) => _scale.apply(
    fontFamily: BitcrFonts.family,
    bodyColor: color,
    displayColor: color,
  );
}
