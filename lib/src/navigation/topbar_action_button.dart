import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Set [showChip] to false when the button sits inside a [TopbarActionGroup],
/// which draws the surrounding chip once for the whole row.
class TopbarActionButton extends StatelessWidget {
  const TopbarActionButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.semanticLabel,
    this.tooltip,
    this.isLoading = false,
    this.showChip = true,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final String? tooltip;
  final bool isLoading;
  final bool showChip;

  static const double buttonSize = 44;
  static const double iconSize = 24;
  static const double groupedWidth = 48;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    final Widget content = isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              valueColor: AlwaysStoppedAnimation<Color>(colors.text300),
            ),
          )
        : Icon(icon, size: iconSize, color: colors.text300);

    Widget button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLoading ? null : onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: isLoading ? 0.7 : 1,
        child: showChip
            ? Container(
                width: buttonSize,
                height: buttonSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.elevation200,
                  border: Border.all(color: colors.divider50),
                  shape: BoxShape.circle,
                ),
                child: content,
              )
            : SizedBox(
                width: groupedWidth,
                child: Center(child: content),
              ),
      ),
    );

    if (semanticLabel != null) {
      button = MergeSemantics(
        child: Semantics(button: true, label: semanticLabel, child: button),
      );
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    return button;
  }
}

class TopbarTextButton extends StatelessWidget {
  const TopbarTextButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Container(
            height: TopbarActionButton.buttonSize,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.elevation200,
              border: Border.all(color: colors.divider50),
              borderRadius: BorderRadius.circular(BitcrRadius.xxl),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: context.bitcrText.textSmMedium(color: colors.text300),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two or more [TopbarActionButton]s sharing a single pill, for screens with
/// more than one trailing action.
class TopbarActionGroup extends StatelessWidget {
  const TopbarActionGroup({super.key, required this.children});

  final List<Widget> children;

  // a single action is a circle like a lone [TopbarActionButton], not a
  // wider oval (eBill frontend#2624)
  static double widthFor(int actionCount) => actionCount == 1
      ? TopbarActionButton.buttonSize
      : actionCount * TopbarActionButton.groupedWidth;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);

    return Container(
      width: widthFor(children.length),
      height: TopbarActionButton.buttonSize,
      decoration: BoxDecoration(
        color: colors.elevation200,
        border: Border.all(color: colors.divider50),
        borderRadius: BorderRadius.circular(TopbarActionButton.buttonSize / 2),
      ),
      child: Row(
        children: [for (final child in children) Expanded(child: child)],
      ),
    );
  }
}
