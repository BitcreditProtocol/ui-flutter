import 'dart:io';

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('breakpoints rise from sm to xl', () {
    const steps = [
      BitcrBreakpoints.sm,
      BitcrBreakpoints.md,
      BitcrBreakpoints.lg,
      BitcrBreakpoints.xl,
    ];

    expect(steps, [420, 640, 900, 1024]);
    expect([...steps]..sort(), steps);
  });

  group('mono', () {
    setUpAll(() async {
      final bytes = File('assets/bill_pdf/GeistMono-Regular.ttf')
          .readAsBytesSync();
      await (FontLoader(
        BitcrFonts.mono,
      )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
    });

    final mono = BitcrTextStyles(BitcrColors.light).mono();

    test('is 13px Geist Mono that falls back to the generic monospace', () {
      expect(mono.fontFamily, BitcrFonts.mono);
      expect(mono.fontFamilyFallback, ['monospace']);
      expect(mono.fontSize, 13);
      expect(mono.color, BitcrColors.light.text300);
    });

    test('takes a colour', () {
      expect(
        BitcrTextStyles(BitcrColors.light)
            .mono(color: BitcrColors.light.text200)
            .color,
        BitcrColors.light.text200,
      );
    });

    testWidgets('renders every character at the same width', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: BitcrTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('iiiiiiii', style: context.bitcrText.mono()),
                  Text('MMMMMMMM', style: context.bitcrText.mono()),
                ],
              ),
            ),
          ),
        ),
      );

      final narrow = tester.getSize(find.text('iiiiiiii')).width;
      final wide = tester.getSize(find.text('MMMMMMMM')).width;

      expect(narrow, wide);
      expect(tester.getSize(find.text('iiiiiiii')).height, 20);
    });
  });
}
