import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A plain row of a list: a [title] over an optional [subtitle], with
/// optional [leading] and [trailing] widgets, and a hairline under it.
///
/// Plain [Text] in [title] and [subtitle] picks up the row's styles
/// (`textMdMedium`, and `textXsRegular` in `text200`), so a call site only
/// passes a style to deviate. With [onTap] the whole row is tappable.
///
/// For a row that can be selected in bulk, see `SelectableRow`; for a
/// label/value pair, `InfoRow`; for a settings entry, `SettingsSectionItem`.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.divider = true,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Whether a hairline runs under the row.
  final bool divider;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final text = context.bitcrText;

    final content = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: BitcrSpacing.md),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle.merge(
                  style: text.textMdMedium(),
                  child: title,
                ),
                if (subtitle case final subtitle?)
                  DefaultTextStyle.merge(
                    style: text.textXsRegular(color: colors.text200),
                    child: subtitle,
                  ),
              ],
            ),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: BitcrSpacing.md),
            trailing,
          ],
        ],
      ),
    );

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: colors.divider50))
            : null,
      ),
      child: content,
    );

    if (onTap == null) return decorated;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: decorated),
    );
  }
}
