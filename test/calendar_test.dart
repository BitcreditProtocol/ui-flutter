import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _labels = BitcrCalendarLabels(
  previousYear: 'Previous year',
  previousMonth: 'Previous month',
  nextMonth: 'Next month',
  nextYear: 'Next year',
  previousYears: 'Previous years',
  nextYears: 'Next years',
  openMonthYear: 'Choose month and year',
);

const _sheetLabels = BitcrDatePickerLabels(
  calendar: _labels,
  close: 'Close',
  back: 'Back',
  selectedDate: 'Selected date',
  cancel: 'Cancel',
  confirm: 'Confirm',
  rangeTitle: 'Date range',
  rangeStart: 'Start',
  rangeEnd: 'End',
);

String _format(DateTime day) => '${day.year}-${day.month}-${day.day}';

DateTime _now() => DateTime(2026, 6, 15, 10);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(430, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: BitcrTheme.light,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host({this.style, this.lastDate});

  final BitcrCalendarStyle? style;
  final DateTime? lastDate;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var month = DateTime(2026, 6);
  final taps = <DateTime>[];

  @override
  Widget build(BuildContext context) => BitcrCalendar(
    month: month,
    onMonthChanged: (value) => setState(() => month = value),
    onDayTap: taps.add,
    labels: _labels,
    formatDay: _format,
    lastDate: widget.lastDate,
    now: _now,
    style: widget.style ?? const BitcrCalendarStyle(),
  );
}

void main() {
  testWidgets('a day tap reports that day and paging turns the month', (
    tester,
  ) async {
    await _pump(tester, const _Host());
    final state = tester.state<_HostState>(find.byType(_Host));

    await tester.tap(find.bySemanticsLabel('2026-6-20'));
    expect(state.taps, [DateTime(2026, 6, 20)]);

    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.pump();
    expect(state.month, DateTime(2026, 7));
  });

  testWidgets('days past lastDate are disabled and the arrow stops there', (
    tester,
  ) async {
    await _pump(tester, _Host(lastDate: DateTime(2026, 6, 18)));
    final state = tester.state<_HostState>(find.byType(_Host));

    await tester.tap(find.bySemanticsLabel('2026-6-25'));
    expect(state.taps, isEmpty);

    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.pump();
    expect(state.month, DateTime(2026, 6));
  });

  testWidgets('the year grid jumps to a year, then a month', (tester) async {
    await _pump(tester, const _Host());
    final state = tester.state<_HostState>(find.byType(_Host));

    await tester.tap(find.bySemanticsLabel(RegExp('Choose month and year')));
    await tester.pump();
    await tester.tap(find.text('2030'));
    await tester.pump();
    await tester.tap(find.text('March'));
    await tester.pump();

    expect(state.month, DateTime(2030, 3));
  });

  testWidgets('a wallet-style calendar has square cells and a filled today', (
    tester,
  ) async {
    await _pump(
      tester,
      const _Host(
        style: BitcrCalendarStyle(
          rowHeight: null,
          rowGap: 0,
          columnGap: 0,
          weekdayGap: 4,
          todayMarker: CalendarTodayMarker.fill,
          weekdayLength: CalendarWeekdayLength.narrow,
          boldNavigationIcons: true,
          navigationGap: 0,
          navigationButtonExtent: 28,
        ),
      ),
    );

    expect(find.text('M'), findsOneWidget);
    final cell = tester.getSize(
      find
          .ancestor(
            of: find.bySemanticsLabel('2026-6-20'),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(cell.width, closeTo(cell.height, 0.01));
  });

  testWidgets('UTC mode works in UTC days', (tester) async {
    DateTime? tapped;
    await _pump(
      tester,
      BitcrCalendar(
        month: DateTime.utc(2026, 6),
        onMonthChanged: (_) {},
        onDayTap: (day) => tapped = day,
        labels: _labels,
        formatDay: _format,
        isUtc: true,
        now: _now,
      ),
    );

    await tester.tap(find.bySemanticsLabel('2026-6-20'));
    expect(tapped, DateTime.utc(2026, 6, 20));
    expect(tapped!.isUtc, isTrue);
  });

  testWidgets('the sheet confirms a range with its segment', (tester) async {
    BitcrDateSelection? result;
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await showBitcrDatePicker(
                context,
                sheet: BitcrDatePickerSheet(
                  labels: _sheetLabels,
                  formatDate: _format,
                  isRange: true,
                  now: _now,
                  rangeStart: DateTime(2026, 6, 1),
                  segments: const CalendarSegments(
                    title: 'Filter by',
                    labels: ['Issue', 'Maturity'],
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Maturity'));
    await tester.pump();
    await tester.tap(find.text('End'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('2026-6-5'));
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(result?.start, DateTime(2026, 6, 1));
    expect(result?.end, DateTime(2026, 6, 5));
    expect(result?.segment, 1);
  });

  testWidgets('a quick action picks its day', (tester) async {
    BitcrDateSelection? result;
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: BitcrTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await showBitcrDatePicker(
                context,
                sheet: BitcrDatePickerSheet(
                  labels: _sheetLabels,
                  formatDate: _format,
                  now: _now,
                  quickActions: [
                    CalendarQuickAction(
                      label: '+30',
                      start: DateTime(2026, 7, 15),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+30'));
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(result?.start, DateTime(2026, 7, 15));
  });
}
