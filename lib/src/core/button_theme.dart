import 'package:material_ui/material_ui.dart';

/// App-wide settings for [Button] that differ between apps, carried on the
/// theme. Without it a [Button] uses its defaults.
@immutable
class BitcrButtonTheme extends ThemeExtension<BitcrButtonTheme> {
  const BitcrButtonTheme({
    this.outlineBorderColor,
    this.outlinedWhenDisabled = false,
  });

  /// The border of an outline button; `text300` by default.
  final Color? outlineBorderColor;

  /// Keeps a disabled outline button outlined, its border and label in
  /// `baseInactive`, instead of turning it into the filled disabled button.
  final bool outlinedWhenDisabled;

  static BitcrButtonTheme? of(BuildContext context) =>
      Theme.of(context).extension<BitcrButtonTheme>();

  @override
  BitcrButtonTheme copyWith({
    Color? outlineBorderColor,
    bool? outlinedWhenDisabled,
  }) => BitcrButtonTheme(
    outlineBorderColor: outlineBorderColor ?? this.outlineBorderColor,
    outlinedWhenDisabled: outlinedWhenDisabled ?? this.outlinedWhenDisabled,
  );

  @override
  BitcrButtonTheme lerp(BitcrButtonTheme? other, double t) => BitcrButtonTheme(
    outlineBorderColor: Color.lerp(
      outlineBorderColor,
      other?.outlineBorderColor,
      t,
    ),
    outlinedWhenDisabled: t < 0.5
        ? outlinedWhenDisabled
        : other?.outlinedWhenDisabled ?? outlinedWhenDisabled,
  );
}
