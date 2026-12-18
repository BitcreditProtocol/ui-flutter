import 'package:bitcr_ui/src/core/bitcr_card.dart';
import 'package:bitcr_ui/src/core/list_row.dart';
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

/// [lines] lines of loading text, [gap] apart; the last of several lines
/// stops at [lastLineWidthFactor], the way a paragraph ends short.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({
    super.key,
    this.lines = 3,
    this.lineHeight = 14,
    this.gap = 12,
    this.lastLineWidthFactor = 0.6,
  });

  final int lines;
  final double lineHeight;
  final double gap;
  final double lastLineWidthFactor;

  @override
  Widget build(BuildContext context) => SkeletonStack(
    gap: gap,
    children: [
      for (var index = 0; index < lines; index++)
        Skeleton(
          height: lineHeight,
          widthFactor: index == lines - 1 && lines > 1
              ? lastLineWidthFactor
              : null,
        ),
    ],
  );
}

/// One line of loading text: a block 60% of [lineHeight] tall, centred in a
/// line box of [lineHeight], so it takes the height the real text will.
/// Without a [width] it spans the line.
class SkeletonText extends StatelessWidget {
  const SkeletonText({super.key, this.lineHeight = 20, this.width});

  final double lineHeight;
  final double? width;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: lineHeight,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Skeleton(width: width, height: (lineHeight * 0.6).roundToDouble()),
    ),
  );
}

/// [count] label/value rows, the label column [labelWidth] wide: the loading
/// shape of a details table.
class SkeletonLabeledRows extends StatelessWidget {
  const SkeletonLabeledRows({
    super.key,
    this.count = 8,
    this.labelWidth = 180,
    this.gap = 12,
  });

  final int count;
  final double labelWidth;
  final double gap;

  @override
  Widget build(BuildContext context) => SkeletonStack(
    gap: gap,
    children: [
      for (var index = 0; index < count; index++)
        Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: const SkeletonText(lineHeight: 18, width: 96),
            ),
            const Expanded(child: SkeletonText(width: 200)),
          ],
        ),
    ],
  );
}

/// [count] loading [ListRow]s at the rows' own height: a title line,
/// [subtitleLines] subtitle lines and a trailing block, each row over a
/// hairline, with one more above the first.
class SkeletonListRows extends StatelessWidget {
  const SkeletonListRows({super.key, this.count = 6, this.subtitleLines = 1});

  final int count;
  final int subtitleLines;

  @override
  Widget build(BuildContext context) {
    final rule = BitcrColors.of(context).divider50;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Separator(color: rule),
        for (var index = 0; index < count; index++)
          ListRow(
            title: const SkeletonText(lineHeight: 24, width: 240),
            subtitle: subtitleLines == 0
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var line = 0; line < subtitleLines; line++)
                        const SkeletonText(lineHeight: 18, width: 180),
                    ],
                  ),
            trailing: const Skeleton(width: 64, height: 14),
          ),
      ],
    );
  }
}
