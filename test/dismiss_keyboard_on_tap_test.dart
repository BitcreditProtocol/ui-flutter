import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a tap on empty space closes the keyboard, buttons and fields '
      'still get their taps', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    var pressed = 0;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => DismissKeyboardOnTap(child: child!),
        home: Scaffold(
          body: Column(
            children: [
              TextField(focusNode: first),
              TextField(focusNode: second),
              TextButton(onPressed: () => pressed++, child: const Text('Go')),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(first.hasFocus, isTrue);

    await tester.tap(find.byType(TextField).last);
    await tester.pump();
    expect(second.hasFocus, isTrue);

    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(pressed, 1);

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(first.hasFocus || second.hasFocus, isFalse);
  });
}
