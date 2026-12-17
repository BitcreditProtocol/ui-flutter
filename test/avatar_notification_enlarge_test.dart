import 'dart:typed_data';

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _pixel = Uint8List.fromList([
  ...[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
  ...[0, 0, 0, 0x0D, 0x49, 0x48, 0x44, 0x52],
  ...[0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0],
  ...[0x1F, 0x15, 0xC4, 0x89],
  ...[0, 0, 0, 0x0A, 0x49, 0x44, 0x41, 0x54],
  ...[0x78, 0x9C, 0x63, 0, 1, 0, 0, 5, 0, 1],
  ...[0x0D, 0x0A, 0x2D, 0xB4],
  ...[0, 0, 0, 0, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82],
]);

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: BitcrTheme.light,
    home: Scaffold(body: Center(child: child)),
  ),
);

Finder _dot() => find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.decoration is BoxDecoration &&
      (widget.decoration! as BoxDecoration).shape == BoxShape.circle &&
      (widget.decoration! as BoxDecoration).color ==
          BitcrColors.light.signalError,
);

void main() {
  testWidgets('a notification shows a dot only when asked', (tester) async {
    await _pump(tester, const Avatar(name: 'Ada Lovelace'));
    expect(_dot(), findsNothing);

    await _pump(
      tester,
      const Avatar(name: 'Ada Lovelace', hasNotification: true),
    );
    expect(_dot(), findsOneWidget);
  });

  testWidgets('a picture opens full size and closes on tap', (tester) async {
    final semantics = tester.ensureSemantics();

    await _pump(
      tester,
      Avatar(
        name: 'Ada Lovelace',
        image: MemoryImage(_pixel),
        enlargeOnTap: true,
        enlargeSemanticLabel: 'Enlarge',
        closeEnlargedSemanticLabel: 'Close',
      ),
    );

    expect(find.bySemanticsLabel(RegExp('Enlarge')), findsOneWidget);

    await tester.tap(find.byType(Avatar));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Close')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp('Close')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Close')), findsNothing);

    semantics.dispose();
  });

  testWidgets('without a picture there is nothing to enlarge', (tester) async {
    final semantics = tester.ensureSemantics();

    await _pump(
      tester,
      const Avatar(
        name: 'Ada Lovelace',
        enlargeOnTap: true,
        enlargeSemanticLabel: 'Enlarge',
      ),
    );

    expect(find.bySemanticsLabel(RegExp('Enlarge')), findsNothing);

    semantics.dispose();
  });

  testWidgets('a chip in a scrolling row sizes to its label', (tester) async {
    await _pump(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChipButton(label: 'All', selected: true, onTap: () {}),
            FilterChipButton(
              label: 'With Ada',
              selected: true,
              onTap: () {},
              trailing: const Icon(Icons.close, size: 16),
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilterChipButton).first).width,
      lessThan(200),
    );
  });

  testWidgets('an app can bring its own initials and size', (tester) async {
    await _pump(
      tester,
      const Avatar(
        name: '1st Bank',
        initials: 'B',
        dimension: 40,
        fontSize: 16,
      ),
    );

    expect(find.text('B'), findsOneWidget);
    expect(find.text('1B'), findsNothing);
    expect(tester.getSize(find.byType(Avatar)), const Size(40, 40));
  });

  testWidgets('an anonymous avatar shows the incognito icon', (tester) async {
    await _pump(
      tester,
      const Avatar(
        name: 'Anon',
        kind: AvatarKind.anon,
        iconSize: 14,
        foregroundColor: Colors.white,
      ),
    );

    final icon = tester.widget<AnonymousUserIcon>(
      find.byType(AnonymousUserIcon),
    );
    expect(icon.size, 14);
    expect(icon.color, Colors.white);
  });

  testWidgets('a chip can leave out the check', (tester) async {
    await _pump(
      tester,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilterChipButton(label: 'All', selected: true, onTap: () {}),
          FilterChipButton(
            label: 'Payee',
            selected: true,
            showsCheck: false,
            onTap: () {},
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final checks = tester.widgetList<AnimatedTrailingIcon>(
      find.byType(AnimatedTrailingIcon),
    );
    expect(checks.map((check) => check.visible), [true, false]);
  });
}
