import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// A section of tappable rows under a header, the way a list screen groups
/// them by date.
@widgetbook.UseCase(name: 'Section of rows', type: ListRow)
Widget listRowSection(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ListSectionHeader(title: 'Today', size: ListSectionHeaderSize.md),
      for (var index = 1; index <= 3; index++)
        ListRow(
          title: Text('Quote $index'),
          subtitle: Text('$index hours ago'),
          trailing: const StatusBadge(label: 'Pending'),
          onTap: () {},
        ),
    ],
  ),
);

@widgetbook.UseCase(name: 'Playground', type: ListRow)
Widget listRowPlayground(BuildContext context) => Padding(
  padding: const EdgeInsets.all(20),
  child: ListRow(
    leading: context.knobs.boolean(label: 'Leading')
        ? const Icon(LucideIcons300.fileText)
        : null,
    title: Text(context.knobs.string(label: 'Title', initialValue: 'Quote')),
    subtitle: context.knobs.boolean(label: 'Subtitle', initialValue: true)
        ? const Text('2 hours ago')
        : null,
    trailing: context.knobs.boolean(label: 'Trailing', initialValue: true)
        ? const Icon(LucideIcons300.chevronRight)
        : null,
    divider: context.knobs.boolean(label: 'Divider', initialValue: true),
    onTap: () {},
  ),
);

@widgetbook.UseCase(name: 'Sizes', type: ListSectionHeader)
Widget listSectionHeaderSizes(BuildContext context) => const Padding(
  padding: EdgeInsets.all(20),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 32,
    children: [
      ListSectionHeader(title: 'A'),
      ListSectionHeader(title: 'Today', size: ListSectionHeaderSize.md),
      ListSectionHeader(
        title: 'Keys (no divider)',
        size: ListSectionHeaderSize.md,
        divider: false,
      ),
    ],
  ),
);
