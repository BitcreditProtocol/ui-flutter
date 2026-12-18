import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app.dart';

const _content = Key('content');

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(BitcrCard),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

void main() {
  testWidgets('has a divider50 hairline by default', (tester) async {
    await pumpInApp(
      tester,
      const BitcrCard(child: SizedBox(key: _content, width: 100, height: 40)),
    );

    final border = _decoration(tester).border! as Border;

    expect(border.top.color, BitcrColors.light.divider50);
    expect(border.top.width, 1);
    expect(tester.getSize(find.byType(BitcrCard)), const Size(102, 42));
  });

  testWidgets('without a border it adds nothing around the padding', (
    tester,
  ) async {
    // The wallet's InfoCard: elevation200 fill, radius md, 16 across, no
    // border. It has to come out the same size as before.
    await pumpInApp(
      tester,
      const BitcrCard(
        border: false,
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(key: _content, width: 100, height: 40),
      ),
    );

    final decoration = _decoration(tester);

    expect(decoration.border, isNull);
    expect(decoration.color, BitcrColors.light.elevation200);
    expect(decoration.borderRadius, BorderRadius.circular(BitcrRadius.md));
    expect(tester.getSize(find.byType(BitcrCard)), const Size(132, 40));
    expect(
      tester.getTopLeft(find.byKey(_content)) -
          tester.getTopLeft(find.byType(BitcrCard)),
      const Offset(16, 0),
    );
  });

  testWidgets('a border colour is ignored without a border', (tester) async {
    await pumpInApp(
      tester,
      const BitcrCard(
        border: false,
        borderColor: Colors.red,
        child: SizedBox(width: 100, height: 40),
      ),
    );

    expect(_decoration(tester).border, isNull);
  });
}
