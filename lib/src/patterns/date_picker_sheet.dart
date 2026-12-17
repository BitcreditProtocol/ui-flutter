import 'dart:math' as math;

import 'package:bitcr_ui/src/core/button.dart';
import 'package:bitcr_ui/src/navigation/tab_switch.dart';
import 'package:bitcr_ui/src/patterns/calendar.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:material_ui/material_ui.dart';

/// The texts of a [BitcrDatePickerSheet], translated by the app.
class BitcrDatePickerLabels {
  const BitcrDatePickerLabels({
    required this.calendar,
    required this.close,
    required this.back,
    required this.selectedDate,
    required this.cancel,
    required this.confirm,
    required this.rangeTitle,
    required this.rangeStart,
    required this.rangeEnd,
    this.time = 'Time',
  });

  final BitcrCalendarLabels calendar;
  final String close;
  final String back;
  final String selectedDate;
  final String cancel;
  final String confirm;
  final String rangeTitle;
  final String rangeStart;
  final String rangeEnd;
  final String time;
}

/// A one-tap answer offered above the calendar: "+30" days for a due date,
/// "Last 7 days" for a range. The app works out [start] and [end] from today.
class CalendarQuickAction {
  const CalendarQuickAction({
    required this.label,
    required this.start,
    this.end,
  });

  final String label;
  final DateTime start;
  final DateTime? end;
}

/// A choice shown as a [TabSwitch] above a range, such as whether the range
/// filters by issue or maturity date.
class CalendarSegments {
  const CalendarSegments({
    required this.title,
    required this.labels,
    this.initialIndex = 0,
  });

  final String title;
  final List<String> labels;
  final int initialIndex;
}

/// What a [BitcrDatePickerSheet] confirms: the day (with its time when
/// asked for), the range end for a range, and the chosen segment.
class BitcrDateSelection {
  const BitcrDateSelection({required this.start, this.end, this.segment});

  final DateTime start;
  final DateTime? end;
  final int? segment;
}

/// The content of a date or date range picker sheet: a header, the
/// [BitcrCalendar], and cancel and confirm buttons. It pops a
/// [BitcrDateSelection] on confirm and nothing on cancel.
///
/// The app puts it in its own sheet or drawer, so each keeps the frame it
/// already has; [showBitcrDatePicker] is the plain bottom drawer.
///
/// In single mode, paging through months moves the draft day along, so the
/// confirmed day is the one on screen. In range mode the two boxes pick which
/// end the next tap sets.
class BitcrDatePickerSheet extends StatefulWidget {
  const BitcrDatePickerSheet({
    super.key,
    required this.labels,
    required this.formatDate,
    this.isRange = false,
    this.value,
    this.rangeStart,
    this.rangeEnd,
    this.firstDate,
    this.lastDate,
    this.isFutureNavigationDisabled = false,
    this.yearPosition = CalendarYearPosition.start,
    this.quickActions = const [],
    this.segments,
    this.withTime = false,
    this.isUtc = false,
    this.now,
    this.style = const BitcrCalendarStyle(),
    this.buttonSize = ButtonSize.medium,
  });

  final BitcrDatePickerLabels labels;

  /// A date as the app writes dates, for the header and the day cells.
  final String Function(DateTime date) formatDate;
  final bool isRange;
  final DateTime? value;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool isFutureNavigationDisabled;
  final CalendarYearPosition yearPosition;
  final List<CalendarQuickAction> quickActions;
  final CalendarSegments? segments;

  /// Adds hour and minute pickers to a single date.
  final bool withTime;
  final bool isUtc;
  final DateTime Function()? now;
  final BitcrCalendarStyle style;
  final ButtonSize buttonSize;

  @override
  State<BitcrDatePickerSheet> createState() => _BitcrDatePickerSheetState();
}

class _BitcrDatePickerSheetState extends State<BitcrDatePickerSheet> {
  late DateTime? _start = _dayOrNull(
    widget.isRange ? widget.rangeStart : widget.value,
  );
  late DateTime? _end = _dayOrNull(widget.rangeEnd);
  late var _hour = widget.value?.hour ?? 0;
  late var _minute = widget.value?.minute ?? 0;
  late var _segment = widget.segments?.initialIndex ?? 0;
  late DateTime _month = _start ?? _today;
  var _isFocusOnEnd = false;

