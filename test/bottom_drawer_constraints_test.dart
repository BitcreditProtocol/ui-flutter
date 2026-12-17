// showBottomDrawer spans the full width on a phone, but a desktop window with
// a sheet as wide as the screen looks broken. The dashboard capped its own
// drawers at 480px wide and 85% high at 13 call sites; that is now the
// default from BitcrBreakpoints.md up. Below it the default must stay full
// width, or every wallet drawer would shrink to material's 640px cap.

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _content = Key('drawer-content');

Future<Rect> _open(
  WidgetTester tester, {
  BoxConstraints? constraints,
  Size screen = const Size(1400, 900),
  ThemeData? theme,
  double contentHeight = 100,
}) async {
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showBottomDrawer<void>(
                context,
                constraints: constraints,
                builder: (_) => SingleChildScrollView(
                  child: SizedBox(
                    key: _content,
                    width: double.infinity,
                    height: contentHeight,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  return tester.getRect(find.byKey(_content));
}

Future<double> _openWidth(
  WidgetTester tester, {
  BoxConstraints? constraints,
  Size screen = const Size(1400, 900),
  ThemeData? theme,
}) async => (await _open(
  tester,
  constraints: constraints,
  screen: screen,
  theme: theme,
)).width;

void main() {
  testWidgets('spans the full width of a phone', (tester) async {
    expect(await _openWidth(tester, screen: const Size(390, 844)), 390);
  });

  testWidgets('on a wide screen it is 480 wide and centred', (tester) async {
    final sheet = await _open(tester);

    expect(sheet.width, bottomDrawerWideMaxWidth);
    expect(sheet.center.dx, 700);
  });

  testWidgets('on a wide screen it stops at 85% of the height', (tester) async {
    final sheet = await _open(tester, contentHeight: 2000);

    expect(sheet.top, closeTo(900 * (1 - bottomDrawerWideMaxHeightFactor), 1));
  });

  testWidgets('honours a max width', (tester) async {
    expect(
      await _openWidth(
        tester,
        constraints: const BoxConstraints(maxWidth: 320),
      ),
      320,
    );
  });

  testWidgets('explicit constraints win over the wide default', (tester) async {
    expect(
      await _openWidth(
        tester,
        constraints: const BoxConstraints(maxWidth: double.infinity),
      ),
      1400,
    );
  });

  testWidgets('a sheet theme wins over the wide default', (tester) async {
    expect(
      await _openWidth(
        tester,
        theme: ThemeData(
          bottomSheetTheme: const BottomSheetThemeData(
            constraints: BoxConstraints(maxWidth: 600),
          ),
        ),
      ),
      600,
    );
  });
}
