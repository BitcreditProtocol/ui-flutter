import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/fonts.dart';
import 'package:bitcr_ui/src/theme/material_theme.dart';
import 'package:bitcr_ui/src/theme/page_transitions.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the [ThemeData] every Bitcredit app should use, so typography, the
/// [BitcrColors] extension and the page transition are wired up identically in
/// all of them.
///
/// App-specific additions (app bar overlay style, ...) stay in the app and go
/// on via `copyWith` — which is also how an app opts out of something set
/// here, e.g.
///
/// ```dart
/// MaterialApp(
///   theme: BitcrTheme.light.copyWith(pageTransitionsTheme: ...),
///   darkTheme: BitcrTheme.dark,
/// )
/// ```
abstract final class BitcrTheme {
  static const String fontFamily = BitcrFonts.family;

  static ThemeData get light => of(BitcrColors.light, Brightness.light);

  static ThemeData get dark => of(BitcrColors.dark, Brightness.dark);

  /// The full Material bridge; see [BitcrMaterialTheme].
  static ThemeData material(BitcrColors colors, Brightness brightness) =>
      BitcrMaterialTheme.material(colors, brightness);

  static const _noLetterSpacing = TextStyle(letterSpacing: 0);

  static const _noLetterSpacingTextTheme = TextTheme(
    displayLarge: _noLetterSpacing,
    displayMedium: _noLetterSpacing,
    displaySmall: _noLetterSpacing,
    headlineLarge: _noLetterSpacing,
    headlineMedium: _noLetterSpacing,
    headlineSmall: _noLetterSpacing,
    titleLarge: _noLetterSpacing,
    titleMedium: _noLetterSpacing,
    titleSmall: _noLetterSpacing,
    bodyLarge: _noLetterSpacing,
    bodyMedium: _noLetterSpacing,
    bodySmall: _noLetterSpacing,
    labelLarge: _noLetterSpacing,
    labelMedium: _noLetterSpacing,
    labelSmall: _noLetterSpacing,
  );

  static ThemeData withoutLetterSpacing(ThemeData theme) => theme.copyWith(
    textTheme: theme.textTheme.merge(_noLetterSpacingTextTheme),
    primaryTextTheme: theme.primaryTextTheme.merge(_noLetterSpacingTextTheme),
  );

  static const _evenLeading = TextStyle(
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const _evenLeadingTextTheme = TextTheme(
    displayLarge: _evenLeading,
    displayMedium: _evenLeading,
    displaySmall: _evenLeading,
    headlineLarge: _evenLeading,
    headlineMedium: _evenLeading,
    headlineSmall: _evenLeading,
    titleLarge: _evenLeading,
    titleMedium: _evenLeading,
    titleSmall: _evenLeading,
    bodyLarge: _evenLeading,
    bodyMedium: _evenLeading,
    bodySmall: _evenLeading,
    labelLarge: _evenLeading,
    labelMedium: _evenLeading,
    labelSmall: _evenLeading,
  );

  static ThemeData of(BitcrColors colors, Brightness brightness) {
    final theme = withoutLetterSpacing(_base(colors, brightness));
    return theme.copyWith(
      textTheme: theme.textTheme.merge(_evenLeadingTextTheme),
      primaryTextTheme: theme.primaryTextTheme.merge(_evenLeadingTextTheme),
    );
  }

  static ThemeData _base(BitcrColors colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: fontFamily,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: BitcrPageTransitionsBuilder(),
          TargetPlatform.macOS: BitcrPageTransitionsBuilder(),
          TargetPlatform.android: BitcrPageTransitionsBuilder(),
          TargetPlatform.fuchsia: BitcrPageTransitionsBuilder(),
          TargetPlatform.linux: BitcrPageTransitionsBuilder(),
          TargetPlatform.windows: BitcrPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: colors.elevation50,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.brand200,
        brightness: brightness,
        surface: colors.elevation50,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.elevation50,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      extensions: [colors],
    );
  }
}
