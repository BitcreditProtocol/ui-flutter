import 'dart:math' as math;

import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:lucide_icons_flutter/lucide_icons_400.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';
import 'package:material_ui/material_ui.dart';

/// How today is marked in a [BitcrCalendar].
enum CalendarTodayMarker { ring, fill }

/// How long the weekday names above a [BitcrCalendar] are: "Mon" or "M".
enum CalendarWeekdayLength { short, narrow }

/// Where the current year sits in the year grid of a [BitcrCalendar]: first
/// for picking a date from now on, last for picking one in the past.
enum CalendarYearPosition { start, center, end }

/// The look of a [BitcrCalendar]. Every color is a [BitcrColors] token; a
/// null color means the default token named on the field.
class BitcrCalendarStyle {
  const BitcrCalendarStyle({
    this.dayExtent = 40,
    this.rowHeight = 40,
    this.rowGap = 4,
    this.columnGap = 4,
    this.weekdayGap = 12,
    this.todayMarker = CalendarTodayMarker.ring,
    this.weekdayLength = CalendarWeekdayLength.short,
    this.boldNavigationIcons = false,
    this.navigationGap = 4,
    this.navigationButtonExtent,
    this.selectedColor,
    this.bandColor,
    this.todayColor,
    this.outsideDayColor,
    this.weekdayStyle,
    this.monthTitleStyle,
  });

  /// The diameter of a day's circle.
  final double dayExtent;

  /// The height of a week row; null makes each day cell square.
  final double? rowHeight;
  final double rowGap;
  final double columnGap;

  /// Space between the weekday names and the first week.
  final double weekdayGap;
  final CalendarTodayMarker todayMarker;
  final CalendarWeekdayLength weekdayLength;

  /// The month and year arrows in Lucide's 400 weight instead of 200.
  final bool boldNavigationIcons;
  final double navigationGap;

  /// A fixed square tap area for the arrows; null sizes them to the icon.
  final double? navigationButtonExtent;

  /// Fill of a selected day or range end; `text300` by default.
  final Color? selectedColor;

  /// The band joining a range; `elevation200` by default.
  final Color? bandColor;

  /// The today ring (`divider300`) or fill (`elevation300`).
  final Color? todayColor;

  /// Days of the neighbouring months; `text200` at 70 % by default.
  final Color? outsideDayColor;
  final TextStyle? weekdayStyle;
  final TextStyle? monthTitleStyle;
}

/// The texts a [BitcrCalendar] reads out; the app passes them translated.
class BitcrCalendarLabels {
  const BitcrCalendarLabels({
    required this.previousYear,
    required this.previousMonth,
    required this.nextMonth,
    required this.nextYear,
    required this.previousYears,
    required this.nextYears,
    required this.openMonthYear,
  });

  final String previousYear;
  final String previousMonth;
  final String nextMonth;
  final String nextYear;
  final String previousYears;
  final String nextYears;
  final String openMonthYear;
}

/// A month calendar for picking one day or a range, with month and year
/// arrows, an optional year and month grid, and optional limits.
///
/// It holds no selection of its own: the parent passes the shown [month] and
/// the [selected] day or the [rangeStart] and [rangeEnd], and is told about
/// taps through [onDayTap] and page turns through [onMonthChanged].
///
/// Days are local dates at midnight, or UTC midnight with [isUtc].
class BitcrCalendar extends StatefulWidget {
  const BitcrCalendar({
    super.key,
    required this.month,
    required this.onMonthChanged,
    required this.onDayTap,
    required this.labels,
    required this.formatDay,
    this.selected,
    this.rangeStart,
    this.rangeEnd,
    this.isRange = false,
    this.savedDate,
    this.firstDate,
    this.lastDate,
    this.isFutureNavigationDisabled = false,
    this.yearPosition = CalendarYearPosition.start,
    this.showsMonthYearPicker = true,
    this.isSwipeable = true,
    this.isUtc = false,
    this.firstDayOfWeek = DateTime.monday,
    this.now,
    this.style = const BitcrCalendarStyle(),
  });

  /// Any day of the month on screen.
  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDayTap;
  final BitcrCalendarLabels labels;

  /// A day as the app writes dates, read out for each day cell.
  final String Function(DateTime day) formatDay;

