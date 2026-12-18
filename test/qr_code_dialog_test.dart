import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _value = 'creqA1234567890abcdef';

Future<void> _open(
  WidgetTester tester, {
  String data = _value,
  String? caption,
  bool showData = true,
}) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showQrCodeDialog(
              context,
              data: data,
              title: 'Payment request',
              caption: caption,
              closeLabel: 'Close',
              showData: showData,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  // The encode spinner never settles, so pump through the dialog's entrance
  // instead of settling.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('shows the title, caption, code and value', (tester) async {
    await _open(tester, caption: 'Scan to pay');

    expect(find.text('Payment request'), findsOneWidget);
    expect(find.text('Scan to pay'), findsOneWidget);
    expect(find.byType(QrCode), findsOneWidget);
    expect(find.byType(AnimatedQrCode), findsNothing);
    expect(
      tester
          .widget<SelectableText>(find.byType(SelectableText))
          .style!
          .fontFamily,
      BitcrFonts.mono,
    );
  });

  testWidgets('on a desktop window the code is capped by the height', (
    tester,
  ) async {
    await _open(tester);

    // 45% of a 900px-high window, narrower than the 480px content.
    expect(tester.getSize(find.byType(QrCode)).width, 405);
  });

  testWidgets('long data animates', (tester) async {
    await _open(tester, data: 'x' * (kMaxStaticQrDataLength + 1));

    expect(find.byType(AnimatedQrCode), findsOneWidget);
    expect(find.byType(QrCode), findsNothing);
  });

  testWidgets('the value can be left out', (tester) async {
    await _open(tester, showData: false);

    expect(find.byType(SelectableText), findsNothing);
  });

  testWidgets('the code shows a click cursor and enlarges on tap', (
    tester,
  ) async {
    await _open(tester);

    final cursor = tester.widget<MouseRegion>(
      find.descendant(
        of: find.byType(QrCode),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is MouseRegion &&
              widget.cursor == SystemMouseCursors.click,
        ),
      ),
    );
    expect(cursor.cursor, SystemMouseCursors.click);

    await tester.tap(find.byType(QrCode));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(QrCodeFullscreenOverlay), findsOneWidget);
  });

  testWidgets('close dismisses it', (tester) async {
    await _open(tester);

    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(QrCodeDialog), findsNothing);
  });
}
