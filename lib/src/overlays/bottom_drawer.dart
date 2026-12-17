import 'dart:math' as math;

import 'package:bitcr_ui/src/core/system_bars.dart';
import 'package:bitcr_ui/src/navigation/topbar.dart';
import 'package:bitcr_ui/src/navigation/topbar_action_button.dart';
import 'package:bitcr_ui/src/theme/breakpoints.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

/// The platform IME animation curve and durations.
///
/// Exported because anything animating alongside the keyboard has to match
/// these to look like one motion — see [imeSheetAnimationStyle].
const Curve imeCurve = Cubic(0.2, 0, 0, 1);
const Duration imeShowDuration = Duration(milliseconds: 285);
const Duration imeHideDuration = Duration(milliseconds: 340);

/// Entrance/exit matching the platform IME animation, so a drawer that opens
/// the keyboard with it rises as one motion instead of two.
///
/// A keyboard drawer's top edge travels the sheet's own height *plus* the
/// keyboard height (the sheet grows as [MediaQuery.viewInsetsOf] comes in).
/// With the material defaults (250ms/200ms on [Easing.legacyDecelerate]) those
/// two contributions run on different curves over different durations, which
/// reads as the sheet and the keyboard racing each other. Driving the sheet on
/// the IME curve and duration makes the sum a single smooth ease.
const AnimationStyle imeSheetAnimationStyle = AnimationStyle(
  duration: imeShowDuration,
  curve: imeCurve,
  reverseDuration: imeHideDuration,
  reverseCurve: imeCurve,
);

/// The contents of a bottom sheet: a [Topbar] with a close button and the
/// [title], then [child].
///
/// Pass this to [showBottomDrawer], which supplies the sheet itself. Bottom
/// padding clears the keyboard when it's up and the home indicator when it
/// isn't.
class BottomDrawer extends StatelessWidget {
  const BottomDrawer({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.closeSemanticLabel,
    this.closeTooltip,
    this.trail,
    this.contentSpacing = 32,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final String? closeSemanticLabel;
  final String? closeTooltip;
  final Widget? trail;
  final double contentSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final bottomPadding = bottomObstruction(context) + 24;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: bottomPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Topbar(
            lead: TopbarActionButton(
              icon: LucideIcons300.x,
              semanticLabel: closeSemanticLabel,
              tooltip: closeTooltip ?? closeSemanticLabel,
              onPressed: onClose ?? () => Navigator.of(context).pop(),
            ),
            middle: Text(
              title,
              textAlign: TextAlign.center,
              style: context.bitcrText.textMdMedium(color: colors.text300),
            ),
            trail: trail,
          ),
          SizedBox(height: contentSpacing),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// Set [opensKeyboard] for drawers that auto-focus a field on open (see
/// [imeSheetAnimationStyle]). Drawers without a keyboard keep the snappier
/// material defaults.
///
/// [constraints] caps the sheet. Without it (and without a
/// [BottomSheetThemeData.constraints] in the app theme) the sheet spans the
/// full width of a phone-sized screen; from [BitcrBreakpoints.md] up, a tablet
/// or desktop window, it is capped at [bottomDrawerWideMaxWidth] wide and
/// [bottomDrawerWideMaxHeightFactor] of the screen high, centred.
Future<T?> showBottomDrawer<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool opensKeyboard = false,
  BoxConstraints? constraints,
}) {
  // an app theme that styles its sheets (the Material bridge does) wins over
  // the defaults, so every sheet in that app looks the same
  final sheetTheme = Theme.of(context).bottomSheetTheme;

  return showModalBottomSheet<T>(
    context: context,
    backgroundColor:
        sheetTheme.modalBackgroundColor ?? BitcrColors.of(context).elevation50,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    useRootNavigator: true,
    sheetAnimationStyle: opensKeyboard ? imeSheetAnimationStyle : null,
    shape:
        sheetTheme.shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(BitcrRadius.xxl),
          ),
        ),
    constraints:
        constraints ??
        sheetTheme.constraints ??
        _defaultDrawerConstraints(MediaQuery.sizeOf(context)),
    builder: (context) => _SheetInset(builder: builder),
  );
}

/// The widest a [showBottomDrawer] sheet grows by default on a wide screen.
const double bottomDrawerWideMaxWidth = 480;

/// The share of a wide screen's height a [showBottomDrawer] sheet may take by
/// default, so a tall sheet still shows it is floating over the page.
const double bottomDrawerWideMaxHeightFactor = 0.85;

BoxConstraints _defaultDrawerConstraints(Size screen) =>
    screen.width < BitcrBreakpoints.md
    ? const BoxConstraints(maxWidth: double.infinity)
    : BoxConstraints(
        maxWidth: bottomDrawerWideMaxWidth,
        maxHeight: screen.height * bottomDrawerWideMaxHeightFactor,
      );

/// Lifts the sheet clear of the keyboard, and of the home indicator when the
/// keyboard is down.
class _SheetInset extends StatefulWidget {
  const _SheetInset({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_SheetInset> createState() => _SheetInsetState();
}

class _SheetInsetState extends State<_SheetInset> {
  double? _inset;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final live = bottomObstructionOf(media);
    final covered = !(ModalRoute.of(context)?.isCurrent ?? true);
    final inset = covered ? math.min(_inset ?? live, live) : live;
    _inset = inset;

    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: MediaQuery(
        data: media.copyWith(
          viewInsets: media.viewInsets.copyWith(bottom: 0),
          viewPadding: media.viewPadding.copyWith(bottom: 0),
          padding: media.padding.copyWith(bottom: 0),
        ),
        child: Builder(builder: widget.builder),
      ),
    );
  }
}
