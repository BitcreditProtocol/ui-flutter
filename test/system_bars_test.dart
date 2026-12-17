import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const double _navBar = 48;
const double _keyboard = 300;

Future<({double bar, double obstruction})> _read(
  WidgetTester tester,
  MediaQueryData data,
) async {
  late double bar;
  late double obstruction;

  await tester.pumpWidget(
    MediaQuery(
      data: data,
      child: Builder(
        builder: (context) {
          bar = visibleBottomBarInset(context);
          obstruction = bottomObstruction(context);
          return const SizedBox();
        },
      ),
    ),
  );

  expect(visibleBottomBarInsetOf(data), bar);
  expect(bottomObstructionOf(data), obstruction);

  return (bar: bar, obstruction: obstruction);
}

void main() {
  testWidgets('the bar shows in full while nothing covers it', (tester) async {
    final read = await _read(
      tester,
      const MediaQueryData(viewPadding: EdgeInsets.only(bottom: _navBar)),
    );

    expect(read.bar, _navBar);
    expect(read.obstruction, _navBar);
  });

  testWidgets('the keyboard hides the bar, so none of it is left to clear', (
    tester,
  ) async {
    final read = await _read(
      tester,
      const MediaQueryData(
        viewPadding: EdgeInsets.only(bottom: _navBar),
        viewInsets: EdgeInsets.only(bottom: _keyboard),
      ),
    );

    expect(read.bar, 0);
    expect(read.obstruction, _keyboard);
  });

  testWidgets(
    'ignores a padding that disagrees with the insets (Galaxy A53/A55)',
    (tester) async {
      // Those phones report a bottom padding of zero while the bar is up; the
      // helper never reads padding, so the bar is still cleared.
      final read = await _read(
        tester,
        const MediaQueryData(viewPadding: EdgeInsets.only(bottom: _navBar)),
      );

      expect(read.bar, _navBar);
    },
  );

  testWidgets('a keyboard shorter than the bar leaves the rest of the bar', (
    tester,
  ) async {
    // Mid-animation, the keyboard has only covered part of the bar.
    final read = await _read(
      tester,
      const MediaQueryData(
        viewPadding: EdgeInsets.only(bottom: _navBar),
        viewInsets: EdgeInsets.only(bottom: 20),
      ),
    );

    expect(read.bar, _navBar - 20);
    // The same as the max of the two that BottomDrawer used to compute.
    expect(read.obstruction, _navBar);
  });
}
