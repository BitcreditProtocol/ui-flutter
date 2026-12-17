import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _url = 'https://mint.example.com/a/rather/long/path/to/the/mint';

Future<void> _open(
  WidgetTester tester, {
  String? title,
  IconData? icon,
  String? copyLabel,
  VoidCallback? onCopied,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showFullTextDialog(
              context,
              text: _url,
              title: title,
              icon: icon,
              copyLabel: copyLabel,
              onCopied: onCopied,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the whole text, selectable and centred', (tester) async {
    await _open(tester);

    final text = tester.widget<SelectableText>(find.byType(SelectableText));

    expect(text.data, _url);
    expect(text.textAlign, TextAlign.center);
    expect(find.byIcon(LucideIcons200.copy), findsNothing);
  });

  testWidgets('a title puts the text in a start-aligned well below it', (
    tester,
  ) async {
    await _open(tester, title: 'Mint', icon: LucideIcons300.landmark);

    final icon = tester.widget<Icon>(find.byIcon(LucideIcons300.landmark));

    expect(icon.color, BitcrColors.light.brand200);
    expect(
      tester.getCenter(find.text('Mint')).dy,
      lessThan(tester.getTopLeft(find.byType(SelectableText)).dy),
    );
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).textAlign,
      isNull,
    );
    // The well's 1px border and 16px padding inset the text from the
    // header's start edge.
    expect(
      tester.getTopLeft(find.byType(SelectableText)).dx,
      tester.getTopLeft(find.byIcon(LucideIcons300.landmark)).dx + 17,
    );
  });

  testWidgets('a copy label adds a button that copies the text', (
    tester,
  ) async {
    String? copied;
    var confirmed = 0;

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await _open(tester, copyLabel: 'Copy', onCopied: () => confirmed++);

    await tester.tap(find.text('Copy'));
    await tester.pump();

    expect(copied, _url);
    expect(confirmed, 1);
  });

  testWidgets('a tap outside closes it', (tester) async {
    await _open(tester, title: 'Mint');

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(find.byType(SelectableText), findsNothing);
  });
}
