import 'dart:io';
import 'dart:ui' as ui;

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadGeist() async {
  final loader = FontLoader(BitcrFonts.family);
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = File('fonts/Geist-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<double> _inkOffset(
  WidgetTester tester,
  Finder box,
  Color ink, {
  double inset = 3,
}) async {
  const ratio = 4.0;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('capture')),
  );
  final origin = tester.getTopLeft(find.byKey(const ValueKey('capture')));
  final rect = tester.getRect(box).shift(-origin);

  final image = await tester.runAsync(
    () => boundary.toImage(pixelRatio: ratio),
  );
  final data = (await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final width = image!.width;

  bool isInk(int x, int y) {
    final i = (y * width + x) * 4;
    final dr = data.getUint8(i) - (ink.r * 255);
    final dg = data.getUint8(i + 1) - (ink.g * 255);
    final db = data.getUint8(i + 2) - (ink.b * 255);
    return dr.abs() + dg.abs() + db.abs() < 90;
  }

  int? top, bottom;
  for (
    var y = ((rect.top + inset) * ratio).ceil();
    y < ((rect.bottom - inset) * ratio).floor();
    y++
  ) {
    for (
      var x = ((rect.left + inset) * ratio).ceil();
      x < ((rect.right - inset) * ratio).floor();
      x++
    ) {
      if (isInk(x, y)) {
        top ??= y;
        bottom = y;
        break;
      }
    }
  }
  expect(top, isNotNull, reason: 'no ink found in $box');
  final inkCentre = (top! + bottom! + 1) / 2 / ratio;
  return inkCentre - rect.center.dy;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(
        body: Center(
          child: RepaintBoundary(
            key: const ValueKey('capture'),
            child: Padding(padding: const EdgeInsets.all(8), child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadGeist);

  final colors = BitcrColors.light;

  testWidgets('component text renders in Geist', (tester) async {
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Button(onPressed: () {}, child: const Text('Send')),
          SizedBox(
            width: 320,
            child: AppTextField(
              controller: TextEditingController(),
              label: 'Recipient',
            ),
          ),
          TabSwitch(
            items: const [
              TabSwitchItem(label: 'Payments'),
              TabSwitchItem(label: 'Requests'),
            ],
            selectedIndex: 0,
            onTap: (_) {},
          ),
          const Avatar(name: 'Wallet 1'),
        ],
      ),
    );
    for (final text in ['Send', 'Recipient', 'Payments', 'Requests', 'W1']) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(text, findRichText: true).first,
      );
      expect(paragraph.text.style?.fontFamily, BitcrFonts.family, reason: text);
    }
  });

  for (final size in AvatarSize.design) {
    testWidgets('avatar $size initials split their leading evenly', (
      tester,
    ) async {
      await _pump(tester, Avatar(name: 'Wallet 1', size: size));
      expect(
        tester.widget<Text>(find.text('W1')).style!.leadingDistribution,
        TextLeadingDistribution.even,
      );
    });
  }

  test('the type scale splits leading evenly', () {
    final styles = BitcrTextStyles(colors);
    for (final style in [
      styles.displayMdRegular(),
      styles.textMdMedium(),
      styles.textSmMedium(),
      styles.textXsRegular(),
    ]) {
      expect(style.leadingDistribution, TextLeadingDistribution.even);
    }
    expect(
      BitcrTheme.light.textTheme.bodyMedium!.leadingDistribution,
      TextLeadingDistribution.even,
    );
  });

  for (final size in ButtonSize.values) {
    testWidgets('$size button label is vertically centred', (tester) async {
      await _pump(
        tester,
        Button(buttonSize: size, onPressed: () {}, child: const Text('SEND')),
      );
      final offset = await _inkOffset(
        tester,
        find.byType(ElevatedButton),
        colors.textActive,
      );
      expect(offset.abs(), lessThanOrEqualTo(0.5), reason: 'offset $offset');
    });
  }
}
