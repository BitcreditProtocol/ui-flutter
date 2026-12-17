import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:material_ui/material_ui.dart';

/// The bordered surface that groups content: a filled box with a hairline
/// border and rounded corners.
///
/// The defaults are the common card (`elevation200` fill, `divider50` border,
/// [BitcrRadius.md]); a call site only names what differs.
class BitcrCard extends StatelessWidget {
  const BitcrCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.radius = BitcrRadius.md,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? colors.elevation200,
        border: Border.all(color: borderColor ?? colors.divider50),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
