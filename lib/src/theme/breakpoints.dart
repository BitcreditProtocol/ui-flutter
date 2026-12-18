/// Layout widths at which a screen rearranges, compared against the width a
/// [LayoutBuilder] gives it (`constraints.maxWidth >= BitcrBreakpoints.lg`).
///
/// They are thresholds for changing the arrangement, not content widths: a
/// form or a dialog that stops growing at some width keeps its own literal.
abstract final class BitcrBreakpoints {
  /// Below this, pairs that sit side by side stack into one column.
  static const double sm = 420;

  /// From here a heading row fits its title and actions on one line, and a
  /// search field its filters.
  static const double md = 640;

  /// From here content splits into two columns.
  static const double lg = 900;

  /// The desktop layout: a sidebar, cards beside each other, inline filters.
  static const double xl = 1024;
}
