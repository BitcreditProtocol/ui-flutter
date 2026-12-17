import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: BitcrTheme.light,
    home: Scaffold(
      body: Align(alignment: Alignment.bottomCenter, child: child),
    ),
  ),
);

void main() {
  group('FilterSheet', () {
    testWidgets('title, close, sections and a pinned action bar', (
      tester,
    ) async {
      var closed = 0;

      await _pump(
        tester,
        FilterSheet(
          title: 'Filters',
          closeSemanticLabel: 'Close',
          onClose: () => closed++,
          sections: [
            for (var i = 0; i < 20; i++)
              SizedBox(height: 80, child: Text('section $i')),
          ],
          actions: FilterActionBar(
            resetLabel: 'Reset',
            onReset: () {},
            applyLabel: 'Apply',
            onApply: () {},
          ),
        ),
      );

      expect(find.text('Filters'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, 1);

      // Many sections scroll; the bar stays on screen below them.
      final screen = tester.getRect(find.byType(Scaffold));
      expect(
        tester.getRect(find.text('Apply')).bottom,
        lessThanOrEqualTo(screen.bottom),
      );
      double barTop() => tester.getRect(find.byType(FilterActionBar)).top;
      expect(
        tester.getRect(find.text('section 19')).top,
        greaterThan(barTop()),
      );

      await tester.drag(find.text('section 3'), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('section 19')).bottom,
        lessThanOrEqualTo(barTop()),
      );
    });
  });

  group('FilterActionBar', () {
    testWidgets('fires its callbacks', (tester) async {
      var reset = 0;
      var applied = 0;

      await _pump(
        tester,
        FilterActionBar(
          resetLabel: 'Reset',
          onReset: () => reset++,
          applyLabel: 'Apply',
          onApply: () => applied++,
        ),
      );

      await tester.tap(find.text('Reset'));
      await tester.tap(find.text('Apply'));
      expect((reset, applied), (1, 1));
    });

    testWidgets('disables a button with nothing to do', (tester) async {
      var reset = 0;
      var applied = 0;

      await _pump(
        tester,
        FilterActionBar(
          resetLabel: 'Reset',
          onReset: () => reset++,
          canReset: false,
          applyLabel: 'Apply',
          onApply: () => applied++,
          canApply: false,
        ),
      );

      await tester.tap(find.text('Reset'));
      await tester.tap(find.text('Apply'));
      expect((reset, applied), (0, 0));
    });

    testWidgets('can hide an unavailable reset; apply takes the width', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: FilterActionBar(
            resetLabel: 'Reset',
            onReset: () {},
            canReset: false,
            hideResetWhenUnavailable: true,
            applyLabel: 'Apply',
            onApply: () {},
          ),
        ),
      );

      expect(find.text('Reset'), findsNothing);
      expect(
        tester.getSize(find.widgetWithText(Button, 'Apply')).width,
        400 - FilterActionBar.defaultPadding.horizontal,
      );
    });

    testWidgets('reset alone, for a sheet that applies as you tap', (
      tester,
    ) async {
      await _pump(tester, FilterActionBar(resetLabel: 'Reset', onReset: () {}));

      expect(find.text('Reset'), findsOneWidget);
      expect(find.byType(Button), findsOneWidget);
    });
  });

  group('options', () {
    testWidgets('a radio option reports its state and its tap', (tester) async {
      var taps = 0;

      await _pump(
        tester,
        FilterRadioOption(
          label: 'Newest first',
          subtitle: 'By date',
          selected: true,
          onTap: () => taps++,
        ),
      );

      expect(find.text('By date'), findsOneWidget);
      expect(tester.widget<AppRadio>(find.byType(AppRadio)).selected, isTrue);
      expect(
        tester.getSemantics(find.byType(FilterRadioOption)),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.text('Newest first'));
      expect(taps, 1);
    });

    testWidgets('a checkbox option', (tester) async {
      var taps = 0;

      await _pump(
        tester,
        FilterCheckboxOption(
          label: 'Paid',
          selected: false,
          onTap: () => taps++,
        ),
      );

      expect(
        tester.widget<AppCheckbox>(find.byType(AppCheckbox)).value,
        isFalse,
      );
      await tester.tap(find.text('Paid'));
      expect(taps, 1);
    });

    testWidgets('an option row shows its current choice', (tester) async {
      var taps = 0;

      await _pump(
        tester,
        FilterOptionRow(label: 'Status', subtitle: 'Paid', onTap: () => taps++),
      );

      expect(find.text('Paid'), findsOneWidget);
      await tester.tap(find.text('Status'));
      expect(taps, 1);
    });

    testWidgets('a page header goes back', (tester) async {
      var back = 0;

      await _pump(
        tester,
        FilterPageHeader(
          title: 'Sort',
          backSemanticLabel: 'Back',
          onBack: () => back++,
        ),
      );

      await tester.tap(find.byTooltip('Back'));
      expect(back, 1);
    });
  });

  group('FilterChipSection', () {
    List<Widget> chips(int count) => [
      for (var i = 0; i < count; i++)
        FilterChipButton(label: 'chip $i', selected: false, onTap: () {}),
    ];

    testWidgets('one row of equal chips by default', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: FilterChipSection(title: 'Status', chips: chips(3)),
        ),
      );

      final first = tester.getRect(find.byType(FilterChipButton).at(0));
      final last = tester.getRect(find.byType(FilterChipButton).at(2));
      expect(first.top, last.top);
      expect(first.width, closeTo(last.width, 0.01));
    });

    testWidgets('a grid with columns, a short last row keeping its width', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 400,
          child: FilterChipSection(
            title: 'Status',
            columns: 2,
            chips: chips(3),
            footer: FilterChipButton(
              label: 'Custom range',
              selected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      final a = tester.getRect(find.text('chip 0'));
      final c = tester.getRect(find.byType(FilterChipButton).at(2));
      expect(c.top, greaterThan(a.bottom));
      expect(
        c.width,
        closeTo(
          tester.getRect(find.byType(FilterChipButton).at(0)).width,
          0.01,
        ),
      );
      expect(find.text('Custom range'), findsOneWidget);
    });
  });

  group('FilterChipRow', () {
    testWidgets('selects one option and can draw a marker', (tester) async {
      String? picked;

      await tester.pumpWidget(
        MaterialApp(
          theme: BitcrTheme.light,
          home: Scaffold(
            body: FilterChipRow<String>(
              label: 'Range',
              options: const [
                FilterChipOption(value: '7d', label: '7 days'),
                FilterChipOption(value: '30d', label: '30 days'),
              ],
              selected: '30d',
              onSelected: (value) => picked = value,
              markerFor: (value) => Text('[$value]'),
            ),
          ),
        ),
      );

      expect(find.text('Range'), findsOneWidget);
      expect(find.text('[30d]'), findsOneWidget);
      expect(find.text('[7d]'), findsNothing);

      await tester.tap(find.text('7 days'));
      expect(picked, '7d');
    });

    testWidgets('wraps onto more lines when asked', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BitcrTheme.light,
          home: Scaffold(
            body: SizedBox(
              width: 200,
              child: FilterChipRow<int>(
                wraps: true,
                options: [
                  for (var i = 0; i < 6; i++)
                    FilterChipOption(value: i, label: 'option $i'),
                ],
                selected: null,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getTopLeft(find.text('option 5')).dy,
        greaterThan(tester.getTopLeft(find.text('option 0')).dy),
      );
    });
  });
}
