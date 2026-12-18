import 'package:bitcr_ui/src/core/app_checkbox.dart';
import 'package:bitcr_ui/src/core/button.dart';
import 'package:bitcr_ui/src/core/filter_chip_button.dart';
import 'package:bitcr_ui/src/core/radio.dart';
import 'package:bitcr_ui/src/navigation/topbar_action_button.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';

// The filter kit: the pieces a filter sheet is built from. Together with
// [FilterChipButton] (an option as a chip) and [FilterBadge] (an applied
// filter under a list) they cover both shapes the apps use — a sheet of chip
// sections with Reset/Apply at the bottom, and drill-down pages of radio and
// checkbox rows. They hold no state and ship no copy: selection comes in, taps
// go out, and every label is a parameter.

/// A whole filter sheet: [FilterSheetTopBar], the [sections] scrolling below
/// it, and [actions] — usually a [FilterActionBar] — pinned to the bottom.
///
/// Pass it to `showBottomDrawer`; it sizes to its content up to the sheet's
/// height and scrolls past that.
class FilterSheet extends StatelessWidget {
  const FilterSheet({
    super.key,
    required this.title,
    required this.sections,
    required this.onClose,
    this.closeSemanticLabel,
    this.actions,
    this.sectionSpacing = BitcrSpacing.xxl,
    this.padding = const EdgeInsets.fromLTRB(
      BitcrSpacing.xl,
      BitcrSpacing.lg,
      BitcrSpacing.xl,
      0,
    ),
  });

  final String title;
  final List<Widget> sections;
  final VoidCallback onClose;
  final String? closeSemanticLabel;
  final Widget? actions;
  final double sectionSpacing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: sectionSpacing,
            children: [
              FilterSheetTopBar(
                title: title,
                onClose: onClose,
                closeSemanticLabel: closeSemanticLabel,
              ),
              ...sections,
            ],
          ),
        ),
      ),
      ?actions,
    ],
  );
}

/// A filter sheet's title bar: a close button on the left, [title] centred.
class FilterSheetTopBar extends StatelessWidget {
  const FilterSheetTopBar({
    super.key,
    required this.title,
    required this.onClose,
    this.closeSemanticLabel,
  });

  final String title;
  final VoidCallback onClose;
  final String? closeSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return SizedBox(
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TopbarActionButton(
              icon: LucideIcons300.x,
              semanticLabel: closeSemanticLabel,
              tooltip: closeSemanticLabel,
              onPressed: onClose,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TopbarActionButton.groupedWidth,
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.bitcrText.textMdMedium(color: colors.text300),
            ),
          ),
        ],
      ),
    );
  }
}

/// The header of a drill-down filter page: a back chevron and [title] on the
/// left, or [title] alone and centred when there is no [onBack].
class FilterPageHeader extends StatelessWidget {
  const FilterPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.backSemanticLabel,
  });

  final String title;
  final VoidCallback? onBack;
  final String? backSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final onBack = this.onBack;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        BitcrSpacing.sm,
        BitcrSpacing.xs,
        BitcrSpacing.xl,
        0,
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              tooltip: backSemanticLabel,
              icon: Icon(
                LucideIcons.chevronLeft,
                size: 20,
                color: colors.text300,
              ),
              onPressed: onBack,
            )
          else
            const SizedBox(width: BitcrSpacing.xl),
          Expanded(
            child: Text(
              title,
              textAlign: onBack != null ? TextAlign.start : TextAlign.center,
              style: context.bitcrText.textMdMedium(color: colors.text300),
            ),
          ),
        ],
      ),
    );
  }
}

/// A row that opens a filter's own page: [label], the current choice as
/// [subtitle], and a chevron.
class FilterOptionRow extends StatelessWidget {
  const FilterOptionRow({
    super.key,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: _FilterTile(
      label: label,
      subtitle: subtitle,
      onTap: onTap,
      trailing: Icon(
        LucideIcons200.chevronRight,
        size: 18,
        color: BitcrColors.of(context).text200,
      ),
    ),
  );
}

/// One of a set of mutually exclusive options, with an [AppRadio].
class FilterRadioOption extends StatelessWidget {
  const FilterRadioOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: _FilterTile(
      label: label,
      subtitle: subtitle,
      onTap: onTap,
      crossAxisAlignment: CrossAxisAlignment.start,
      trailing: AppRadio(selected: selected),
    ),
  );
}

