import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// The apps each hand-built a spinner inside Button while an action ran, with
// different sizes and colours; isLoading replaces those copies.
void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    required bool isLoading,
    required VoidCallback onPressed,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Scaffold(
          body: Center(
            child: Button(
              buttonSize: ButtonSize.large,
              isLoading: isLoading,
              onPressed: onPressed,
              child: const Text('Send'),
            ),
          ),
        ),
      ),
    );
    // The spinner rotates forever, so pumpAndSettle would never return.
    await tester.pump();
  }

  testWidgets('a loading button shows a spinner instead of its label', (
    tester,
  ) async {
    await pumpButton(tester, isLoading: true, onPressed: () {});

    expect(find.byType(Spinner), findsOneWidget);
    expect(find.text('Send'), findsNothing);
  });

  testWidgets('a loading button ignores taps', (tester) async {
    var taps = 0;
    await pumpButton(tester, isLoading: true, onPressed: () => taps++);

    await tester.tap(find.byType(Button));
    await tester.pump();

    expect(taps, 0);
  });

  testWidgets('loading keeps the button height', (tester) async {
    await pumpButton(tester, isLoading: false, onPressed: () {});
    final idle = tester.getSize(find.byType(ElevatedButton)).height;

    await pumpButton(tester, isLoading: true, onPressed: () {});
    final loading = tester.getSize(find.byType(ElevatedButton)).height;

    expect(loading, idle);
  });
}
