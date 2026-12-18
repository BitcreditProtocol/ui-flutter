import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _TwoFields extends HookWidget {
  const _TwoFields({required this.amountNode, required this.noteNode});

  final FocusNode amountNode;
  final FocusNode noteNode;

  @override
  Widget build(BuildContext context) {
    useAutoFocusKeyboard(context, amountNode, waitForRouteAnimation: false);

    return Column(
      children: [
        TextField(key: const Key('amount'), focusNode: amountNode),
        TextField(key: const Key('note'), focusNode: noteNode),
      ],
    );
  }
}

int _showRequests(WidgetTester tester) => tester.testTextInput.log
    .where((call) => call.method == 'TextInput.show')
    .length;

void main() {
  group('useAutoFocusKeyboard', () {
    Future<FocusNode> pumpField(WidgetTester tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HookBuilder(
              builder: (context) {
                useAutoFocusKeyboard(
                  context,
                  node,
                  waitForRouteAnimation: false,
                );
                return TextField(focusNode: node);
              },
            ),
          ),
        ),
      );
      return node;
    }

    testWidgets('focuses the field', (tester) async {
      final node = await pumpField(tester);
      await tester.pump();

      expect(node.hasFocus, isTrue);
    });

    testWidgets(
      'stops pulling focus back once another field on the screen is tapped',
      (tester) async {
        final amountNode = FocusNode();
        final noteNode = FocusNode();
        addTearDown(amountNode.dispose);
        addTearDown(noteNode.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: _TwoFields(amountNode: amountNode, noteNode: noteNode),
            ),
          ),
        );
        await tester.pump();
        expect(amountNode.hasFocus, isTrue);

        // The test view never reports a keyboard, so the autofocus keeps
        // retrying.
        await tester.tap(find.byKey(const Key('note')));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 450));
        }

        expect(noteNode.hasFocus, isTrue);
        expect(amountNode.hasFocus, isFalse);
      },
    );

    // wallet#1491: asking on every frame while the keyboard slid in restarted
    // its animation each time, so a drawer above it jumped.
    testWidgets('asks once while the keyboard is still on its way', (
      tester,
    ) async {
      Future<void> pumpShowAnimation() async {
        // 300ms of frames: the length of the keyboard's show animation.
        for (var i = 0; i < 18; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
      }

      // What a focused text field asks for on its own.
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TextField(autofocus: true))),
      );
      await pumpShowAnimation();
      final fromTextField = _showRequests(tester);
      await tester.pumpWidget(const SizedBox());
      tester.testTextInput.log.clear();

      await pumpField(tester);
      await pumpShowAnimation();

      // The hook adds a single request on top.
      expect(_showRequests(tester), lessThanOrEqualTo(fromTextField + 1));
    });

    testWidgets('asks again when no keyboard showed up, then gives up', (
      tester,
    ) async {
      await pumpField(tester);
      await tester.pump();
      final afterFirst = _showRequests(tester);

      await tester.pump(const Duration(milliseconds: 450));
      expect(_showRequests(tester), greaterThan(afterFirst));

      await tester.pump(const Duration(seconds: 3));
      final settled = _showRequests(tester);
      await tester.pump(const Duration(seconds: 3));
      expect(_showRequests(tester), settled);
    });
  });

  testWidgets('useUnfocusOnPopStart drops focus as the pop begins', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
    );

    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: HookBuilder(
            builder: (context) {
              useUnfocusOnPopStart(context, node);
              return TextField(focusNode: node, autofocus: true);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);

    navigatorKey.currentState!.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    // The route is still on its way out, and the field has let go already.
    expect(find.byType(TextField), findsOneWidget);
    expect(node.hasFocus, isFalse);
  });

  group('useSyncedTextController', () {
    Future<TextEditingController> pump(
      WidgetTester tester, {
      required String value,
      required ValueChanged<String> onChanged,
    }) async {
      late TextEditingController controller;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HookBuilder(
              builder: (context) {
                controller = useSyncedTextController(
                  value: value,
                  onChanged: onChanged,
                );
                return TextField(controller: controller);
              },
            ),
          ),
        ),
      );

      return controller;
    }

    testWidgets('starts from the value, cursor at the end', (tester) async {
      final controller = await pump(tester, value: 'abc', onChanged: (_) {});

      expect(controller.text, 'abc');
      expect(controller.selection, const TextSelection.collapsed(offset: 3));
    });

    testWidgets('follows a new value without echoing it back', (tester) async {
      final changes = <String>[];
      final controller = await pump(
        tester,
        value: 'abc',
        onChanged: changes.add,
      );

      await pump(tester, value: 'abcdef', onChanged: changes.add);

      expect(controller.text, 'abcdef');
      expect(changes, isEmpty);
    });

    testWidgets('reports typing through the latest callback', (tester) async {
      final first = <String>[];
      final latest = <String>[];

      await pump(tester, value: '', onChanged: first.add);
      await pump(tester, value: '', onChanged: latest.add);

      await tester.enterText(find.byType(TextField), 'hello');

      expect(first, isEmpty);
      expect(latest, ['hello']);
    });

    testWidgets('a cursor move alone is not a change', (tester) async {
      final changes = <String>[];
      final controller = await pump(
        tester,
        value: 'abc',
        onChanged: changes.add,
      );

      controller.selection = const TextSelection.collapsed(offset: 1);

      expect(changes, isEmpty);
    });
  });
}
