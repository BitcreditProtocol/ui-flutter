import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: BitcrTheme.light,
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, child: child),
      ),
    ),
  ),
);

void main() {
  group('ListSectionHeader', () {
    testWidgets('sm: a 14px title 8px over the hairline', (tester) async {
      await _pump(tester, const ListSectionHeader(title: 'A'));

      final title = tester.widget<Text>(find.text('A'));

      expect(title.style!.fontSize, 14);
      expect(tester.getSize(find.byType(ListSectionHeader)).height, 20 + 8 + 1);
    });

    testWidgets('md matches the wallet payment section: 16px, 12px gap', (
      tester,
    ) async {
      await _pump(
        tester,
        const ListSectionHeader(title: 'Today', size: ListSectionHeaderSize.md),
      );

      final title = tester.widget<Text>(find.text('Today'));

      expect(title.style!.fontSize, 16);
      expect(title.style!.fontWeight, FontWeight.w500);
      expect(
        tester.getSize(find.byType(ListSectionHeader)).height,
        24 + 12 + 1,
      );
    });

    testWidgets('without a divider it is only the title', (tester) async {
      await _pump(
        tester,
        const ListSectionHeader(
          title: 'Keys',
          size: ListSectionHeaderSize.md,
          divider: false,
        ),
      );

      expect(tester.getSize(find.byType(ListSectionHeader)).height, 24);
    });

    testWidgets('is a heading for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const ListSectionHeader(title: 'A'));

      expect(
        tester.getSemantics(find.text('A')),
        matchesSemantics(label: 'A', isHeader: true),
      );
      handle.dispose();
    });
  });

  group('ListRow', () {
    testWidgets('styles plain text and stacks the subtitle under it', (
      tester,
    ) async {
      await _pump(
        tester,
        const ListRow(
          title: Text('Quote 42'),
          subtitle: Text('2 hours ago'),
          trailing: Text('12 sat'),
        ),
      );

      final title = DefaultTextStyle.of(tester.element(find.text('Quote 42')))
          .style;
      final subtitle = DefaultTextStyle.of(
        tester.element(find.text('2 hours ago')),
      ).style;

      expect(title.fontSize, 16);
      expect(subtitle.fontSize, 12);
      expect(subtitle.color, BitcrColors.light.text200);
      expect(
        tester.getTopLeft(find.text('2 hours ago')).dy,
        tester.getBottomLeft(find.text('Quote 42')).dy,
      );
      expect(tester.getTopRight(find.text('12 sat')).dx, 400);
    });

    testWidgets('is 10 + 24 + 18 + 10 tall with its hairline inside', (
      tester,
    ) async {
      await _pump(
        tester,
        const ListRow(title: Text('Quote'), subtitle: Text('sub')),
      );

      expect(tester.getSize(find.byType(ListRow)).height, 62);
    });

    testWidgets('a tap anywhere on the row calls onTap', (tester) async {
      var taps = 0;

      await _pump(
        tester,
        ListRow(
          title: const Text('Quote'),
          leading: const Icon(LucideIcons300.fileText),
          onTap: () => taps++,
        ),
      );

      await tester.tapAt(
        tester.getTopRight(find.byType(ListRow)) + const Offset(-4, 4),
      );

      expect(taps, 1);
      expect(
        tester.getTopLeft(find.text('Quote')).dx,
        tester.getTopRight(find.byType(Icon)).dx + 12,
      );
    });
  });

  group('skeleton presets', () {
    testWidgets('SkeletonListRows are as tall as the rows they stand for', (
      tester,
    ) async {
      await _pump(tester, const SkeletonListRows(count: 3));

      final rows = tester.getSize(find.byType(SkeletonListRows)).height;

      // One hairline above, then three rows of 10 + 24 + 18 + 10.
      expect(rows, 1 + 3 * 62);
    });

    testWidgets('SkeletonText holds a line of the given height', (
      tester,
    ) async {
      await _pump(tester, const SkeletonText(lineHeight: 20, width: 96));

      expect(tester.getSize(find.byType(SkeletonText)).height, 20);
      expect(tester.getSize(find.byType(Skeleton)), const Size(96, 12));
    });

    testWidgets('SkeletonLabeledRows lines the values up in a column', (
      tester,
    ) async {
      await _pump(tester, const SkeletonLabeledRows(count: 2, labelWidth: 150));

      final values = find.byWidgetPredicate(
        (widget) => widget is SkeletonText && widget.width == 200,
      );

      expect(values, findsNWidgets(2));
      expect(tester.getTopLeft(values.first).dx, 150);
      expect(tester.getTopLeft(values.last).dx, 150);
    });
  });
}
