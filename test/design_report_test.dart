// Pins the component fixes from the "Report-flutter" page of the Wallet Figma
// file (Dec 2026), where design compared each Flutter component against the
// design system and wrote down what had to change. Each test names the note it
// enforces, so a later change that undoes one fails loudly.

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app.dart';
import 'support/countries.dart';

BoxDecoration _firstDecoration(WidgetTester tester, Finder of) =>
    tester
            .widget<Container>(
              find.descendant(of: of, matching: find.byType(Container)).first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  group('Button: Large 52, Medium 44, Small 38', () {
    for (final (size, height) in [
      (ButtonSize.large, 52.0),
      (ButtonSize.medium, 44.0),
      (ButtonSize.small, 38.0),
    ]) {
      testWidgets('$size is $height', (tester) async {
        await pumpInApp(
          tester,
          Button(buttonSize: size, onPressed: () {}, child: const Text('Go')),
        );
        expect(tester.getSize(find.byType(ElevatedButton)).height, height);
      });
    }

    test('there is no secondary style', () {
      expect(ButtonVariant.values.map((v) => v.name), [
        'primary',
        'outline',
        'disabled',
        'link',
      ]);
    });
  });

  testWidgets('Radio: checked background is FFF2E2', (tester) async {
    await pumpInApp(tester, const AppRadio(selected: true));
    expect(
      _firstDecoration(tester, find.byType(AppRadio)).color,
      BitcrColors.light.brand50,
    );
  });

  group('Avatar: only 24, 32, 44 and 48', () {
    for (final (size, dimension, fontSize, squareRadius) in [
      (AvatarSize.chip, 24.0, 10.0, 6.0),
      (AvatarSize.sm, 32.0, 12.0, 6.0),
      (AvatarSize.nav, 44.0, 14.0, 8.0),
      (AvatarSize.lg, 48.0, 16.0, 8.0),
    ]) {
      testWidgets('$size: $dimension, text $fontSize semibold, '
          'square corners $squareRadius', (tester) async {
        await pumpInApp(
          tester,
          Avatar(name: 'Wallet 1', size: size, kind: AvatarKind.company),
        );
        expect(tester.getSize(find.byType(Avatar)), Size.square(dimension));
        final style = tester.widget<Text>(find.text('W1')).style!;
        expect(style.fontSize, fontSize);
        expect(style.fontWeight, FontWeight.w600);
        expect(
          _firstDecoration(tester, find.byType(Avatar)).borderRadius,
          BorderRadius.circular(squareRadius),
        );
      });
    }

    // Apps still on the retired sizes keep compiling and render at the
    // nearest design size until they migrate.
    testWidgets('retired sizes render at the nearest design size', (
      tester,
    ) async {
      for (final (retired, dimension) in [
        // ignore: deprecated_member_use_from_same_package
        (AvatarSize.xs, 24.0),
        // ignore: deprecated_member_use_from_same_package
        (AvatarSize.md, 44.0),
        // ignore: deprecated_member_use_from_same_package
        (AvatarSize.xl, 48.0),
      ]) {
        await pumpInApp(tester, Avatar(name: 'Wallet 1', size: retired));
        expect(tester.getSize(find.byType(Avatar)), Size.square(dimension));
      }
    });
  });

  testWidgets('Filter badge: height 26', (tester) async {
    await pumpInApp(tester, FilterBadge(label: 'Unpaid', onRemove: () {}));
    expect(tester.getSize(find.byType(FilterBadge)).height, 26);
  });

  group('Text field', () {
    testWidgets('default: the label reads 14 medium in 1B0F00', (tester) async {
      await pumpInApp(
        tester,
        SizedBox(
          width: 320,
          child: AppTextField(
            controller: TextEditingController(),
            label: 'Recipient',
          ),
        ),
      );
      final style = DefaultTextStyle.of(
        tester.element(find.text('Recipient', findRichText: true)),
      ).style;
      expect(style.color, BitcrColors.light.text300);
      expect(style.fontSize, 14);
    });

    testWidgets('error: label A32B16, value 1B0F00, hint 12 regular 2px '
        'below the field', (tester) async {
      await pumpInApp(
        tester,
        SizedBox(
          width: 320,
          child: AppTextField(
            controller: TextEditingController(text: 'not-an-address'),
            label: 'Recipient',
            errorText: 'That does not look like a valid address.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = BitcrColors.light;

      final label = DefaultTextStyle.of(
        tester.element(find.text('Recipient', findRichText: true)),
      ).style;
      expect(label.color, colors.signalError);

      final value = tester.widget<TextField>(find.byType(TextField)).style!;
      expect(value.color, colors.text300);

      final hintFinder = find.text('That does not look like a valid address.');
      final hint = tester.widget<Text>(hintFinder).style!;
      expect(hint.fontSize, 12);
      expect(hint.fontWeight, FontWeight.w400);
      expect(hint.color, colors.signalError);
      final padding = tester.widget<Padding>(
        find.ancestor(of: hintFinder, matching: find.byType(Padding)).first,
      );
      expect((padding.padding as EdgeInsets).top, 2);
    });
  });

  testWidgets('Empty state: the action is a 38 high small button', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      EmptyState(
        illustration: const SizedBox.square(dimension: 72),
        title: 'No contacts yet',
        subtitle: 'Create your first contact to start making payments.',
        buttonLabel: 'New contact',
        buttonIcon: LucideIcons300.plus,
        onTap: () {},
      ),
    );
    expect(tester.getSize(find.byType(OutlinedButton)).height, 38);
    expect(tester.widget<Text>(find.text('New contact')).style!.fontSize, 12);
  });

  group('Country selector', () {
    Future<void> openWithAustria(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: BitcrTheme.light,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: CountrySelector(
                controller: TextEditingController(text: 'AT'),
                label: 'Country',
                countries: testCountries,
                searchPlaceholder: 'Search for a country...',
                noResultsLabel: 'No country found.',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('right-hand icons are 20', (tester) async {
      await openWithAustria(tester);
      for (final icon in [LucideIcons200.chevronDown, LucideIcons200.x]) {
        expect(tester.widget<Icon>(find.byIcon(icon)).size, 20);
      }
    });

    testWidgets('menu rows are 44 high with the check on the right', (
      tester,
    ) async {
      await openWithAustria(tester);
      await tester.tap(find.byType(CountrySelector));
      await tester.pumpAndSettle();

      final name = find.text('Austria').last;
      final check = find.byIcon(LucideIcons200.check);
      expect(check, findsOneWidget);
      expect(tester.getSize(check), const Size.square(20));
      expect(
        tester.getCenter(check).dx,
        greaterThan(tester.getRect(name).right),
      );
      final row = find.ancestor(
        of: name,
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getSize(row.first).height, 44);
    });
  });
}