  final DateTime? selected;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final bool isRange;

  /// The value saved before the picker opened, marked with a dot.
  final DateTime? savedDate;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Keeps the arrows, swipes and grids from going past this month.
  final bool isFutureNavigationDisabled;
  final CalendarYearPosition yearPosition;

  /// Makes the month title open a year grid, then a month grid.
  final bool showsMonthYearPicker;
  final bool isSwipeable;
  final bool isUtc;
  final int firstDayOfWeek;

  /// Replaces the clock, for tests and fixed-time screens.
  final DateTime Function()? now;
  final BitcrCalendarStyle style;

  @override
  State<BitcrCalendar> createState() => _BitcrCalendarState();
}

enum _View { days, months, years }

const _yearCount = 21;

class _BitcrCalendarState extends State<BitcrCalendar> {
  var _view = _View.days;
  late int _yearAnchor;
  late int _monthsYear;

  DateTime _date(int year, int month, [int day = 1]) => widget.isUtc
      ? DateTime.utc(year, month, day)
      : DateTime(year, month, day);

  DateTime get _today {
    final now = (widget.now ?? DateTime.now)();
    final local = widget.isUtc ? now.toUtc() : now;

    return _date(local.year, local.month, local.day);
  }

  DateTime get _shownMonth => _date(widget.month.year, widget.month.month);

  int get _yearIndex => switch (widget.yearPosition) {
    CalendarYearPosition.start => 0,
    CalendarYearPosition.center => _yearCount ~/ 2,
    CalendarYearPosition.end => _yearCount - 1,
  };

  int get _latestAnchor => _today.year - (_yearCount - 1 - _yearIndex);

  bool _isDisabled(DateTime day) =>
      (widget.firstDate != null && day.isBefore(_dayOf(widget.firstDate!))) ||
      (widget.lastDate != null && day.isAfter(_dayOf(widget.lastDate!)));

  DateTime _dayOf(DateTime value) => _date(value.year, value.month, value.day);

  bool _isAfterLimit(int year, int month) {
    final first = _date(year, month);
    final lastDate = widget.lastDate;

    if (widget.isFutureNavigationDisabled &&
        first.isAfter(_date(_today.year, _today.month))) {
      return true;
    }

    return lastDate != null && first.isAfter(_dayOf(lastDate));
  }

  bool _isBeforeLimit(int year, int month) {
    final firstDate = widget.firstDate;

    return firstDate != null &&
        _date(year, month + 1, 0).isBefore(_dayOf(firstDate));
  }

  void _turn({int months = 0, int years = 0}) {
    final month = _date(_shownMonth.year + years, _shownMonth.month + months);

    widget.onMonthChanged(month);
  }

  @override
  Widget build(BuildContext context) => switch (_view) {
    _View.days => _days(context),
    _View.months => _months(context),
    _View.years => _years(context),
  };

