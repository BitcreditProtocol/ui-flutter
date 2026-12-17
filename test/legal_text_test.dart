import 'dart:typed_data';

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _document = LegalDocument(
  title: 'Legal notice',
  sections: const [
    LegalSection(
      heading: 'Summary',
      text: 'First paragraph.\n\nSecond paragraph.',
    ),
    LegalSection(
      heading: 'Rules',
      text: '§1 Scope: applies to all bills.\nA plain line.',
    ),
  ],
  footnote: 'Last updated 1 Jan 2026',
  emphasis: RegExp(r'^(§\d+\s+[^:]+:)\s*(.*)$'),
);

Widget _app(Object? Function(BuildContext) open) => MaterialApp(
  theme: BitcrTheme.light,
  home: Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => open(context),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);

/// Every run of text in a rich text, flattened, with whether it is bold.
List<(String, bool)> _runs(WidgetTester tester, Finder finder) {
  final runs = <(String, bool)>[];
  final rich = tester.widget<RichText>(finder);

  rich.text.visitChildren((span) {
    if (span is TextSpan && span.text != null) {
      runs.add((span.text!, span.style?.fontWeight == FontWeight.w600));
    }
    return true;
  });

  return runs;
}

void main() {
  test('a section splits into paragraphs on blank lines', () {
    expect(
      const LegalSection(text: ' One.\n\n\n\nTwo.\nStill two. ').paragraphs,
      ['One.', 'Two.\nStill two.'],
    );
  });

  testWidgets('LegalText shows headings, paragraphs and the footnote', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(child: LegalText(document: _document)),
        ),
      ),
    );

    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Rules'), findsOneWidget);
    expect(find.text('First paragraph.'), findsOneWidget);
    expect(find.text('Second paragraph.'), findsOneWidget);
    expect(find.text('Last updated 1 Jan 2026'), findsOneWidget);
    // The title is the screen's, not the text's.
    expect(find.text('Legal notice'), findsNothing);
  });

  testWidgets('sets the emphasised lead-in in bold, and nothing else', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(body: LegalText(document: _document)),
      ),
    );

    final rules = find.byWidgetPredicate(
      (widget) =>
          widget is RichText &&
          widget.text.toPlainText().startsWith('§1 Scope:'),
    );

    expect(_runs(tester, rules), [
      ('§1 Scope:', true),
      (' applies to all bills.', false),
      ('\n', false),
      ('A plain line.', false),
    ]);
  });

  test('renders a PDF in Geist', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final bytes = await buildLegalPdf(_document);

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(String.fromCharCodes(bytes), contains('Geist'));
  });

  testWidgets('the drawer shares the PDF and closes', (tester) async {
    Uint8List? shared;
    String? sharedAs;
    Rect? origin;

    await tester.pumpWidget(
      _app(
        (context) => showLegalDrawer(
          context,
          document: _document,
          closeLabel: 'Close',
          shareLabel: 'Download',
          filename: 'terms.pdf',
          onShare: (bytes, filename, at) async {
            shared = bytes;
            sharedAs = filename;
            origin = at;
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Legal notice'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.bySemanticsLabel('Download'));
      // The fonts load off the test clock.
      for (var i = 0; i < 50 && shared == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(shared, isNotNull);
    expect(String.fromCharCodes(shared!.take(5)), '%PDF-');
    expect(sharedAs, 'terms.pdf');
    expect(origin, isNotNull);
    expect(origin!.isEmpty, isFalse);

    await tester.tap(find.widgetWithText(Button, 'Close'));
    await tester.pumpAndSettle();
    expect(find.text('Legal notice'), findsNothing);
  });

  testWidgets('a failed share goes to onShareError', (tester) async {
    Object? failure;

    await tester.pumpWidget(
      _app(
        (context) => showLegalDrawer(
          context,
          document: _document,
          closeLabel: 'Close',
          shareLabel: 'Download',
          onShare: (_, _, _) async => throw StateError('no share sheet'),
          onShareError: (error, _) => failure = error,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.bySemanticsLabel('Download'));
      for (var i = 0; i < 50 && failure == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(failure, isA<StateError>());
  });

  testWidgets('without onShare there is no share button', (tester) async {
    await tester.pumpWidget(
      _app(
        (context) => showLegalDrawer(
          context,
          document: _document,
          closeLabel: 'Close',
          shareLabel: 'Download',
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Download'), findsNothing);
  });

  group('page', () {
    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        _app((context) => showLegalPage(context, document: _document)),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    const actions = LegalPageActions(
      acceptLabel: 'Accept',
      declineLabel: 'Decline',
    );

    testWidgets('accepting returns true', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          (context) async => result = await showLegalPage(
            context,
            document: _document,
            actions: actions,
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Legal notice'), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('declining or going back returns false', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _app(
          (context) async => result = await showLegalPage(
            context,
            document: _document,
            actions: actions,
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      result = null;
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(NavigateBackButton));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('without actions there are no buttons to answer with', (
      tester,
    ) async {
      await open(tester);

      expect(find.byType(Button), findsNothing);
      expect(find.text('First paragraph.'), findsOneWidget);
    });
  });
}
