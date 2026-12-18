import 'package:bitcr_ui/src/core/button_theme.dart';
import 'package:bitcr_ui/src/core/spinner.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

enum ButtonVariant {
  primary,
  outline,
  disabled,

  /// Orange text without a frame, for a secondary action in running text or
  /// beside a form, like "Forgot PIN?".
  link,
}

enum ButtonSize { large, medium, small }

/// The standard action button: a flat [ElevatedButton] over the color tokens,
/// with a 1px border on every variant so the outline one lines up with the
/// filled ones.
///
/// [style] is merged *over* the computed style, so a call site can override a
/// single property without restating the variant.
///
/// Without [onPressed] and [onLongPress] the button is disabled, as if
/// [disabled] were set. [expand] stretches it to the full width. [icon] goes
/// before the label, or after it with [IconAlignment.end].
///
/// [isLoading] disables the button and swaps its label for a [Spinner] in the
/// label's color, keeping the button's size so the layout doesn't jump.
class Button extends StatelessWidget {
  const Button({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.buttonSize = ButtonSize.medium,
    this.disabled = false,
    this.style,
    this.onLongPress,
    this.foregroundColor,
    this.expand = false,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.isLoading = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize buttonSize;
  final bool disabled;
  final ButtonStyle? style;
  final VoidCallback? onLongPress;
  final Color? foregroundColor;
  final bool expand;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final isDisabled =
        disabled || isLoading || (onPressed == null && onLongPress == null);
    final buttonTheme = BitcrButtonTheme.of(context);
    final isOutlinedWhenDisabled =
        isDisabled &&
        variant == ButtonVariant.outline &&
        (buttonTheme?.outlinedWhenDisabled ?? false);
    final isLink = variant == ButtonVariant.link;
    final keepsVariant = isOutlinedWhenDisabled || isLink;
    final effectiveVariant = isDisabled && !keepsVariant
        ? ButtonVariant.disabled
        : variant;
    final isInactive = isDisabled && keepsVariant;

    final Color bg = switch (effectiveVariant) {
      ButtonVariant.disabled => colors.baseInactive,
      ButtonVariant.primary => colors.baseActive,
      ButtonVariant.outline || ButtonVariant.link => Colors.transparent,
    };
    final Color fg =
        foregroundColor ??
        (isInactive ? colors.baseInactive : null) ??
        switch (effectiveVariant) {
          ButtonVariant.disabled => colors.textInactive,
          ButtonVariant.primary => colors.textActive,
          ButtonVariant.outline => colors.text300,
          ButtonVariant.link => colors.brand200,
        };
    final Color border =
        foregroundColor ??
        (isOutlinedWhenDisabled ? colors.baseInactive : null) ??
        switch (effectiveVariant) {
          ButtonVariant.disabled => colors.baseInactive,
          ButtonVariant.primary => colors.baseActive,
          ButtonVariant.outline =>
            buttonTheme?.outlineBorderColor ?? colors.text300,
          ButtonVariant.link => Colors.transparent,
        };
    final (
      double height,
      EdgeInsets padding,
      TextStyle textStyle,
    ) = switch (buttonSize) {
      ButtonSize.large => (
        52,
        const EdgeInsets.symmetric(horizontal: 24),
        context.bitcrText.textSmMedium(color: fg),
      ),
      ButtonSize.medium => (
        44,
        const EdgeInsets.symmetric(horizontal: 20),
        context.bitcrText.textSmMedium(color: fg),
      ),
      ButtonSize.small => (
        38,
        const EdgeInsets.symmetric(horizontal: 16),
        context.bitcrText.textXsMedium(color: fg),
      ),
    };

    // a link sizes like a text button: at least 64 x 40, never stretched
    final minimumSize = isLink
        ? const Size(64, 40)
        : Size(expand ? double.infinity : 0, height);
    // a link grows with its padding and text size, as a text button does
    final maximumSize = isLink ? Size.infinite : Size(double.infinity, height);

    final defaultStyle = ButtonStyle(
      backgroundColor: WidgetStateProperty.all(bg),
      foregroundColor: WidgetStateProperty.all(fg),
      elevation: WidgetStateProperty.all(0),
      padding: WidgetStateProperty.all(
        isLink ? const EdgeInsets.symmetric(horizontal: 12) : padding,
      ),
      minimumSize: WidgetStateProperty.all(minimumSize),
      maximumSize: WidgetStateProperty.all(maximumSize),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BitcrRadius.md),
          side: isLink ? BorderSide.none : BorderSide(color: border),
        ),
      ),
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      textStyle: WidgetStateProperty.all(textStyle),
    );

    return ElevatedButton(
      onPressed: isDisabled ? null : onPressed,
      onLongPress: isDisabled ? null : onLongPress,
      style: style?.merge(defaultStyle) ?? defaultStyle,
      child: isLoading
          ? Spinner(color: fg)
          : icon == null
          ? child
          : _withIcon(fg),
    );
  }

  Widget _withIcon(Color color) {
    final icon = IconTheme.merge(
      data: IconThemeData(color: color, size: 18),
      child: this.icon!,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: iconAlignment == IconAlignment.start
          ? [icon, const SizedBox(width: 8), Flexible(child: child)]
          : [Flexible(child: child), const SizedBox(width: 8), icon],
    );
  }
}
