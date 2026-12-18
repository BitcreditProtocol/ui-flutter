import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Key _lastKey = Key('last');

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  double bottomPadding = 0,
  double keyboard = 0,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(
      size: const Size(400, 800),
      padding: EdgeInsets.only(bottom: bottomPadding),
      viewPadding: EdgeInsets.only(bottom: bottomPadding),
      viewInsets: EdgeInsets.only(bottom: keyboard),
    ),
    child: MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(resizeToAvoidBottomInset: false, body: page),
    ),
  ),
);

Future<double> _gapBelowLast(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  await tester.drag(scrollable, const Offset(0, -5000));
  await tester.pumpAndSettle();

  return tester.getRect(scrollable).bottom -
      tester.getRect(find.byKey(_lastKey)).bottom;
}

List<Widget> _tall() => [
  for (var i = 0; i < 30; i++) SizedBox(height: 60, child: Text('row $i')),
  const SizedBox(key: _lastKey, height: 10),
];

void main() {
  testWidgets('the end of the content clears the home indicator', (
    tester,
  ) async {
    await _pump(tester, ScrollablePage(children: _tall()), bottomPadding: 34);

    expect(await _gapBelowLast(tester), closeTo(34, 0.01));
  });

  testWidgets('keeps a minimum gap where there is no home indicator', (
    tester,
  ) async {
    await _pump(tester, ScrollablePage(children: _tall()));

    expect(
      await _gapBelowLast(tester),
      closeTo(ScrollablePage.defaultMinBottomInset, 0.01),
    );
  });

  testWidgets('leaves the bottom alone when something else clears it', (
    tester,
  ) async {
    await _pump(
      tester,
      ScrollablePage(addSafeAreaBottomInset: false, children: _tall()),
      bottomPadding: 34,
    );

    expect(await _gapBelowLast(tester), closeTo(0, 0.01));
  });

  testWidgets('wraps the content in a scroll hint', (tester) async {
    await _pump(tester, ScrollablePage(children: _tall()));

    expect(find.byType(ScrollHint), findsOneWidget);
  });

  testWidgets('can drop the hint while the keyboard is up', (tester) async {
    await _pump(
      tester,
      ScrollablePage(hideScrollHintWithKeyboard: true, children: _tall()),
      keyboard: 300,
    );
    expect(find.byType(ScrollHint), findsNothing);

    await _pump(tester, ScrollablePage(children: _tall()), keyboard: 300);
    expect(find.byType(ScrollHint), findsOneWidget);
  });

  testWidgets('pulls to refresh, even when the content fits', (tester) async {
    var refreshed = 0;

    await _pump(
      tester,
      ScrollablePage(
        onRefresh: () async => refreshed++,
        children: const [Text('short')],
      ),
    );

    await tester.fling(find.text('short'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(refreshed, 1);
  });

  group('empty state', () {
    Widget emptyState() => const EmptyState(
      illustration: SizedBox(key: Key('illustration')),
      title: 'Nothing yet',
      subtitle: 'It will show up here.',
    );

    testWidgets('replaces the children and hangs at the anchor height', (
      tester,
    ) async {
      await _pump(
        tester,
        ScrollablePage(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          emptyState: emptyState(),
          children: const [Text('a row')],
        ),
      );

      expect(find.text('a row'), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('illustration'))).dy,
        closeTo(EmptyState.defaultIllustrationTop, 0.01),
      );
    });

    testWidgets('an anchor higher up the tree wins', (tester) async {
      const header = 100.0;

      await _pump(
        tester,
        LayoutBuilder(
          builder: (context, constraints) => EmptyStateAnchor(
            bodyHeight: constraints.maxHeight,
            child: Column(
              children: [
                const SizedBox(height: header),
                Expanded(child: ScrollablePage(emptyState: emptyState())),
              ],
            ),
          ),
        ),
      );

      // Measured from the top of the body, above the header, and not moved
      // by the page's own bottom inset.
      expect(
        tester.getTopLeft(find.byKey(const Key('illustration'))).dy,
        closeTo(EmptyState.defaultIllustrationTop, 0.01),
      );
    });

    testWidgets('stays pullable', (tester) async {
      var refreshed = 0;

      await _pump(
        tester,
        ScrollablePage(
          onRefresh: () async => refreshed++,
          emptyState: emptyState(),
        ),
      );

      await tester.fling(find.text('Nothing yet'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();

      expect(refreshed, 1);
    });
  });
}
