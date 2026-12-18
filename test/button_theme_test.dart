import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ButtonStyle> _style(
  WidgetTester tester,
  Button button, {
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? BitcrTheme.light,
      home: Scaffold(body: Center(child: button)),
    ),
  );

  return tester.widget<ElevatedButton>(find.byType(ElevatedButton)).style!;
}

Color? _bg(ButtonStyle style) => style.backgroundColor?.resolve({});

BorderSide? _side(ButtonStyle style) =>
    (style.shape?.resolve({}) as RoundedRectangleBorder?)?.side;

void main() {
  final colors = BitcrColors.light;

  testWidgets('without onPressed a button looks disabled', (tester) async {
    final style = await _style(tester, const Button(child: Text('Go')));

    expect(_bg(style), colors.baseInactive);
  });

  testWidgets('expand stretches to the full width', (tester) async {
    await _style(
      tester,
      Button(expand: true, onPressed: () {}, child: const Text('Go')),
    );

    expect(
      tester.getSize(find.byType(ElevatedButton)).width,
      tester.getSize(find.byType(Scaffold)).width,
    );
  });

  testWidgets('the theme sets the outline border', (tester) async {
    final style = await _style(
      tester,
      Button(
        variant: ButtonVariant.outline,
        onPressed: () {},
        child: const Text('Go'),
      ),
      theme: BitcrTheme.material(colors, Brightness.light),
    );

    expect(_side(style)?.color, colors.divider300);
  });

  testWidgets('without the theme a disabled outline button is filled', (
    tester,
  ) async {
    final style = await _style(
      tester,
      const Button(variant: ButtonVariant.outline, child: Text('Go')),
    );

    expect(_bg(style), colors.baseInactive);
  });

  testWidgets('the bridge keeps a disabled outline button outlined', (
    tester,
  ) async {
    final style = await _style(
      tester,
      const Button(variant: ButtonVariant.outline, child: Text('Go')),
      theme: BitcrTheme.material(colors, Brightness.light),
    );

    expect(_bg(style), Colors.transparent);
    expect(_side(style)?.color, colors.baseInactive);
  });

  testWidgets('an icon sits before the label, or after it at the end', (
    tester,
  ) async {
    await _style(
      tester,
      Button(
        onPressed: () {},
        icon: const Icon(Icons.add),
        iconAlignment: IconAlignment.end,
        child: const Text('Add'),
      ),
    );

    expect(
      tester.getCenter(find.byIcon(Icons.add)).dx,
      greaterThan(tester.getCenter(find.text('Add')).dx),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.add)).size, isNull);
    expect(IconTheme.of(tester.element(find.byIcon(Icons.add))).size, 18);
  });

  testWidgets('a link is orange text without a frame', (tester) async {
    final style = await _style(
      tester,
      Button(
        variant: ButtonVariant.link,
        onPressed: () {},
        child: const Text('Forgot PIN?'),
      ),
    );

    expect(_bg(style), Colors.transparent);
    expect(_side(style), BorderSide.none);
    expect(style.foregroundColor?.resolve({}), colors.brand200);
    expect(tester.getSize(find.byType(ElevatedButton)).height, 40);
  });

  testWidgets('a disabled link stays a link', (tester) async {
    final style = await _style(
      tester,
      const Button(variant: ButtonVariant.link, child: Text('Forgot PIN?')),
    );

    expect(_bg(style), Colors.transparent);
    expect(style.foregroundColor?.resolve({}), colors.baseInactive);
  });

  // a cap at 40 px cut the label of a link with more padding in half
  // (eBill's "Paste from clipboard" on the restore screen)
  testWidgets('a link with more padding grows instead of clipping', (
    tester,
  ) async {
    await _style(
      tester,
      Button(
        variant: ButtonVariant.link,
        onPressed: () {},
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
        ),
        child: const Text('Paste from clipboard'),
      ),
    );

    expect(
      tester.getSize(find.byType(ElevatedButton)).height,
      greaterThanOrEqualTo(52),
    );
  });
}
