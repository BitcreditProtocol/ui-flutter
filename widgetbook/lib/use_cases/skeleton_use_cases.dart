import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: Skeleton)
Widget skeletonDefault(BuildContext context) =>
    const Padding(padding: EdgeInsets.all(20), child: Skeleton(height: 16));

/// A loading list row, which is how skeletons actually appear: an avatar, a
/// title line and a shorter subtitle line, with a separator under the row.
@widgetbook.UseCase(name: 'List row', type: Skeleton)
Widget skeletonListRow(BuildContext context) => const Padding(
  padding: EdgeInsets.all(20),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        spacing: 12,
        children: [
          Skeleton(width: 40, height: 40, radius: 20),
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                Skeleton(height: 14, widthFactor: 0.6),
                Skeleton(height: 12, widthFactor: 0.4),
              ],
            ),
          ),
        ],
      ),
      SizedBox(height: 16),
      Separator(),
    ],
  ),
);

@widgetbook.UseCase(name: 'Playground', type: Skeleton)
Widget skeletonPlayground(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: Skeleton(
    height: context.knobs.double.slider(
      label: 'Height',
      initialValue: 16,
      min: 4,
      max: 120,
    ),
    widthFactor: context.knobs.double.slider(
      label: 'Width factor',
      initialValue: 1,
      min: 0.1,
      max: 1,
    ),
    radius: context.knobs.double.slider(
      label: 'Radius',
      initialValue: 6,
      min: 0,
      max: 32,
    ),
  ),
);

@widgetbook.UseCase(name: 'Default', type: SkeletonLines)
Widget skeletonLinesDefault(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: SkeletonLines(
    lines: context.knobs.int.slider(
      label: 'Lines',
      initialValue: 3,
      min: 1,
      max: 8,
    ),
  ),
);

/// With the platform's reduce-motion setting on, the blocks hold still.
@widgetbook.UseCase(name: 'Reduced motion', type: Skeleton)
Widget skeletonReducedMotion(BuildContext context) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: const Padding(padding: EdgeInsets.all(20), child: SkeletonLines()),
);

/// Loading [ListRow]s, at the height the real rows will take.
@widgetbook.UseCase(name: 'Default', type: SkeletonListRows)
Widget skeletonListRowsDefault(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: SkeletonListRows(
    count: context.knobs.int.slider(
      label: 'Rows',
      initialValue: 4,
      min: 1,
      max: 10,
    ),
    subtitleLines: context.knobs.int.slider(
      label: 'Subtitle lines',
      initialValue: 1,
      min: 0,
      max: 3,
    ),
  ),
);

@widgetbook.UseCase(name: 'Default', type: SkeletonLabeledRows)
Widget skeletonLabeledRowsDefault(BuildContext context) => const Padding(
  padding: EdgeInsets.all(20),
  child: SkeletonLabeledRows(count: 6),
);
