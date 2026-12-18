import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:bitcr_ui/src/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

enum InfoRowLayout {
  /// Label on the left, value on the right, as in the bordered info cards of
  /// confirmation and details screens.
  horizontal,

  /// Label above the value, as in a bill's or a profile's details.
  stacked,
}

/// A label and its value.
///
/// [isCompact] makes a stacked row smaller, for dense lists; [isValueSmall]
/// shrinks only the value. Both are ignored in the horizontal layout.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.layout = InfoRowLayout.horizontal,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.isCompact = false,
    this.isValueSmall = false,
  });

  final String label;
  final Widget value;
  final InfoRowLayout layout;
  final CrossAxisAlignment crossAxisAlignment;
  final bool isCompact;
  final bool isValueSmall;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    if (layout == InfoRowLayout.horizontal) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            Text(
              label,
              style: context.bitcrText.textMdRegular(color: colors.text200),
            ),
            const SizedBox(width: 32),
            Flexible(
              child: Align(alignment: Alignment.centerRight, child: value),
            ),
          ],
        ),
      );
    }

    final isValueSmall = isCompact || this.isValueSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: BitcrTheme.fontFamily,
            fontSize: isCompact ? 12 : 14,
            height: 1.5,
            color: colors.text200,
          ),
        ),
        SizedBox(height: isCompact ? 8 : 6),
        DefaultTextStyle.merge(
          style: TextStyle(
            fontFamily: BitcrTheme.fontFamily,
            fontSize: isValueSmall ? 14 : 16,
            fontWeight: FontWeight.w500,
            height: isValueSmall ? 20 / 14 : 1.5,
            color: colors.text300,
          ),
          child: value,
        ),
      ],
    );
  }
}
