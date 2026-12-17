import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The figure on a payment result screen: a large amount, the unit in a
/// smaller type on the same baseline.
@widgetbook.UseCase(name: 'Payment amount', type: AmountWithUnit)
Widget amountWithUnitPayment(BuildContext context) {
  final colors = BitcrColors.of(context);

  return Center(
    child: AmountWithUnit(
      amount: '1,250',
      unit: 'sat',
      amountStyle: context.bitcrText.displayMdRegular(color: colors.text300),
      unitStyle: context.bitcrText.textLgMedium(color: colors.text200),
    ),
  );
}

/// A currency written before the number, and the unit style left to the
/// default: one step down the type scale.
@widgetbook.UseCase(name: 'Unit first, derived style', type: AmountWithUnit)
Widget amountWithUnitUnitFirst(BuildContext context) => Center(
  child: AmountWithUnit(
    amount: '12.00',
    unit: '€',
    unitFirst: true,
    amountStyle: context.bitcrText.displayXsMedium(
      color: BitcrColors.of(context).text300,
    ),
  ),
);

/// The two ways to shrink, side by side in the same narrow box. Drag the width
/// down: scaleDown shrinks smoothly, typeScale jumps between sizes of the
/// scale.
@widgetbook.UseCase(name: 'Fitting a narrow width', type: AmountWithUnit)
Widget amountWithUnitFit(BuildContext context) {
  final colors = BitcrColors.of(context);
  final width = context.knobs.double.slider(
    label: 'Width',
    initialValue: 220,
    min: 80,
    max: 400,
  );
  final amount = context.knobs.string(
    label: 'Amount',
    initialValue: '1,234,567,890',
  );

  Widget boxed(String label, AmountFit fit) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      Text(
        label,
        style: context.bitcrText.textXsRegular(color: colors.text200),
      ),
      DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: colors.divider75)),
        child: SizedBox(
          width: width,
          child: AmountWithUnit(
            amount: amount,
            unit: 'sat',
            fit: fit,
            amountStyle: context.bitcrText.displayMdRegular(
              color: colors.text300,
            ),
          ),
        ),
      ),
    ],
  );

  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 32,
      children: [
        boxed('scaleDown', AmountFit.scaleDown),
        boxed('typeScale', AmountFit.typeScale),
      ],
    ),
  );
}

@widgetbook.UseCase(name: 'Playground', type: AmountWithUnit)
Widget amountWithUnitPlayground(BuildContext context) {
  final colors = BitcrColors.of(context);

  return Center(
    child: AmountWithUnit(
      amount: context.knobs.string(label: 'Amount', initialValue: '1,250'),
      unit: context.knobs.string(label: 'Unit', initialValue: 'sat'),
      unitFirst: context.knobs.boolean(label: 'Unit first'),
      alignBaselines: context.knobs.boolean(
        label: 'Align baselines',
        initialValue: true,
      ),
      amountStyle: context.bitcrText.displayMdRegular(color: colors.text300),
    ),
  );
}
