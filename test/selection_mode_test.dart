import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool disableAnimations = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: BitcrTheme.light,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topRight,
          child: SizedBox(width: 300, child: child),
        ),
      ),
    ),
  ),
);

Widget _row({required bool isSelectionMode, bool isSelected = false}) =>
    SelectableRow(
      isSelectionMode: isSelectionMode,
      isSelected: isSelected,
      trailing: const Icon(LucideIcons300.chevronRight),
      child: const Text('Alice'),
    );

Widget _action({required bool isSelecting}) => SelectionHeaderAction(
  switchKey: isSelecting,
  child: Text(isSelecting ? 'Cancel' : 'Select'),
);

void main() {
  group('SelectableRow semantics', () {
    testWidgets('outside selection mode the row is not checkable', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _row(isSelectionMode: false));

      expect(
        tester.getSemantics(find.text('Alice')),
        isSemantics(label: 'Alice', hasCheckedState: false),
      );
      handle.dispose();
    });

    testWidgets('in selection mode it reports checked or unchecked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await _pump(tester, _row(isSelectionMode: true));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.text('Alice')),
        isSemantics(hasCheckedState: true, isChecked: false),
      );

      await _pump(tester, _row(isSelectionMode: true, isSelected: true));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.text('Alice')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      handle.dispose();
    });
  });

  group('SelectionHeaderAction', () {
    testWidgets('cross-fades the old action out and the new one in', (
      tester,
    ) async {
      await _pump(tester, _action(isSelecting: false));
      await _pump(tester, _action(isSelecting: true));
      await tester.pump(SelectionMode.duration ~/ 2);

      // Mid-swap both are on screen, pinned to the trailing edge.
      expect(find.text('Select'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(
        tester.getCenter(find.text('Cancel')).dx,
        greaterThan(tester.getCenter(find.byType(SelectionHeaderAction)).dx),
      );

      await tester.pumpAndSettle();

      expect(find.text('Select'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('swaps at once under reduced motion', (tester) async {
      await _pump(tester, _action(isSelecting: false), disableAnimations: true);
      await _pump(tester, _action(isSelecting: true), disableAnimations: true);
      await tester.pump();

      expect(find.text('Select'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('the same key keeps the action without a swap', (tester) async {
      await _pump(
        tester,
        const SelectionHeaderAction(switchKey: 1, child: Text('One')),
      );
      await _pump(
        tester,
        const SelectionHeaderAction(switchKey: 1, child: Text('Uno')),
      );
      await tester.pump(SelectionMode.duration ~/ 2);

      expect(find.text('One'), findsNothing);
      expect(find.text('Uno'), findsOneWidget);
    });
  });
}
