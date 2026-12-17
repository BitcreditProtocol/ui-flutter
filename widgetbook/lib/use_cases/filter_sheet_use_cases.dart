import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The body of a modal sheet, drawn in place so its layout can be reviewed.
Widget _inSheet(BuildContext context, Widget child) => Align(
  alignment: Alignment.bottomCenter,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: BitcrColors.of(context).elevation50,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(BitcrRadius.xxl),
      ),
    ),
    child: child,
  ),
);

/// A full filter sheet, wired up: chip sections, one of them a two-column
/// grid, and Reset/Apply that only come alive once something changed.
@widgetbook.UseCase(name: 'Chip sheet', type: FilterSheet)
Widget filterSheetChips(BuildContext context) => const _ChipSheetDemo();

class _ChipSheetDemo extends StatefulWidget {
  const _ChipSheetDemo();

  @override
  State<_ChipSheetDemo> createState() => _ChipSheetDemoState();
}

class _ChipSheetDemoState extends State<_ChipSheetDemo> {
  static const _statuses = ['Pending', 'Paid', 'Expired', 'Rejected'];
  static const _ranges = ['7 days', '30 days', '90 days'];

  var _status = <String>{};
  String? _range;

  bool get _isDefault => _status.isEmpty && _range == null;

  @override
  Widget build(BuildContext context) => _inSheet(
    context,
    FilterSheet(
      title: 'Filters',
      closeSemanticLabel: 'Close',
      onClose: () {},
      sections: [
        FilterChipSection(
          title: 'Status',
          columns: 2,
          chips: [
            for (final status in _statuses)
              FilterChipButton(
                label: status,
                selected: _status.contains(status),
                onTap: () => setState(
                  () => _status = _status.contains(status)
                      ? ({..._status}..remove(status))
                      : {..._status, status},
                ),
              ),
          ],
        ),
        FilterChipSection(
          title: 'Date range',
          chips: [
            for (final range in _ranges)
              FilterChipButton(
                label: range,
                selected: _range == range,
                onTap: () => setState(() => _range = range),
              ),
          ],
          footer: FilterChipButton(
            label: 'Custom range',
            selected: false,
            onTap: () {},
          ),
        ),
      ],
      actions: FilterActionBar(
        resetLabel: 'Reset',
        onReset: () => setState(() {
          _status = {};
          _range = null;
        }),
        canReset: !_isDefault,
        hideResetWhenUnavailable: true,
        applyLabel: 'Apply',
        onApply: () {},
        canApply: !_isDefault,
      ),
    ),
  );
}

/// A drill-down page of radio rows, the shape of a sort or a single-choice
/// filter.
@widgetbook.UseCase(name: 'Radio page', type: FilterRadioOption)
Widget filterRadioPage(BuildContext context) => const _RadioPageDemo();

class _RadioPageDemo extends StatefulWidget {
  const _RadioPageDemo();

  @override
  State<_RadioPageDemo> createState() => _RadioPageDemoState();
}

class _RadioPageDemoState extends State<_RadioPageDemo> {
  static const _options = [
    'Newest first',
    'Oldest first',
    'Largest first',
    'Smallest first',
  ];

  var _selected = _options.first;

  @override
  Widget build(BuildContext context) => _inSheet(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterPageHeader(
          title: 'Sort',
          backSemanticLabel: 'Back',
          onBack: () {},
        ),
        const SizedBox(height: BitcrSpacing.sm),
        const Separator(),
        for (final option in _options) ...[
          FilterRadioOption(
            label: option,
            selected: option == _selected,
            onTap: () => setState(() => _selected = option),
          ),
          const Separator(),
        ],
        FilterActionBar(
          resetLabel: 'Reset all',
          onReset: () => setState(() => _selected = _options.first),
          applyLabel: 'Apply',
          onApply: () {},
        ),
      ],
    ),
  );
}

/// Option rows that open a filter's page, and checkbox rows for a
/// multi-choice filter.
@widgetbook.UseCase(name: 'Rows', type: FilterOptionRow)
Widget filterRows(BuildContext context) => const _RowsDemo();

class _RowsDemo extends StatefulWidget {
  const _RowsDemo();

  @override
  State<_RowsDemo> createState() => _RowsDemoState();
}

class _RowsDemoState extends State<_RowsDemo> {
  final _types = <String>{'eCash'};

  @override
  Widget build(BuildContext context) => _inSheet(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterOptionRow(label: 'Sort', subtitle: 'Newest first', onTap: () {}),
        const Separator(),
        FilterOptionRow(label: 'Status', subtitle: 'All', onTap: () {}),
        const Separator(),
        for (final type in const ['eCash', 'Lightning', 'On-chain']) ...[
          FilterCheckboxOption(
            label: type,
            selected: _types.contains(type),
            onTap: () => setState(
              () => _types.contains(type)
                  ? _types.remove(type)
                  : _types.add(type),
            ),
          ),
          const Separator(),
        ],
        const SizedBox(height: BitcrSpacing.xl),
      ],
    ),
  );
}

/// A toolbar row of single-choice chips, scrolling sideways.
@widgetbook.UseCase(name: 'Toolbar row', type: FilterChipRow)
Widget filterChipRow(BuildContext context) => const _ChipRowDemo();

class _ChipRowDemo extends StatefulWidget {
  const _ChipRowDemo();

  @override
  State<_ChipRowDemo> createState() => _ChipRowDemoState();
}

class _ChipRowDemoState extends State<_ChipRowDemo> {
  var _range = '30d';

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(BitcrSpacing.xl),
      child: FilterChipRow<String>(
        label: 'Range',
        options: const [
          FilterChipOption(value: '7d', label: '7 days'),
          FilterChipOption(value: '30d', label: '30 days'),
          FilterChipOption(value: '90d', label: '90 days'),
          FilterChipOption(value: '1y', label: '1 year'),
          FilterChipOption(value: 'all', label: 'All time'),
        ],
        selected: _range,
        onSelected: (value) => setState(() => _range = value),
      ),
    ),
  );
}
