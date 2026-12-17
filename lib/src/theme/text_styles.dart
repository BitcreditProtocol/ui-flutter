import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The type scale. Every style defaults its color to [BitcrColors.text300],
/// so call sites only pass `color:` when they want a different token.
class BitcrTextStyles {
  const BitcrTextStyles(this.colors);

  final BitcrColors colors;

  TextStyle displayMdRegular({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 40,
    fontWeight: FontWeight.w400,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 1.25,
  );

  TextStyle displaySmSemibold({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 38 / 32,
  );

  TextStyle displayXsMedium({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 32 / 24,
  );

  TextStyle textLgMedium({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 30 / 20,
  );

  TextStyle textMdMedium({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 24 / 16,
  );

  TextStyle textMdRegular({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 24 / 16,
  );

  TextStyle textSmMedium({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 20 / 14,
  );

  TextStyle textSmRegular({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 20 / 14,
  );

  TextStyle textXsMedium({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 18 / 12,
  );

  TextStyle textXsRegular({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.family,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 18 / 12,
  );

  /// Fixed-width text for machine values — keys, hashes, IDs, URLs — where
  /// columns of characters should line up. 13px sits it optically level with
  /// [textSmRegular] body text around it.
  TextStyle mono({Color? color}) => TextStyle(
    fontFamily: BitcrFonts.mono,
    fontFamilyFallback: BitcrFonts.monoFallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: color ?? colors.text300,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
    height: 20 / 13,
  );
}

extension BitcrTextStylesContext on BuildContext {
  BitcrTextStyles get bitcrText => BitcrTextStyles(BitcrColors.of(this));
}
