import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

Widget _rows(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    InfoRow(label: 'Amount', value: Text('12 500 sat')),
    const Separator(),
    InfoRow(label: 'Fee', value: Text('21 sat')),
  ],
);

@widgetbook.UseCase(name: 'Default', type: BitcrCard)
Widget bitcrCardDefault(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: BitcrCard(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: _rows(context),
  ),
);

/// No hairline, and no extra pixel around the padding: the wallet's payment
/// detail card.
@widgetbook.UseCase(name: 'Borderless', type: BitcrCard)
Widget bitcrCardBorderless(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: BitcrCard(
    border: false,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: _rows(context),
  ),
);

@widgetbook.UseCase(name: 'Playground', type: BitcrCard)
Widget bitcrCardPlayground(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: BitcrCard(
    border: context.knobs.boolean(label: 'Border', initialValue: true),
    radius: context.knobs.double.slider(
      label: 'Radius',
      initialValue: BitcrRadius.md,
      min: 0,
      max: 24,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: _rows(context),
  ),
);
