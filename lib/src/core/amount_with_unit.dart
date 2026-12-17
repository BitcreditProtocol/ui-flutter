import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

/// How an [AmountWithUnit] gets smaller when it doesn't fit its width.
enum AmountFit {
  /// Shrinks continuously, as one picture, to exactly the width available.
  scaleDown,

  /// Steps both texts down [AmountWithUnit.typeScale] until they fit, so the
  /// amount always lands on a size of the type scale. Below the smallest step
  /// it shrinks as [scaleDown] does.
  typeScale,

  /// Never shrinks; a parent that is too narrow clips or overflows it.
  none,
}

/// An amount and its unit on one line — `1,250 sat`, `€ 12.00` — for the big
/// figures of a payment or a balance. Layout only: the app formats both
/// strings, decides the sign, and hides the amount when it should be hidden.
///
/// The two are aligned on their baselines, so a unit in a smaller type still
/// sits on the amount's line; [alignBaselines] off centres them vertically
/// instead. [unitFirst] puts the unit in front, for currencies written that
/// way.
///
/// Without a [unitStyle] the unit takes the amount's style one step down
/// [typeScale], in a regular weight and the secondary text colour.
///
/// When the line is wider than its parent, [fit] decides how it shrinks.
class AmountWithUnit extends StatelessWidget {
  const AmountWithUnit({
    super.key,
    required this.amount,
    required this.unit,
    this.amountStyle,
    this.unitStyle,
    this.spacing = 4,
    this.unitFirst = false,
    this.alignBaselines = true,
    this.fit = AmountFit.scaleDown,
    this.alignment = Alignment.center,
    this.typeScale = defaultTypeScale,
  });

  final String amount;
  final String unit;
  final TextStyle? amountStyle;
  final TextStyle? unitStyle;
  final double spacing;
  final bool unitFirst;
  final bool alignBaselines;
  final AmountFit fit;

  /// Where the line sits in a parent wider than it.
  final AlignmentGeometry alignment;

  /// Font sizes from largest to smallest, for [AmountFit.typeScale] and for
  /// the default [unitStyle].
  final List<double> typeScale;

  /// The design system's type scale (display and text sizes).
  static const List<double> defaultTypeScale = [40, 32, 24, 20, 16, 14, 12];

  static const _heightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  /// [size] moved [steps] down [scale]. A size between two steps counts the
  /// step below it as the first one down.
  static double stepDown(double size, int steps, List<double> scale) {
    if (steps <= 0 || scale.isEmpty) return size;

    final index = scale.indexWhere((step) => step <= size);
    if (index < 0) return scale.last;

    final target = index + steps - (scale[index] == size ? 0 : 1);
    return scale[target.clamp(0, scale.length - 1)];
  }

  ({TextStyle amount, TextStyle unit}) _styles(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(amountStyle);
    final size = base.fontSize ?? 14;

    final unit =
        unitStyle ??
        base.copyWith(
          fontSize: stepDown(size, 1, typeScale),
          fontWeight: FontWeight.w400,
          color: BitcrColors.of(context).text200,
        );

    return (amount: base, unit: base.merge(unit));
  }

  Widget _line(TextStyle amountStyle, TextStyle unitStyle) {
    Widget text(String value, TextStyle style) => Text(
      value,
      maxLines: 1,
      softWrap: false,
      textHeightBehavior: _heightBehavior,
      style: style,
    );

    final amountText = text(amount, amountStyle);
    final unitText = text(unit, unitStyle);
    final gap = SizedBox(width: spacing);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignBaselines
          ? CrossAxisAlignment.baseline
          : CrossAxisAlignment.center,
      textBaseline: TextBaseline.alphabetic,
      children: unitFirst
          ? [unitText, gap, amountText]
          : [amountText, gap, unitText],
    );
  }

  @override
  Widget build(BuildContext context) {
    final styles = _styles(context);

    return switch (fit) {
      AmountFit.none => Align(
        alignment: alignment,
        widthFactor: 1,
        heightFactor: 1,
        child: _line(styles.amount, styles.unit),
      ),
      AmountFit.scaleDown => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: _line(styles.amount, styles.unit),
      ),
      AmountFit.typeScale => LayoutBuilder(
        builder: (context, constraints) {
          final (amount, unit) = _fitToScale(
            context,
            styles.amount,
            styles.unit,
            constraints.maxWidth,
          );

          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignment,
            child: _line(amount, unit),
          );
        },
      ),
    };
  }

  /// The largest step of [typeScale] at which both texts fit [maxWidth], or
  /// the smallest step when none does.
  (TextStyle, TextStyle) _fitToScale(
    BuildContext context,
    TextStyle amountStyle,
    TextStyle unitStyle,
    double maxWidth,
  ) {
    if (!maxWidth.isFinite) return (amountStyle, unitStyle);

    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final amountSize = amountStyle.fontSize ?? 14;
    final unitSize = unitStyle.fontSize ?? 14;

    double width(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        textHeightBehavior: _heightBehavior,
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    var result = (amountStyle, unitStyle);

    for (var steps = 0; steps <= typeScale.length; steps++) {
      final amount = amountStyle.copyWith(
        fontSize: stepDown(amountSize, steps, typeScale),
      );
      final unit = unitStyle.copyWith(
        fontSize: stepDown(unitSize, steps, typeScale),
      );
      result = (amount, unit);

      if (width(this.amount, amount) + spacing + width(this.unit, unit) <=
          maxWidth) {
        break;
      }
    }

    return result;
  }
}
