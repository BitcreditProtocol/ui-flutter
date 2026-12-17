import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

const _style = TextStyle(fontSize: 14);

Future<void> _pump(WidgetTester tester, Widget child, {Locale? locale}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        locale: locale,
        supportedLocales: [?locale, const Locale('en', 'US')],
        home: Scaffold(body: child),
      ),
    );

Widget _sized(double width, Widget child) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(width: width, child: child),
);

void main() {
  // What flutter_localizations does in an app: load the date symbols of every
  // locale, not only the built-in en_US.
  setUpAll(initializeDateFormatting);

  testWidgets('one line when it fits, shown in its joined form', (
    tester,
  ) async {
    await _pump(
      tester,
      _sized(
        400,
        const DateTimeText(
          date: '12 Jan 2026',
          time: '14:30',
          joined: '12 Jan 2026 at 14:30',
          style: _style,
        ),
      ),
    );

    expect(find.text('12 Jan 2026 at 14:30'), findsOneWidget);
    expect(find.text('14:30'), findsNothing);
  });

  testWidgets('the date over the time when it does not', (tester) async {
    await _pump(
      tester,
      _sized(
        90,
        const DateTimeText(
          date: '12 Jan 2026',
          time: '14:30',
          joined: '12 Jan 2026 at 14:30',
          style: _style,
        ),
      ),
    );

    expect(find.text('12 Jan 2026'), findsOneWidget);
    expect(find.text('14:30'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('14:30')).dy,
      greaterThan(tester.getTopLeft(find.text('12 Jan 2026')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('joins with a space by default', (tester) async {
    await _pump(
      tester,
      _sized(400, const DateTimeText(date: '12.01.2026', time: '14:30')),
    );

    expect(find.text('12.01.2026 14:30'), findsOneWidget);
  });

  testWidgets('a date with no time never splits', (tester) async {
    await _pump(
      tester,
      _sized(40, const DateTimeText(date: '12 Jan 2026', style: _style)),
    );

    expect(find.text('12 Jan 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('from a DateTime', () {
    final moment = DateTime(2026, 1, 12, 14, 30);

    test('formats in the locale it is given', () {
      final us = DateTimeText.format(
        moment,
        locale: 'en_US',
        timePattern: 'HH:mm',
      );
      expect(us.date, 'Jan 12, 2026');
      expect(us.time, '14:30');

      final gb = DateTimeText.format(
        moment,
        locale: 'en_GB',
        timePattern: 'HH:mm',
      );
      expect(gb.date, '12 Jan 2026');
    });

    test('a locale without loaded date symbols falls back', () {
      final parts = DateTimeText.format(
        moment,
        locale: 'xx_YY',
        timePattern: 'HH:mm',
      );

      expect(parts.date, isNotEmpty);
      expect(parts.time, '14:30');
    });

    testWidgets('takes the app locale when none is given', (tester) async {
      await _pump(
        tester,
        _sized(400, DateTimeText.dateTime(moment, timePattern: 'HH:mm')),
        locale: const Locale('en', 'GB'),
      );

      expect(find.text('12 Jan 2026 14:30'), findsOneWidget);
    });

    testWidgets('splits along the formatted parts', (tester) async {
      await _pump(
        tester,
        _sized(
          60,
          DateTimeText.dateTime(
            moment,
            locale: 'en_GB',
            timePattern: 'HH:mm',
            style: _style,
          ),
        ),
      );

      expect(find.text('12 Jan 2026'), findsOneWidget);
      expect(find.text('14:30'), findsOneWidget);
    });
  });

  testWidgets('in a group, one text splitting splits them all', (tester) async {
    await _pump(
      tester,
      const DateTimeTextGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 400,
              child: DateTimeText(date: '1 Jan', time: '09:00', style: _style),
            ),
            SizedBox(
              width: 90,
              child: DateTimeText(
                date: '12 January 2026',
                time: '14:30',
                style: _style,
              ),
            ),
          ],
        ),
      ),
    );
    // The group settles after the frame in which a member reported.
    await tester.pump();

    expect(find.text('1 Jan 09:00'), findsNothing);
    expect(find.text('1 Jan'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
  });

  testWidgets('a group goes back to one line once nothing is too wide', (
    tester,
  ) async {
    Widget group(double width) => DateTimeTextGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 400,
            child: DateTimeText(date: '1 Jan', time: '09:00', style: _style),
          ),
          SizedBox(
            width: width,
            child: const DateTimeText(
              date: '12 January 2026',
              time: '14:30',
              style: _style,
            ),
          ),
        ],
      ),
    );

    await _pump(tester, group(90));
    await tester.pump();
    expect(find.text('09:00'), findsOneWidget);

    await _pump(tester, group(400));
    await tester.pump();
    expect(find.text('1 Jan 09:00'), findsOneWidget);
  });
}
