import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

/// A date and a time on one line, or on two — the date over the time — when
/// the line is too wide for its parent. Each line shrinks to fit rather than
/// wrapping mid-date.
///
/// The app passes the parts already formatted: [date], [time], and the
/// one-line form [joined] when that is more than the two with a space between
/// (`12 Jan 2026 at 14:30`). Nothing is split out of a formatted string, so
/// the result is right in every locale. [DateTimeText.dateTime] formats a
/// [DateTime] itself, through `intl` in the app's locale.
///
/// Under a [DateTimeTextGroup], one text going to two lines takes all the
/// others in the group with it, so a column of dates stays uniform.
class DateTimeText extends StatefulWidget {
  const DateTimeText({
    super.key,
    required String this.date,
    this.time,
    this.joined,
    this.style,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  }) : value = null,
       locale = null,
       datePattern = defaultDatePattern,
       timePattern = defaultTimePattern;

  /// Formats [value] with [datePattern] and [timePattern] — `intl` patterns
  /// or skeletons — in [locale], or the app's locale without one. A locale
  /// whose date symbols the app hasn't loaded falls back to `intl`'s default.
  const DateTimeText.dateTime(
    DateTime this.value, {
    super.key,
    this.locale,
    this.datePattern = defaultDatePattern,
    this.timePattern = defaultTimePattern,
    this.style,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  }) : date = null,
       time = null,
       joined = null;

  /// The formatted date, time and one-line form; null when [value] is set.
  final String? date;
  final String? time;
  final String? joined;

  /// The moment to format, for [DateTimeText.dateTime].
  final DateTime? value;

  final String? locale;
  final String datePattern;
  final String timePattern;

  final TextStyle? style;

  /// Where the two lines line up with each other, and where a shrunken line
  /// sits. Defaults to the end, for a value in a label–value row.
  final CrossAxisAlignment crossAxisAlignment;

  static const String defaultDatePattern = DateFormat.YEAR_ABBR_MONTH_DAY;
  static const String defaultTimePattern = DateFormat.HOUR_MINUTE;

  /// [value] split into its date and time parts in [locale], as
  /// [DateTimeText.dateTime] shows it.
  static ({String date, String time}) format(
    DateTime value, {
    String? locale,
    String datePattern = defaultDatePattern,
    String timePattern = defaultTimePattern,
  }) {
    String apply(String pattern) {
      try {
        return DateFormat(pattern, locale).format(value);
      } catch (_) {
        return DateFormat(pattern).format(value);
      }
    }

    return (date: apply(datePattern), time: apply(timePattern));
  }

  @override
  State<DateTimeText> createState() => _DateTimeTextState();
}

class _DateTimeTextState extends State<DateTimeText> {
  _DateTimeTextGroupState? _group;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = DateTimeTextGroup._maybeOf(context);
    if (!identical(group, _group)) {
      _group?._remove(this);
      _group = group;
    }
  }

  @override
  void dispose() {
    _group?._remove(this);
    super.dispose();
  }

  ({String date, String? time, String joined}) _parts(BuildContext context) {
    if (widget.value case final value?) {
      final (:date, :time) = DateTimeText.format(
        value,
        locale:
            widget.locale ?? Localizations.maybeLocaleOf(context)?.toString(),
        datePattern: widget.datePattern,
        timePattern: widget.timePattern,
      );
      return (date: date, time: time, joined: '$date $time');
    }

    final date = widget.date!;
    final time = widget.time;

    return (
      date: date,
      time: time,
      joined: widget.joined ?? (time == null ? date : '$date $time'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (:date, :time, :joined) = _parts(context);
    final style = widget.style;
    final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final textDirection = Directionality.of(context);
    final groupSplits = DateTimeTextGroup._splitsOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final needsSplit =
            time != null &&
            _singleLineWidth(
                  joined,
                  effectiveStyle,
                  textScaler,
                  textDirection,
                ) >
                constraints.maxWidth;
        _group?._report(this, needsSplit);

        if (time == null || !(needsSplit || groupSplits)) {
          return _line(joined, style);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.crossAxisAlignment,
          children: [_line(date, style), _line(time, style)],
        );
      },
    );
  }

  Widget _line(String text, TextStyle? style) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: switch (widget.crossAxisAlignment) {
      CrossAxisAlignment.start => AlignmentDirectional.centerStart,
      CrossAxisAlignment.center => AlignmentDirectional.center,
      _ => AlignmentDirectional.centerEnd,
    },
    child: Text(
      text,
      style: style,
      maxLines: 1,
      softWrap: false,
      textAlign: switch (widget.crossAxisAlignment) {
        CrossAxisAlignment.start => TextAlign.start,
        CrossAxisAlignment.center => TextAlign.center,
        _ => TextAlign.end,
      },
    ),
  );

  static double _singleLineWidth(
    String text,
    TextStyle style,
    TextScaler textScaler,
    TextDirection textDirection,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// Makes every [DateTimeText] below it go to two lines as soon as one of them
/// has to, so the dates in a details card don't mix one- and two-line forms.
class DateTimeTextGroup extends StatefulWidget {
  const DateTimeTextGroup({super.key, required this.child});

  final Widget child;

  static _DateTimeTextGroupState? _maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_DateTimeTextGroupScope>()?.group;

  static bool _splitsOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_DateTimeTextGroupScope>()
          ?.splits ??
      false;

  @override
  State<DateTimeTextGroup> createState() => _DateTimeTextGroupState();
}

class _DateTimeTextGroupState extends State<DateTimeTextGroup> {
  final Set<_DateTimeTextState> _tooWide = {};
  bool _splits = false;
  bool _updateScheduled = false;

  void _report(_DateTimeTextState member, bool needsSplit) {
    final changed = needsSplit ? _tooWide.add(member) : _tooWide.remove(member);
    if (changed) _scheduleUpdate();
  }

  void _remove(_DateTimeTextState member) {
    if (_tooWide.remove(member)) _scheduleUpdate();
  }

  // Reports arrive during layout, where setState is not allowed; settle the
  // group's answer once the frame is done.
  void _scheduleUpdate() {
    if (_updateScheduled) return;
    _updateScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      if (!mounted) return;
      final splits = _tooWide.isNotEmpty;
      if (splits != _splits) setState(() => _splits = splits);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => _DateTimeTextGroupScope(
    group: this,
    splits: _splits,
    child: widget.child,
  );
}

class _DateTimeTextGroupScope extends InheritedWidget {
  const _DateTimeTextGroupScope({
    required this.group,
    required this.splits,
    required super.child,
  });

  final _DateTimeTextGroupState group;
  final bool splits;

  @override
  bool updateShouldNotify(_DateTimeTextGroupScope oldWidget) =>
      splits != oldWidget.splits || group != oldWidget.group;
}
