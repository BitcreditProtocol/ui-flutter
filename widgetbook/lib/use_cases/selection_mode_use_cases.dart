import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// The whole kit on one list: the header action swaps, the select-all row
/// and the action bar reveal, the rows slide their checkboxes in. Toggle the
/// reduce-motion setting to see every part switch instantly.
@widgetbook.UseCase(name: 'List in selection mode', type: SelectionHeaderAction)
Widget selectionModeList(BuildContext context) => const _SelectionDemo();

class _SelectionDemo extends StatefulWidget {
  const _SelectionDemo();

  @override
  State<_SelectionDemo> createState() => _SelectionDemoState();
}

class _SelectionDemoState extends State<_SelectionDemo> {
  static const _names = ['Alice', 'Bob', 'Carol', 'Dave'];

  Set<String>? _selected;

  bool get _isSelecting => _selected != null;

  void _toggle(String name) => setState(() {
    final selected = _selected!;
    if (!selected.remove(name)) selected.add(name);
  });

  @override
  Widget build(BuildContext context) {
    final selected = _selected ?? const <String>{};

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Contacts',
                  style: context.bitcrText.displayXsMedium(),
                ),
              ),
              SelectionHeaderAction(
                switchKey: _isSelecting,
                child: _isSelecting
                    ? TopbarActionButton(
                        icon: LucideIcons300.x,
                        tooltip: 'Cancel',
                        onPressed: () => setState(() => _selected = null),
                      )
                    : TopbarActionButton(
                        icon: LucideIcons300.listChecks,
                        tooltip: 'Select',
                        showChip: false,
                        onPressed: () => setState(() => _selected = {}),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SelectionReveal(
            visible: _isSelecting,
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SelectAllRow(
                isAllSelected: selected.length == _names.length,
                selectAllLabel: 'Select all',
                selectedCountLabel: '${selected.length} selected',
                onToggle: () => setState(
                  () => _selected = selected.length == _names.length
                      ? {}
                      : {..._names},
                ),
              ),
            ),
          ),
          for (final (index, name) in _names.indexed) ...[
            if (index > 0) SelectableRowDivider(isSelectionMode: _isSelecting),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _isSelecting ? () => _toggle(name) : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SelectableRow(
                  isSelectionMode: _isSelecting,
                  isSelected: selected.contains(name),
                  trailing: const Icon(LucideIcons300.chevronRight),
                  child: Row(
                    spacing: 12,
                    children: [
                      Avatar(name: name),
                      Text(name, style: context.bitcrText.textMdMedium()),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const Spacer(),
          SelectionReveal(
            visible: _isSelecting,
            child: SelectionActionBar(
              child: Button(
                disabled: selected.isEmpty,
                onPressed: () => setState(() => _selected = null),
                child: Text('Delete ${selected.length}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
