import 'package:bitcr_ui/src/core/backup_dot.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

/// One destination in a [BottomNavigation].
///
/// [color] paints the icon and label in that color whether or not the tab is
/// active, for a destination that should stand out from the rest, such as a
/// create action. Without it the tab follows the active/inactive text colors.
///
/// [iconWidget] replaces the plain [icon] for a destination drawn its own way,
/// such as a filled create button; it should be 24 px like the icons.
class NavItem {
  const NavItem({
    required this.label,
    this.icon,
    this.iconWidget,
    this.showBadge = false,
    this.color,
  }) : assert(icon != null || iconWidget != null);

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final bool showBadge;
  final Color? color;
}

/// The app's bottom tab bar: evenly spaced icon-and-label destinations over a
/// top-bordered surface, with the safe-area inset handled.
///
/// Entirely driven by [items] — the bar knows nothing about routes, so the app
/// maps [onTap] to whatever navigation it uses.
class BottomNavigation extends StatelessWidget {
  const BottomNavigation({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final bottomPadding = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 0.0,
      TargetPlatform.macOS => 10.0,
      _ => isTablet ? 0.0 : 5.0,
    };

    return SafeArea(
      top: false,
      left: false,
      right: false,
      maintainBottomViewPadding: true,
      child: Container(
        padding: EdgeInsets.only(bottom: bottomPadding, top: 14),
        decoration: BoxDecoration(
          color: colors.elevation50,
          border: Border(top: BorderSide(color: colors.divider100)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final (index, item) in items.indexed)
              Expanded(
                child: _NavigationButton(
                  label: item.label,
                  icon: item.icon,
                  iconWidget: item.iconWidget,
                  isActive: index == currentIndex,
                  showBadge: item.showBadge,
                  color: item.color,
                  onPressed: () => onTap(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.label,
    this.icon,
    this.iconWidget,
    this.onPressed,
    this.isActive = false,
    this.showBadge = false,
    this.color,
  });

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool showBadge;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final decorationColor =
        color ?? (isActive ? colors.text300 : colors.text200);

    return Semantics(
      button: true,
      selected: isActive,
      child: GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: Column(
          spacing: 4,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                iconWidget ?? Icon(icon, size: 24, color: decorationColor),
                if (showBadge)
                  const Positioned(top: -2, right: -4, child: BackupDot()),
              ],
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: decorationColor,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