  Widget _days(BuildContext context) {
    final colors = BitcrColors.of(context);
    final style = widget.style;
    final labels = widget.labels;
    final locale = Localizations.localeOf(context).toString();

    final month = _shownMonth;
    final canGoNextMonth = !_isAfterLimit(month.year, month.month + 1);
    final canGoNextYear = !_isAfterLimit(month.year + 1, month.month);
    final canGoPreviousMonth = !_isBeforeLimit(month.year, month.month - 1);
    final canGoPreviousYear = !_isBeforeLimit(month.year - 1, month.month);

    final weekdayFormat = style.weekdayLength == CalendarWeekdayLength.short
        ? DateFormat.E(locale)
        : DateFormat.EEEEE(locale);
    // 2024-01-01 was a Monday
    final weekdays = [
      for (var i = 0; i < 7; i++)
        weekdayFormat.format(
          DateTime(2024, 1, 1 + (widget.firstDayOfWeek - 1 + i) % 7),
        ),
    ];
    final offset = (month.weekday - widget.firstDayOfWeek) % 7;
    final firstShown = _date(month.year, month.month, 1 - offset);

    final heavy = style.boldNavigationIcons;
    final title = DateFormat.yMMMM(locale).format(month);
    final titleStyle =
        style.monthTitleStyle ??
        TextStyle(
          fontFamily: BitcrTheme.fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.5,
          color: colors.text300,
        );

    final grid = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Arrow(
              icon: heavy
                  ? LucideIcons400.chevronsLeft
                  : LucideIcons200.chevronsLeft,
              label: labels.previousYear,
              extent: style.navigationButtonExtent,
              onTap: canGoPreviousYear ? () => _turn(years: -1) : null,
            ),
            SizedBox(width: style.navigationGap),
            _Arrow(
              icon: heavy
                  ? LucideIcons400.chevronLeft
                  : LucideIcons200.chevronLeft,
              label: labels.previousMonth,
              extent: style.navigationButtonExtent,
              onTap: canGoPreviousMonth ? () => _turn(months: -1) : null,
            ),
            Expanded(
              child: Center(
                child: widget.showsMonthYearPicker
                    ? _Caption(
                        text: title,
                        style: titleStyle,
                        icon: LucideIcons600.chevronDown,
                        iconSize: 20,
                        semanticLabel: labels.openMonthYear,
                        onTap: _openYears,
                      )
                    : Text(
                        title,
                        textAlign: TextAlign.center,
                        style: titleStyle,
                      ),
              ),
            ),
            _Arrow(
              icon: heavy
                  ? LucideIcons400.chevronRight
                  : LucideIcons200.chevronRight,
              label: labels.nextMonth,
              extent: style.navigationButtonExtent,
              onTap: canGoNextMonth ? () => _turn(months: 1) : null,
            ),
            SizedBox(width: style.navigationGap),
            _Arrow(
              icon: heavy
                  ? LucideIcons400.chevronsRight
                  : LucideIcons200.chevronsRight,
              label: labels.nextYear,
              extent: style.navigationButtonExtent,
              onTap: canGoNextYear ? () => _turn(years: 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: _WeekRow(
            gap: style.columnGap,
            children: [
              for (final weekday in weekdays)
                SizedBox(
                  height: style.weekdayLength == CalendarWeekdayLength.short
                      ? 28
                      : null,
                  child: Center(
                    child: Text(
                      weekday,
                      textAlign: TextAlign.center,
                      style:
                          style.weekdayStyle ??
                          TextStyle(
                            fontFamily: BitcrTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            height: 20 / 14,
                            color: colors.text200,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: style.weekdayGap),
        for (var week = 0; week < 6; week++) ...[
          if (week > 0 && style.rowGap > 0) SizedBox(height: style.rowGap),
          _WeekRow(
            gap: style.columnGap,
            children: [
              for (var i = 0; i < 7; i++)
                _day(
                  context,
                  _date(
                    firstShown.year,
                    firstShown.month,
                    firstShown.day + week * 7 + i,
                  ),
                  month: month,
                  column: i,
                ),
            ],
          ),
        ],
      ],
    );

    if (!widget.isSwipeable) return grid;

    return _Swipe(
      onPrevious: canGoPreviousMonth ? () => _turn(months: -1) : null,
      onNext: canGoNextMonth ? () => _turn(months: 1) : null,
      child: grid,
    );
  }

  Widget _day(
    BuildContext context,
    DateTime day, {
    required DateTime month,
    required int column,
  }) {
    final colors = BitcrColors.of(context);
    final style = widget.style;

    final start = widget.rangeStart == null ? null : _dayOf(widget.rangeStart!);
    final end = widget.rangeEnd == null ? null : _dayOf(widget.rangeEnd!);
    final selected = widget.selected == null ? null : _dayOf(widget.selected!);
    final saved = widget.savedDate == null ? null : _dayOf(widget.savedDate!);

    final isDisabled = _isDisabled(day);
    final isRangeStart = widget.isRange && day == start;
    final isRangeEnd = widget.isRange && day == end;
    final isInRange =
        widget.isRange &&
        start != null &&
        end != null &&
        day.isAfter(start) &&
        day.isBefore(end);
    final hasBand =
        widget.isRange &&
        start != null &&
        end != null &&
        start != end &&
        (isRangeStart || isRangeEnd || isInRange);
    final isSelected = widget.isRange
        ? isRangeStart || isRangeEnd
        : day == selected;
    final isToday = day == _today;
    final isOutside = day.month != month.month;

    final todayColor =
        style.todayColor ??
        (style.todayMarker == CalendarTodayMarker.ring
            ? colors.divider300
            : colors.elevation300);
    final gap = style.columnGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final extent = math.min(style.dayExtent, constraints.maxWidth);
        final rowHeight = style.rowHeight ?? constraints.maxWidth;
        final radius = Radius.circular(extent / 2);

        return SizedBox(
          height: rowHeight,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (hasBand)
                Positioned(
                  top: (rowHeight - extent) / 2,
                  height: extent,
                  left: isRangeStart
                      ? constraints.maxWidth / 2
                      : column == 0
                      ? 0
                      : -gap / 2,
                  right: isRangeEnd
                      ? constraints.maxWidth / 2
                      : column == 6
                      ? 0
                      : -gap / 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: style.bandColor ?? colors.elevation200,
                      borderRadius: BorderRadius.horizontal(
                        left: !isRangeStart && column == 0
                            ? radius
                            : Radius.zero,
                        right: !isRangeEnd && column == 6
                            ? radius
                            : Radius.zero,
                      ),
                    ),
                  ),
                ),
              Semantics(
                button: true,
                selected: isSelected,
                enabled: !isDisabled,
                label: widget.formatDay(day),
                excludeSemantics: true,
                child: Opacity(
                  opacity: isDisabled ? 0.4 : 1,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: isDisabled ? null : () => widget.onDayTap(day),
                      customBorder: const CircleBorder(),
                      hoverColor: colors.elevation200,
                      child: Ink(
                        width: extent,
                        height: extent,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? style.selectedColor ?? colors.text300
                              : isToday &&
                                    style.todayMarker ==
                                        CalendarTodayMarker.fill
                              ? todayColor
                              : null,
                          border:
                              isToday &&
                                  !isSelected &&
                                  style.todayMarker == CalendarTodayMarker.ring
                              ? Border.all(color: todayColor)
                              : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                fontFamily: BitcrTheme.fontFamily,
                                fontSize: 14,
                                height: 20 / 14,
                                color: isSelected
                                    ? colors.textActive
                                    : isOutside
                                    ? style.outsideDayColor ??
                                          colors.text200.withValues(alpha: 0.7)
                                    : colors.text300,
                              ),
                            ),
                            if (day == saved)
                              Positioned(
                                bottom: 4,
                                child: Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.text300.withValues(
                                      alpha: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _months(BuildContext context) {
    final labels = widget.labels;
    final locale = Localizations.localeOf(context).toString();
    final shown = _shownMonth;
    final monthFormat = DateFormat.MMMM(locale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GridHeader(
          previousLabel: labels.previousYear,
          nextLabel: labels.nextYear,
          onPrevious: _isBeforeLimit(_monthsYear - 1, 12)
              ? null
              : () => setState(() => _monthsYear--),
          onNext: _isAfterLimit(_monthsYear + 1, 1)
              ? null
              : () => setState(() => _monthsYear++),
          caption: _Caption(
            text: DateFormat.yMMMM(locale)
                .format(_date(_monthsYear, shown.month)),
            icon: LucideIcons600.chevronUp,
            iconSize: 15,
            onTap: _openYears,
          ),
        ),
        const SizedBox(height: 8),
        _Grid(
          columns: 3,
          children: [
            for (var month = 1; month <= 12; month++)
              _GridButton(
                label: monthFormat.format(_date(_monthsYear, month)),
                isSelected: _monthsYear == shown.year && month == shown.month,
                isDisabled:
                    _isAfterLimit(_monthsYear, month) ||
                    _isBeforeLimit(_monthsYear, month),
                onTap: () {
                  widget.onMonthChanged(_date(_monthsYear, month));
                  setState(() => _view = _View.days);
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _years(BuildContext context) {
    final labels = widget.labels;
    final locale = Localizations.localeOf(context).toString();
    final shown = _shownMonth;
    final firstYear = _yearAnchor - _yearIndex;
    final lastYear = firstYear + _yearCount - 1;
    final canGoNext = !_isAfterLimit(lastYear + 1, 1);
    final canGoPrevious = !_isBeforeLimit(firstYear - 1, 12);

    void previous() => setState(() => _yearAnchor -= _yearCount);
    void next() => setState(() {
      final anchor = _yearAnchor + _yearCount;
      _yearAnchor = widget.isFutureNavigationDisabled
          ? math.min(anchor, _latestAnchor)
          : anchor;
    });

    final grid = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GridHeader(
          previousLabel: labels.previousYears,
          nextLabel: labels.nextYears,
          onPrevious: canGoPrevious ? previous : null,
          onNext: canGoNext ? next : null,
          caption: _Caption(
            text: DateFormat.y(locale).format(shown),
            icon: LucideIcons600.chevronUp,
            iconSize: 15,
            onTap: () => setState(() => _view = _View.days),
          ),
        ),
        const SizedBox(height: 8),
        _Grid(
          columns: 3,
          children: [
            for (var year = firstYear; year <= lastYear; year++)
              _GridButton(
                label: '$year',
                isSelected: year == shown.year,
                isDisabled: _isAfterLimit(year, 1) || _isBeforeLimit(year, 12),
                onTap: () {
                  widget.onMonthChanged(_date(year, shown.month));
                  setState(() {
                    _monthsYear = year;
                    _view = _View.months;
                  });
                },
              ),
          ],
        ),
      ],
    );

    if (!widget.isSwipeable) return grid;

    return _Swipe(
      onPrevious: canGoPrevious ? previous : null,
      onNext: canGoNext ? next : null,
      child: grid,
    );
  }

  void _openYears() => setState(() {
    final year = _shownMonth.year;

    _yearAnchor = widget.isFutureNavigationDisabled
        ? math.min(year, _latestAnchor)
        : year;
    _view = _View.years;
  });
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0 && gap > 0) SizedBox(width: gap),
        Expanded(child: children[i]),
      ],
    ],
  );
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var row = 0; row < children.length / columns; row++)
        Row(
          children: [
            for (final child in children.skip(row * columns).take(columns))
              Expanded(child: child),
          ],
        ),
    ],
  );
}

class _GridHeader extends StatelessWidget {
  const _GridHeader({
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
    required this.caption,
  });

  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final Widget caption;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _Arrow(
          icon: LucideIcons200.chevronLeft,
          size: 16,
          label: previousLabel,
          onTap: onPrevious,
        ),
      ),
      caption,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _Arrow(
          icon: LucideIcons200.chevronRight,
          size: 16,
          label: nextLabel,
          onTap: onNext,
        ),
      ),
    ],
  );
}

class _GridButton extends StatelessWidget {
  const _GridButton({
    required this.label,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !isDisabled,
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: isDisabled ? null : onTap,
            borderRadius: BorderRadius.circular(8),
            hoverColor: colors.elevation200,
            child: Ink(
              height: 42,
              decoration: BoxDecoration(
                color: isSelected ? colors.elevation200 : null,
                border: isSelected
                    ? Border.all(color: colors.divider100)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: BitcrTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 20 / 14,
                    color: isDisabled ? colors.text200 : colors.text300,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({
    required this.text,
    required this.icon,
    required this.iconSize,
    required this.onTap,
    this.style,
    this.semanticLabel,
  });

  final String text;
  final IconData icon;
  final double iconSize;
  final TextStyle? style;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style:
                  style ??
                  TextStyle(
                    fontFamily: BitcrTheme.fontFamily,
                    fontSize: 16,
                    height: 1.5,
                    color: colors.text300,
                  ),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: iconSize, color: colors.text300),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 20,
    this.extent,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double? extent;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      this.icon,
      size: size,
      color: BitcrColors.of(context).text300,
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? 0.3 : 1,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: extent == null
              ? icon
              : SizedBox.square(dimension: extent, child: icon),
        ),
      ),
    );
  }
}

class _Swipe extends StatefulWidget {
  const _Swipe({
    required this.onPrevious,
    required this.onNext,
    required this.child,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final Widget child;

  @override
  State<_Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<_Swipe> {
  var _distance = 0.0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: (_) => _distance = 0,
    onHorizontalDragUpdate: (details) => _distance += details.delta.dx,
    onHorizontalDragEnd: (_) {
      if (_distance > 50) {
        widget.onPrevious?.call();
      } else if (_distance < -50) {
        widget.onNext?.call();
      }
    },
    child: widget.child,
  );
}
