import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The heading of a section in a grouped list, such as the first letter in an
/// A–Z contact list: the title over a hairline.
class ListSectionHeader extends StatelessWidget {
  const ListSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.bitcrText.textSmMedium(color: colors.text300),
          ),
        ),
        Container(
          height: 1,
          color: colors.divider50,
          margin: const EdgeInsets.only(top: BitcrSpacing.sm),
        ),
      ],
    );
  }
}
