import 'package:bitcr_ui/src/core/bitcr_card.dart';
import 'package:bitcr_ui/src/core/separator.dart';
import 'package:bitcr_ui/src/core/skeleton.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:material_ui/material_ui.dart';

/// Cuts a skeleton taller than the space it is in, instead of overflowing.
class SkeletonClip extends StatelessWidget {
  const SkeletonClip({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const NeverScrollableScrollPhysics(),
    child: child,
  );
}

/// Skeletons in a column with [gap] between them; [isClipped] cuts a list
/// that is longer than the screen instead of overflowing.
class SkeletonStack extends StatelessWidget {
  const SkeletonStack({
    super.key,
    required this.gap,
    required this.children,
    this.isClipped = false,
  });

  final double gap;
  final List<Widget> children;
  final bool isClipped;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          child,
        ],
      ],
    );

    return isClipped ? SkeletonClip(child: column) : column;
  }
}

/// The loading shape of a profile: a round picture, a name, an optional
/// subtitle and a card of [rows] properties.
class SkeletonProfile extends StatelessWidget {
  const SkeletonProfile({
    super.key,
    required this.rows,
    required this.hasSubtitle,
  });

  final int rows;
  final bool hasSubtitle;

  @override
  Widget build(BuildContext context) {
    final color = BitcrColors.of(context).elevation200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Skeleton(width: 64, height: 64, radius: 32, color: color),
            const SizedBox(height: 16),
            Skeleton(height: 20, widthFactor: 1 / 2, color: color),
            if (hasSubtitle) ...[
              const SizedBox(height: 16),
              Skeleton(height: 12, widthFactor: 1 / 3, color: color),
            ],
          ],
        ),
        const SizedBox(height: 16),
        SkeletonPropertiesCard(rows: rows),
      ],
    );
  }
}

/// A bordered card of [rows] skeleton lines between separators.
class SkeletonPropertiesCard extends StatelessWidget {
  const SkeletonPropertiesCard({super.key, required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return BitcrCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      color: Colors.transparent,
      borderColor: colors.divider75,
      radius: BitcrRadius.lg,
      child: SkeletonStack(
        gap: 24,
        children: [
          for (var index = 0; index < rows; index++) ...[
            if (index > 0) const Separator(),
            Skeleton(height: 40, color: colors.elevation200),
          ],
        ],
      ),
    );
  }
}
