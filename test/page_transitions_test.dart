import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _navigator = GlobalKey<NavigatorState>();

Future<void> _pumpApp(
  WidgetTester tester, {
  bool disableAnimations = false,
  PageTransitionsBuilder builder = const BitcrPageTransitionsBuilder(),
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: MaterialApp(
      navigatorKey: _navigator,
      theme: BitcrTheme.light.copyWith(
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            for (final platform in TargetPlatform.values) platform: builder,
          },
        ),
      ),
      home: const Scaffold(body: Text('first')),
    ),
  ),
);

void _pushSecond() => _navigator.currentState!.push(
  MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('second'))),
);

SnapshotController _snapshotOf(WidgetTester tester, String page) => tester
    .widget<SnapshotWidget>(
      find.ancestor(of: find.text(page), matching: find.byType(SnapshotWidget)),
    )
    .controller;

void main() {
  testWidgets('a pushed page slides in from the trailing edge', (tester) async {
    await _pumpApp(tester);

    _pushSecond();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.getTopLeft(find.text('second')).dx, greaterThan(0));

    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('second')).dx, 0);
  });

  testWidgets('under reduced motion the page is in place on its first frame', (
    tester,
  ) async {
    await _pumpApp(tester, disableAnimations: true);

    _pushSecond();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.getTopLeft(find.text('second')).dx, 0);
    expect(
      find.ancestor(
        of: find.text('first'),
        matching: find.byType(ScaleTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('the covered page is snapshotted only while it is covered', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(_snapshotOf(tester, 'first').allowSnapshotting, isFalse);

    _pushSecond();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final covered = _snapshotOf(tester, 'first');

    expect(covered.allowSnapshotting, isTrue);

    await tester.pumpAndSettle();

    expect(covered.allowSnapshotting, isFalse);
  });

  testWidgets('snapshotting can be turned off', (tester) async {
    await _pumpApp(
      tester,
      builder: const BitcrPageTransitionsBuilder(allowSnapshotting: false),
    );

    expect(find.byType(SnapshotWidget), findsNothing);
  });
}
