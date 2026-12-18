import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<Future<bool>> _open(
  WidgetTester tester, {
  bool isDestructive = false,
  String? acknowledgeLabel,
}) async {
  late Future<bool> result;

  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => result = showConfirmDrawer(
              context,
              title: 'Delete contact?',
              description: 'This cannot be undone.',
              confirmLabel: 'Delete',
              cancelLabel: 'Cancel',
              isDestructive: isDestructive,
              acknowledgeLabel: acknowledgeLabel,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  return result;
}

void main() {
  testWidgets('confirming resolves to true', (tester) async {
    final result = await _open(tester);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  testWidgets('cancelling or dismissing resolves to false', (tester) async {
    var result = await _open(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);

    result = await _open(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('an acknowledgement unlocks the confirm button', (tester) async {
    final result = await _open(tester, acknowledgeLabel: 'I understand');

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);

    await tester.tap(find.text('I understand'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
  });

  testWidgets('a destructive action is red', (tester) async {
    await _open(tester, isDestructive: true);

    final colors = BitcrColors.light;
    expect(
      tester.widget<Icon>(find.byIcon(LucideIcons.octagonAlert)).color,
      colors.signalError,
    );
    expect(
      tester.widget<Text>(find.text('Delete contact?')).style?.color,
      colors.signalError,
    );
  });
}
