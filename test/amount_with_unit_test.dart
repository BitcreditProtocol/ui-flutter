import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _amountStyle = TextStyle(fontSize: 40, height: 1.2);
const _unitStyle = TextStyle(fontSize: 20, height: 1.2);

Future<void> _pump(WidgetTester tester, Widget child, {double width = 400}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );

double _fontSize(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.fontSize!;

void main() {
  group('stepDown', () {
    const scale = AmountWithUnit.defaultTypeScale;

    test('moves along the scale', () {
      expect(AmountWithUnit.stepDown(40, 1, scale), 32);
      expect(AmountWithUnit.stepDown(40, 2, scale), 24);
      expect(AmountWithUnit.stepDown(16, 0, scale), 16);
    });

    test('a size between steps takes the step below it first', () {
      expect(AmountWithUnit.stepDown(18, 1, scale), 16);
      expect(AmountWithUnit.stepDown(18, 0, scale), 18);
    });

    test('stops at the smallest step', () {
      expect(AmountWithUnit.stepDown(14, 9, scale), 12);
      expect(AmountWithUnit.stepDown(8, 1, scale), 12);
    });
  });

  testWidgets('aligns amount and unit on one baseline', (tester) async {
    await _pump(
      tester,
      const AmountWithUnit(
        amount: '1,250',
        unit: 'sat',
        amountStyle: _amountStyle,
        unitStyle: _unitStyle,
      ),
    );

    // A paragraph's baseline is only readable during layout, so measure the
    // same text on its own and add it to where the paragraph landed.
    double baseline(String text) {
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      final painter = TextPainter(
        text: paragraph.text,
        textDirection: TextDirection.ltr,
        textHeightBehavior: paragraph.textHeightBehavior,
      )..layout();
      addTearDown(painter.dispose);

      return paragraph.localToGlobal(Offset.zero).dy +
          painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    }

    expect(baseline('sat'), closeTo(baseline('1,250'), 0.01));
  });

  testWidgets('can centre them instead', (tester) async {
    await _pump(
      tester,
      const AmountWithUnit(
        amount: '1,250',
        unit: 'sat',
        amountStyle: _amountStyle,
        unitStyle: _unitStyle,
        alignBaselines: false,
      ),
    );

    expect(
      tester.getCenter(find.text('sat')).dy,
      closeTo(tester.getCenter(find.text('1,250')).dy, 0.01),
    );
  });

  testWidgets('puts the unit first when asked', (tester) async {
    await _pump(
      tester,
      const AmountWithUnit(amount: '12.00', unit: '€', unitFirst: true),
    );

    expect(
      tester.getCenter(find.text('€')).dx,
      lessThan(tester.getCenter(find.text('12.00')).dx),
    );
  });

  testWidgets('derives the unit style one step down the type scale', (
    tester,
  ) async {
    await _pump(
      tester,
      const AmountWithUnit(
        amount: '1,250',
        unit: 'sat',
        amountStyle: _amountStyle,
      ),
    );

    expect(_fontSize(tester, 'sat'), 32);
  });

  group('too wide for its parent', () {
    const amount = '1,234,567,890';

    testWidgets('scaleDown shrinks the line to the width', (tester) async {
      await _pump(
        tester,
        const AmountWithUnit(
          amount: amount,
          unit: 'sat',
          amountStyle: _amountStyle,
          unitStyle: _unitStyle,
        ),
        width: 120,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AmountWithUnit)).width, 120);
      expect(
        tester.getRect(find.text('sat')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(AmountWithUnit)).right),
      );
      // Still drawn at the requested size, then scaled as a picture.
      expect(_fontSize(tester, amount), 40);
    });

    testWidgets('typeScale lands on a smaller size of the scale', (
      tester,
    ) async {
      await _pump(
        tester,
        const AmountWithUnit(
          amount: amount,
          unit: 'sat',
          amountStyle: _amountStyle,
          unitStyle: _unitStyle,
          fit: AmountFit.typeScale,
        ),
        width: 220,
      );

      final size = _fontSize(tester, amount);
      expect(size, lessThan(40));
      expect(AmountWithUnit.defaultTypeScale, contains(size));
      // Both texts step down together.
      expect(_fontSize(tester, 'sat'), lessThan(20));
      expect(
        tester.getRect(find.text('sat')).right,
        lessThanOrEqualTo(tester.getRect(find.byType(AmountWithUnit)).right),
      );
    });

    testWidgets('typeScale keeps the size when it fits', (tester) async {
      await _pump(
        tester,
        const AmountWithUnit(
          amount: '12',
          unit: 'sat',
          amountStyle: _amountStyle,
          unitStyle: _unitStyle,
          fit: AmountFit.typeScale,
        ),
      );

      expect(_fontSize(tester, '12'), 40);
      expect(_fontSize(tester, 'sat'), 20);
    });
  });
}
