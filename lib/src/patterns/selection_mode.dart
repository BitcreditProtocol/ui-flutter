import 'package:bitcr_ui/src/core/app_checkbox.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:bitcr_ui/src/theme/durations.dart';
import 'package:material_ui/material_ui.dart';

/// Timing shared by every part of a list's selection mode, so the checkboxes,
/// the select-all row and the action bar move as one.
abstract final class SelectionMode {
  static const duration = BitcrDurations.normal;
  static const curve = Curves.easeInOut;

  /// [duration], or none when the platform asks for reduced motion.
  static Duration durationOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Grows [child] in and out as selection mode starts and ends. [alignment]
/// is the edge it grows from: the bottom for a row above the list, the top
/// for a bar below it.
class SelectionReveal extends StatelessWidget {
  const SelectionReveal({
    super.key,
    required this.visible,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final bool visible;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: SelectionMode.durationOf(context),
    switchInCurve: SelectionMode.curve,
    switchOutCurve: SelectionMode.curve,
    transitionBuilder: (child, animation) => SizeTransition(
      sizeFactor: animation,
      alignment: alignment,
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: visible
        ? SizedBox(
            key: const ValueKey(true),
            width: double.infinity,
            child: child,
          )
        : const SizedBox(key: ValueKey(false), width: double.infinity),
  );
}

/// "Select all" with its checkbox on the left and how many are selected on
/// the right; both texts come from the app.
class SelectAllRow extends StatelessWidget {
  const SelectAllRow({
    super.key,
    required this.isAllSelected,
    required this.selectAllLabel,
    required this.selectedCountLabel,
    required this.onToggle,
  });

  final bool isAllSelected;
  final String selectAllLabel;

  /// For example "3 selected".
  final String selectedCountLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final text = context.bitcrText;

    return Row(
      children: [
        Semantics(
          checked: isAllSelected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: BitcrSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppCheckbox(value: isAllSelected),
                  const SizedBox(width: BitcrSpacing.md),
                  Text(
                    selectAllLabel,
                    style: text.textSmMedium(color: colors.text300),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        Text(
          selectedCountLabel,
          style: text.textSmMedium(color: colors.text200),
        ),
      ],
    );
  }
}

/// A list row that can be selected: in selection mode a checkbox slides in
/// before [child] and [trailing] (usually a chevron) slides out.
///
/// In selection mode the row reports itself to screen readers as checked or
/// unchecked, so the app only has to handle the tap.
class SelectableRow extends StatelessWidget {
  const SelectableRow({
    super.key,
    required this.isSelectionMode,
    required this.isSelected,
    required this.child,
    this.trailing,
  });

  final bool isSelectionMode;
  final bool isSelected;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: isSelectionMode ? isSelected : null,
    child: _buildRow(context),
  );

  Widget _buildRow(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isSelectionMode ? 1 : 0),
    duration: SelectionMode.durationOf(context),
    curve: SelectionMode.curve,
    builder: (context, t, _) => Row(
      children: [
        ClipRect(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            widthFactor: t,
            child: Opacity(
              opacity: t,
              child: SizedBox(
                width: 32,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppCheckbox(value: isSelected),
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
        if (trailing case final trailing?)
          ExcludeSemantics(
            excluding: isSelectionMode,
            child: ClipRect(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1 - t,
                child: Opacity(
                  opacity: 1 - t,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: trailing,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The header action that swaps as selection mode starts and ends, e.g.
/// "Select" and "Add" giving way to "Cancel": the outgoing action fades and
/// shrinks out while the new one fades and grows in, both pinned to the
/// trailing edge, in step with the rest of the selection kit.
///
/// The swap runs whenever [child]'s key changes. Give each state's action its
/// own key, or pass [switchKey] (any value with `==`, such as a record of the
/// states that decide the action) to key it here. Under reduced motion the
/// actions swap instantly.
class SelectionHeaderAction extends StatelessWidget {
  const SelectionHeaderAction({super.key, required this.child, this.switchKey});

  final Widget child;
  final Object? switchKey;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: SelectionMode.durationOf(context),
    switchInCurve: SelectionMode.curve,
    switchOutCurve: SelectionMode.curve,
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [...previous, ?current],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.85, end: 1.0).animate(animation),
        child: child,
      ),
    ),
    child: switchKey == null
        ? child
        : KeyedSubtree(key: ValueKey(switchKey), child: child),
  );
}

/// The bar under a list in selection mode that holds the bulk action, e.g.
/// "Delete 3 contacts".
class SelectionActionBar extends StatelessWidget {
  const SelectionActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: BitcrSpacing.md),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: BitcrColors.of(context).divider50)),
    ),
    child: child,
  );
}

/// The line between two [SelectableRow]s: indented past the avatar, and past
/// the checkbox as well while selecting.
class SelectableRowDivider extends StatelessWidget {
  const SelectableRowDivider({
    super.key,
    required this.isSelectionMode,
    this.indent = 44,
    this.selectionIndent = 76,
  });

  final bool isSelectionMode;
  final double indent;
  final double selectionIndent;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: SelectionMode.durationOf(context),
    curve: SelectionMode.curve,
    height: 1,
    color: BitcrColors.of(context).divider50,
    margin: EdgeInsets.only(left: isSelectionMode ? selectionIndent : indent),
  );
}
