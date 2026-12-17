import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// A body long enough to scroll: the fades and the arrow come and go as you
/// scroll, and the last row stops clear of the bottom edge.
@widgetbook.UseCase(name: 'Long content', type: ScrollablePage)
Widget scrollablePageLong(BuildContext context) {
  final colors = BitcrColors.of(context);

  return ScrollablePage(
    padding: const EdgeInsets.symmetric(horizontal: BitcrSpacing.xl),
    spacing: BitcrSpacing.md,
    scrollHintSemanticLabel: 'Scroll to the end',
    children: [
      for (var i = 1; i <= 30; i++)
        Text(
          'Row $i',
          style: context.bitcrText.textMdRegular(color: colors.text300),
        ),
    ],
  );
}

/// Pull down to refresh; the spinner stays for as long as the refresh takes.
@widgetbook.UseCase(name: 'Pull to refresh', type: ScrollablePage)
Widget scrollablePageRefresh(BuildContext context) => ScrollablePage(
  padding: const EdgeInsets.all(BitcrSpacing.xl),
  onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
  children: [
    Text(
      'Pull down',
      textAlign: TextAlign.center,
      style: context.bitcrText.textMdMedium(
        color: BitcrColors.of(context).text300,
      ),
    ),
  ],
);

/// The empty state in place of the content, at the anchored height, and still
/// pullable.
@widgetbook.UseCase(name: 'Empty state', type: ScrollablePage)
Widget scrollablePageEmpty(BuildContext context) => ScrollablePage(
  onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
  emptyState: const EmptyState(
    asset: 'assets/images/no_payments.png',
    title: 'No payments yet',
    subtitle: 'Your payments will be listed here once you make one.',
  ),
  showScrollHint: context.knobs.boolean(
    label: 'Scroll hint',
    initialValue: true,
  ),
);
