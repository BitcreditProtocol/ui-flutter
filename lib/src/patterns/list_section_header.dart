import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// How prominent a [ListSectionHeader] is.
enum ListSectionHeaderSize {
  /// 14px title, 8px above the hairline: the letter of an A–Z list.
  sm,

  /// 16px title, 12px above the hairline: a date group in a payment history,
  /// or the heading of a section inside a card.
  md,
}

/// The heading of a section in a grouped list, such as the first letter in an
/// A–Z contact list: the title over a hairline.
///
/// Without [divider] it is only the title, for a section that a separator
/// above already sets apart.
class ListSectionHeader extends StatelessWidget {
  const ListSectionHeader({
    super.key,
    required this.title,
    this.size = ListSectionHeaderSize.sm,
    this.divider = true,
  });

  final String title;
  final ListSectionHeaderSize size;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final (style, gap) = switch (size) {
      ListSectionHeaderSize.sm => (
        context.bitcrText.textSmMedium(color: colors.text300),
        BitcrSpacing.sm,
      ),
      ListSectionHeaderSize.md => (
        context.bitcrText.textMdMedium(color: colors.text300),
        BitcrSpacing.md,
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: style)),
        if (divider)
          Container(
            height: 1,
            color: colors.divider50,
            margin: EdgeInsets.only(top: gap),
          ),
      ],
    );
  }
}
