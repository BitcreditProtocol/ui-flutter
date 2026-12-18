import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The details card this exists for: label–value rows whose dates go to two
/// lines together. Narrow the card until one of them no longer fits and watch
/// both split.
@widgetbook.UseCase(name: 'Details card group', type: DateTimeTextGroup)
Widget dateTimeTextGroup(BuildContext context) {
  final colors = BitcrColors.of(context);
  final width = context.knobs.double.slider(
    label: 'Card width',
    initialValue: 360,
    min: 200,
    max: 420,
  );
  final valueStyle = context.bitcrText.textSmMedium(color: colors.text300);

  Widget row(String label, Widget value) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: context.bitcrText.textSmRegular(color: colors.text200),
        ),
      ),
      Flexible(child: value),
    ],
  );

  return Center(
    child: Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: colors.divider75),
        borderRadius: BorderRadius.circular(BitcrRadius.lg),
      ),
      child: DateTimeTextGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            row(
              'Requested',
              DateTimeText(
                date: '3 Jan 2026',
                time: '09:12',
                style: valueStyle,
              ),
            ),
            row(
              'Paid',
              DateTimeText(
                date: '12 September 2026',
                time: '14:30',
                style: valueStyle,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Formatting a DateTime in the app's locale: switch the catalog's locale to
/// see the date and time patterns follow it.
@widgetbook.UseCase(name: 'From a DateTime', type: DateTimeText)
Widget dateTimeTextFromDateTime(BuildContext context) {
  final width = context.knobs.double.slider(
    label: 'Width',
    initialValue: 300,
    min: 60,
    max: 400,
  );

  return Center(
    child: SizedBox(
      width: width,
      child: DateTimeText.dateTime(
        DateTime(2026, 9, 12, 14, 30),
        crossAxisAlignment: CrossAxisAlignment.center,
        style: context.bitcrText.textMdMedium(
          color: BitcrColors.of(context).text300,
        ),
      ),
    ),
  );
}
