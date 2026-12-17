import 'package:bitcr_ui/src/core/button_theme.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/fonts.dart';
import 'package:bitcr_ui/src/theme/page_transitions.dart';
import 'package:bitcr_ui/src/theme/typography.dart';
import 'package:material_ui/material_ui.dart';

/// A full Material [ThemeData] over the Bitcredit tokens, for apps that still
/// use Material widgets (FilledButton, showModalBottomSheet, NavigationBar):
/// the color scheme maps every Material role onto a [BitcrColors] token and
/// the component themes match the bitcr_ui widgets, so a screen looks the
/// same before and after it moves to them.
abstract final class BitcrMaterialTheme {
  static ThemeData get light => material(BitcrColors.light, Brightness.light);

  static ThemeData get dark => material(BitcrColors.dark, Brightness.dark);

  static ThemeData material(BitcrColors colors, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.brand200,
      onPrimary: BitcrColors.light.baseActive,
      primaryContainer: colors.brand50,
      onPrimaryContainer: BitcrColors.light.baseActive,
      secondary: colors.elevation350,
      onSecondary: colors.text300,
      secondaryContainer: colors.elevation250,
      onSecondaryContainer: colors.text300,
      tertiary: colors.signalSuccess,
      onTertiary: colors.textActive,
      error: colors.signalError,
      onError: colors.textActive,
      surface: colors.elevation50,
      onSurface: colors.text300,
      onSurfaceVariant: colors.text200,
      surfaceContainerLowest: colors.elevation50,
      surfaceContainerLow: colors.elevation100,
      surfaceContainer: colors.elevation200,
      surfaceContainerHigh: colors.elevation250,
      surfaceContainerHighest: colors.elevation300,
      outline: colors.divider200,
      outlineVariant: colors.divider50,
    );

    final text = BitcrTypography.resolve(colors.text300);
    final cursor = ColorScheme.fromSeed(
      seedColor: colors.brand200,
      brightness: brightness,
    ).primary;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [
        colors,
        BitcrButtonTheme(
          outlineBorderColor: colors.divider300,
          outlinedWhenDisabled: true,
        ),
      ],
      fontFamily: BitcrFonts.family,
      textTheme: text,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const BitcrPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: colors.elevation50,
      canvasColor: colors.elevation50,
      dividerColor: colors.divider100,
      dividerTheme: DividerThemeData(
        color: colors.divider100,
        space: 1,
        thickness: 0.5,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.elevation50,
        foregroundColor: colors.text300,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.text300,
          foregroundColor: colors.textActive,
          disabledBackgroundColor: colors.baseInactive,
          disabledForegroundColor: colors.textInactive,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: colors.text300,
              disabledForegroundColor: colors.baseInactive,
              minimumSize: const Size.fromHeight(52),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              textStyle: text.labelLarge,
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  color: states.contains(WidgetState.disabled)
                      ? colors.baseInactive
                      : colors.divider300,
                ),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.brand200,
          textStyle: text.labelLarge,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cursor,
        selectionHandleColor: cursor,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: brightness == Brightness.dark
            ? colors.elevation250
            : colors.elevation50,
        modalBackgroundColor: brightness == Brightness.dark
            ? colors.elevation250
            : colors.elevation50,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        modalBarrierColor: Colors.black.withValues(alpha: 0.8),
        constraints: const BoxConstraints(maxWidth: 430),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.divider50),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.elevation50,
        indicatorColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.text300
                : colors.text200,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? colors.text300
                : colors.text200,
          ),
        ),
      ),
      iconTheme: IconThemeData(color: colors.text300),
    );
  }
}