  DateTime _date(int year, int month, [int day = 1]) => widget.isUtc
      ? DateTime.utc(year, month, day)
      : DateTime(year, month, day);

  DateTime? _dayOrNull(DateTime? value) =>
      value == null ? null : _date(value.year, value.month, value.day);

  DateTime get _today {
    final now = (widget.now ?? DateTime.now)();
    final local = widget.isUtc ? now.toUtc() : now;

    return _date(local.year, local.month, local.day);
  }

  bool _isDisabled(DateTime day) {
    final first = _dayOrNull(widget.firstDate);
    final last = _dayOrNull(widget.lastDate);

    return (first != null && day.isBefore(first)) ||
        (last != null && day.isAfter(last));
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final start = _start;
    final end = _end;

    final canConfirm =
        start != null &&
        !_isDisabled(start) &&
        !(widget.isRange && end != null && _isDisabled(end));

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.isRange)
              ..._rangeHeader(context)
            else
              ..._singleHeader(context),
            const SizedBox(height: 24),
            BitcrCalendar(
              month: _month,
              onMonthChanged: _turnTo,
              onDayTap: _select,
              labels: labels.calendar,
              formatDay: widget.formatDate,
              isRange: widget.isRange,
              selected: widget.isRange ? null : start,
              rangeStart: widget.isRange ? start : null,
              rangeEnd: widget.isRange ? end : null,
              savedDate: widget.isRange ? null : widget.value,
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              isFutureNavigationDisabled: widget.isFutureNavigationDisabled,
              yearPosition: widget.yearPosition,
              isUtc: widget.isUtc,
              now: widget.now,
              style: widget.style,
            ),
            if (widget.withTime && !widget.isRange) ...[
              const SizedBox(height: 16),
              _timeRow(context),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Button(
                    variant: ButtonVariant.outline,
                    buttonSize: widget.buttonSize,
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(labels.cancel),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Button(
                    buttonSize: widget.buttonSize,
                    disabled: !canConfirm,
                    onPressed: canConfirm ? _confirm : null,
                    child: Text(labels.confirm),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _singleHeader(BuildContext context) {
    final colors = BitcrColors.of(context);
    final shown = _start ?? _dayOrNull(widget.value);

    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: _RoundButton(
          label: widget.labels.close,
          onTap: () => Navigator.of(context).pop(),
        ),
      ),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: Text(
              widget.labels.selectedDate,
              style: TextStyle(
                fontFamily: BitcrTheme.fontFamily,
                fontSize: 12,
                height: 16 / 12,
                color: colors.text200,
              ),
            ),
          ),
          for (final (index, action) in widget.quickActions.indexed) ...[
            if (index > 0) const SizedBox(width: 2),
            _QuickActionButton(
              label: action.label,
              onTap: () => _applyQuickAction(action),
            ),
          ],
        ],
      ),
      const SizedBox(height: 4),
      Text(
        shown == null ? '-' : widget.formatDate(shown),
        style: TextStyle(
          fontFamily: BitcrTheme.fontFamily,
          fontSize: 16,
          height: 1.5,
          color: colors.text300,
        ),
      ),
    ];
  }

  List<Widget> _rangeHeader(BuildContext context) {
    final colors = BitcrColors.of(context);
    final labels = widget.labels;
    final segments = widget.segments;

    Widget box({required bool isEnd}) {
      final value = isEnd ? _end : _start;
      final isFocused = _isFocusOnEnd == isEnd;

      return Expanded(
        flex: 4,
        child: Semantics(
          button: true,
          selected: isFocused,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _isFocusOnEnd = isEnd),
            child: Container(
              height: 42,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.elevation200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isFocused ? colors.brand200 : colors.divider75,
                ),
              ),
              child: Text(
                value == null
                    ? (isEnd ? labels.rangeEnd : labels.rangeStart)
                    : widget.formatDate(value),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: BitcrTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 20 / 14,
                  color: value == null ? colors.text200 : colors.text300,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return [
      Row(
        children: [
          _RoundButton(
            label: labels.back,
            icon: LucideIcons200.chevronLeft,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              labels.rangeTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: BitcrTheme.fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: colors.text300,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      if (segments != null) ...[
        const SizedBox(height: 24),
        Text(
          segments.title,
          style: TextStyle(
            fontFamily: BitcrTheme.fontFamily,
            fontSize: 12,
            height: 16 / 12,
            color: colors.text200,
          ),
        ),
        const SizedBox(height: 8),
        TabSwitch(
          selectedIndex: _segment,
          onTap: (index) => setState(() => _segment = index),
          items: [
            for (final label in segments.labels) TabSwitchItem(label: label),
          ],
        ),
      ],
      if (widget.quickActions.isNotEmpty) ...[
        const SizedBox(height: 16),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final action in widget.quickActions)
              _QuickActionButton(
                label: action.label,
                onTap: () => _applyQuickAction(action),
              ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      Row(
        children: [
          box(isEnd: false),
          Expanded(
            child: Icon(
              LucideIcons200.arrowRight,
              size: 20,
              color: colors.text200,
            ),
          ),
          box(isEnd: true),
        ],
      ),
    ];
  }

  Widget _timeRow(BuildContext context) {
    final colors = BitcrColors.of(context);
    final style = TextStyle(
      fontFamily: BitcrTheme.fontFamily,
      fontSize: 14,
      height: 20 / 14,
      color: colors.text300,
    );

    Widget picker(int value, int count, ValueChanged<int> onChanged) =>
        DropdownButton<int>(
          value: value,
          isDense: true,
          underline: const SizedBox.shrink(),
          dropdownColor: colors.elevation50,
          style: style,
          iconEnabledColor: colors.text300,
          items: [
            for (var i = 0; i < count; i++)
              DropdownMenuItem(
                value: i,
                child: Text(i.toString().padLeft(2, '0')),
              ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => onChanged(value));
          },
        );

    return Row(
      children: [
        Expanded(
          child: Text(
            widget.labels.time,
            style: style.copyWith(color: colors.text200),
          ),
        ),
        picker(_hour, 24, (value) => _hour = value),
        Text(' : ', style: style),
        picker(_minute, 60, (value) => _minute = value),
      ],
    );
  }

  void _turnTo(DateTime month) => setState(() {
    _month = month;

    if (widget.isRange) {
      if (_isFocusOnEnd) {
        _end = _sameDayIn(month, _end);
      } else {
        _start = _sameDayIn(month, _start);
      }
    } else {
      _start = _sameDayIn(month, _start);
    }
  });

  DateTime _sameDayIn(DateTime month, DateTime? day) {
    final lastDay = _date(month.year, month.month + 1, 0).day;

    return _date(month.year, month.month, math.min(day?.day ?? 1, lastDay));
  }

  void _select(DateTime day) => setState(() {
    _month = day;

    if (!widget.isRange) {
      _start = day;

      return;
    }

    final start = _start;
    final end = _end;

    if (!_isFocusOnEnd) {
      _start = day;
      _end = end != null && !day.isAfter(end) ? end : null;
    } else {
      final from = start ?? day;

      if (day.isBefore(from)) {
        _start = day;
        _end = from;
      } else {
        _start = from;
        _end = day;
      }
    }

    _isFocusOnEnd = !_isFocusOnEnd;
  });

  void _applyQuickAction(CalendarQuickAction action) => setState(() {
    _start = _dayOrNull(action.start);
    _end = _dayOrNull(action.end);
    _month = action.start;
  });

  void _confirm() {
    final start = _start;

    if (start == null) return;

    final withTime = widget.withTime && !widget.isRange
        ? (widget.isUtc
              ? DateTime.utc(start.year, start.month, start.day, _hour, _minute)
              : DateTime(start.year, start.month, start.day, _hour, _minute))
        : start;

    Navigator.of(context).pop(
      BitcrDateSelection(
        start: withTime,
        end: widget.isRange ? _end ?? start : null,
        segment: widget.segments == null ? null : _segment,
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.onTap,
    this.icon = LucideIcons200.x,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.elevation200,
              border: Border.all(color: colors.divider100),
            ),
            child: Icon(icon, size: 20, color: colors.text300),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Material(
      color: colors.elevation200.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: BitcrTheme.fontFamily,
              color: colors.text300,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a [BitcrDatePickerSheet] in the standard bottom drawer and resolves
/// to the confirmed selection, or null when cancelled.
Future<BitcrDateSelection?> showBitcrDatePicker(
  BuildContext context, {
  required BitcrDatePickerSheet sheet,
}) => showModalBottomSheet<BitcrDateSelection>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  backgroundColor: BitcrColors.of(context).elevation50,
  builder: (_) => sheet,
);
