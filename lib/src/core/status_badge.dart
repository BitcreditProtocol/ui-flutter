import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:material_ui/material_ui.dart';

/// What a status means, which sets the badge's color and default icon.
enum StatusTone { neutral, success, warning, error }

/// A small label for the state of something, such as "Accepted" or
/// "Payment pending": an icon and the label in the [tone]'s color on a
/// filled background.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;

  /// Replaces the [tone]'s default icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    final (defaultIcon, color) = switch (tone) {
      StatusTone.neutral => (LucideIcons200.triangleAlert, colors.text200),
      StatusTone.success => (LucideIcons200.check, colors.signalSuccess),
      StatusTone.warning => (LucideIcons200.triangleAlert, colors.signalAlert),
      StatusTone.error => (LucideIcons200.x, colors.signalError),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: colors.elevation200,
        borderRadius: BorderRadius.circular(BitcrRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? defaultIcon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            softWrap: false,
            style: TextStyle(
              fontFamily: BitcrTheme.fontFamily,
              fontSize: 12,
              height: 1.5,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