/// An option that is on or off independently of the others, with an
/// [AppCheckbox].
class FilterCheckboxOption extends StatelessWidget {
  const FilterCheckboxOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    child: _FilterTile(
      label: label,
      subtitle: subtitle,
      onTap: onTap,
      trailing: AppCheckbox(value: selected),
    ),
  );
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.label,
    required this.subtitle,
    required this.onTap,
    required this.trailing,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget trailing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final subtitle = this.subtitle;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BitcrSpacing.xl,
          vertical: BitcrSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          spacing: BitcrSpacing.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.bitcrText.textMdMedium(
                      color: colors.text300,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: context.bitcrText.textXsRegular(
                        color: colors.text200,
                      ),
                    ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// One filter dimension in a [FilterSheet]: its [title] over its [chips],
/// with an optional full-width chip above ([header]) and below ([footer]).
///
/// The chips share a row equally. With [columns] they wrap into a grid of
/// that many per row instead, each row as tall as its tallest chip.
class FilterChipSection extends StatelessWidget {
  const FilterChipSection({
    super.key,
    required this.title,
    required this.chips,
    this.header,
    this.footer,
    this.columns,
    this.spacing = BitcrSpacing.md,
  }) : assert(columns == null || columns > 0);

  final String title;
  final List<Widget> chips;
  final Widget? header;
  final Widget? footer;
  final int? columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final perRow = columns ?? chips.length;

    Widget row(Iterable<Widget> chips) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          for (final chip in chips) Expanded(child: chip),
          // Pads a short last row so its chips keep the grid's width.
          for (var i = chips.length; i < perRow; i++) const Spacer(),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: [
        Text(
          title,
          style: context.bitcrText.textMdMedium(color: colors.text300),
        ),
        ?header,
        if (chips.isNotEmpty)
          for (var start = 0; start < chips.length; start += perRow)
            row(chips.skip(start).take(perRow)),
        ?footer,
      ],
    );
  }
}

/// A choice in a [FilterChipRow].
class FilterChipOption<T> {
  const FilterChipOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A single-choice filter as a row of [FilterChipButton]s, for a toolbar
/// with room for one: it scrolls sideways, or reflows onto more lines when
/// [wraps] is set. An optional [label] leads the row.
class FilterChipRow<T> extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.label,
    this.semanticLabel,
    this.markerFor,
    this.wraps = false,
    this.spacing = BitcrSpacing.sm,
  });

  final List<FilterChipOption<T>> options;

  /// The chosen option's value, or null when none is.
  final T? selected;
  final ValueChanged<T> onSelected;
  final String? label;
  final String? semanticLabel;

  /// Drawn on the chosen chip in place of the check.
  final Widget Function(T value)? markerFor;
  final bool wraps;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final label = this.label;

    final children = <Widget>[
      if (label != null)
        Text(
          label,
          style: context.bitcrText.textXsRegular(color: colors.text200),
        ),
      for (final option in options)
        FilterChipButton(
          label: option.label,
          selected: option.value == selected,
          trailing: option.value == selected
              ? markerFor?.call(option.value)
              : null,
          onTap: () => onSelected(option.value),
        ),
    ];

    return Semantics(
      container: true,
      label: semanticLabel ?? label,
      child: wraps
          ? Wrap(
              spacing: spacing,
              runSpacing: spacing,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: children,
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(spacing: spacing, children: children),
            ),
    );
  }
}

/// The Reset and Apply buttons at the bottom of a filter sheet, side by side.
///
/// Each shows only when it has both a label and a callback, so a sheet that
/// applies as you tap passes Reset alone. [canReset] and [canApply] disable
/// a button while there is nothing to do; with [hideResetWhenUnavailable]
/// Reset disappears instead and Apply takes the full width.
class FilterActionBar extends StatelessWidget {
  const FilterActionBar({
    super.key,
    this.resetLabel,
    this.onReset,
    this.canReset = true,
    this.hideResetWhenUnavailable = false,
    this.applyLabel,
    this.onApply,
    this.canApply = true,
    this.padding = defaultPadding,
    this.backgroundColor,
  });

  final String? resetLabel;
  final VoidCallback? onReset;
  final bool canReset;
  final bool hideResetWhenUnavailable;
  final String? applyLabel;
  final VoidCallback? onApply;
  final bool canApply;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  static const EdgeInsets defaultPadding = EdgeInsets.fromLTRB(
    BitcrSpacing.xl,
    BitcrSpacing.lg,
    BitcrSpacing.xl,
    BitcrSpacing.xl,
  );

  @override
  Widget build(BuildContext context) {
    final resetLabel = this.resetLabel;
    final applyLabel = this.applyLabel;
    final showsReset =
        resetLabel != null &&
        onReset != null &&
        (canReset || !hideResetWhenUnavailable);
    final showsApply = applyLabel != null && onApply != null;

    Widget label(String text) =>
        Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);

    return Container(
      color: backgroundColor,
      padding: padding,
      child: Row(
        spacing: BitcrSpacing.md,
        children: [
          if (showsReset)
            Expanded(
              child: Button(
                variant: ButtonVariant.outline,
                disabled: !canReset,
                onPressed: onReset,
                child: label(resetLabel),
              ),
            ),
          if (showsApply)
            Expanded(
              child: Button(
                disabled: !canApply,
                onPressed: onApply,
                child: label(applyLabel),
              ),
            ),
        ],
      ),
    );
  }
}
