/// How long the standard animations run, so the same kind of motion takes
/// the same time everywhere.
abstract final class BitcrDurations {
  /// A colour or border change, a checkbox tick.
  static const fast = Duration(milliseconds: 150);

  /// A view sliding or growing in: a selection mode, a tab page.
  static const normal = Duration(milliseconds: 250);

  /// A larger move across the screen, such as a sheet or a page.
  static const slow = Duration(milliseconds: 400);
}
