import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ScrollController> _pump(WidgetTester tester, {int lines = 60}) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(
        body: ScrollHint(
          semanticLabel: 'Scroll to the end',
          child: ListView(
            controller: controller,
            children: [for (var i = 0; i < lines; i++) Text('line $i')],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(ScrollHint.duration);

  return controller;
}

double _arrowOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byIcon(LucideIcons.chevronDown),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    )
    .opacity;

void main() {
  // a page that only scrolls while it is short (the shared-QR screen) swaps
  // its scroll view for a plain column once it fits; that sends no notice,
  // so the hint used to stay over the content with nothing to scroll
  testWidgets('the hint goes once its scroll view is gone', (tester) async {
    final isShort = ValueNotifier(true);
    addTearDown(isShort.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: ScrollHint(
            child: ValueListenableBuilder(
              valueListenable: isShort,
              builder: (context, short, _) => short
                  ? ListView(
                      children: [for (var i = 0; i < 60; i++) Text('line $i')],
                    )
                  : const Column(children: [Text('fits')]),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(ScrollHint.duration);
    expect(_arrowOpacity(tester), 1);

    isShort.value = false;
    await tester.pump();
    await tester.pump();
    await tester.pump(ScrollHint.duration);

    expect(_arrowOpacity(tester), 0);
  });

  testWidgets('content that shrinks to fit drops the hint at once', (
    tester,
  ) async {
    final lines = ValueNotifier(60);
    addTearDown(lines.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: ScrollHint(
            child: SizedBox.expand(
              child: SingleChildScrollView(
                child: ValueListenableBuilder(
                  valueListenable: lines,
                  builder: (context, count, _) => Column(
                    children: [for (var i = 0; i < count; i++) Text('line $i')],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 3; i++) {
      await tester.pump(ScrollHint.duration);
    }

    List<double> painted() => [
      for (final opacity in tester.renderObjectList<RenderAnimatedOpacity>(
        find.descendant(
          of: find.byType(ScrollHint),
          matching: find.byType(AnimatedOpacity),
        ),
      ))
        opacity.opacity.value,
    ];

    expect(painted().skip(1), everyElement(1));

    lines.value = 2;
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));

    // a fade-out over the shrunken page flashed the band and the arrow
    expect(painted(), everyElement(0));
  });

  // eBill tab pages are built fresh on every switch; the hint only learnt
  // about the overflow from the scroll notice after the first frame, so it
  // came on one frame late and the page's bottom flickered (E-Bill-frontend#2647)
  group('the first frame', () {
    Future<void> pumpOnce(WidgetTester tester, int lines) => tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: ScrollHint(
            child: ListView(
              children: [for (var i = 0; i < lines; i++) Text('line $i')],
            ),
          ),
        ),
      ),
    );

    testWidgets('already shows the hint over content that overflows', (
      tester,
    ) async {
      await pumpOnce(tester, 60);

      expect(_arrowOpacity(tester), 1);
    });

    testWidgets('shows no hint over content that fits', (tester) async {
      await pumpOnce(tester, 2);

      expect(_arrowOpacity(tester), 0);
    });
  });

  testWidgets('the arrow shows while there is more below', (tester) async {
    await _pump(tester);

    expect(_arrowOpacity(tester), 1);
  });

  testWidgets('content that fits shows no arrow', (tester) async {
    await _pump(tester, lines: 2);

    expect(_arrowOpacity(tester), 0);
  });

  testWidgets('the arrow scrolls to the end and then goes', (tester) async {
    final controller = await _pump(tester);

    await tester.tap(find.byIcon(LucideIcons.chevronDown));
    await tester.pumpAndSettle();

    expect(controller.offset, controller.position.maxScrollExtent);
    expect(_arrowOpacity(tester), 0);
  });

  testWidgets('the band under the fade covers the full width', (tester) async {
    await _pump(tester);

    final band = tester.getSize(
      find
          .descendant(
            of: find.byType(ScrollHint),
            matching: find.byType(ColoredBox),
          )
          .last,
    );

    expect(band.width, tester.getSize(find.byType(ScrollHint)).width);
    expect(band.height, greaterThan(0));
  });

  testWidgets('a fixed button below the scroll view stays clear', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: ScrollHint(
            bottom: 20,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [for (var i = 0; i < 60; i++) Text('line $i')],
                  ),
                ),
                const SizedBox(key: Key('button'), height: 60),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(ScrollHint.duration);

    final button = tester.getRect(find.byKey(const Key('button')));
    final arrow = tester.getRect(find.byIcon(LucideIcons.chevronDown));
    final band = tester.getRect(
      find
          .descendant(
            of: find.byType(ScrollHint),
            matching: find.byType(ColoredBox),
          )
          .last,
    );

    expect(arrow.bottom, lessThanOrEqualTo(button.top));
    expect(band.bottom, lessThanOrEqualTo(button.top));
  });

  testWidgets('a swapped scroll view is followed, not read when gone', (
    tester,
  ) async {
    Widget page(String key) => MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(
        body: ScrollHint(
          child: ListView(
            key: Key(key),
            children: [for (var i = 0; i < 60; i++) Text('$key $i')],
          ),
        ),
      ),
    );

    await tester.pumpWidget(page('loading'));
    await tester.pumpWidget(page('content'));
    await tester.pump();
    await tester.pump(ScrollHint.duration);

    expect(tester.takeException(), isNull);
    expect(_arrowOpacity(tester), 1);
  });
}
