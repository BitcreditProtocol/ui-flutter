import 'dart:math' as math;

import 'package:bitcr_ui/src/core/button.dart';
import 'package:bitcr_ui/src/patterns/animated_qr_code.dart';
import 'package:bitcr_ui/src/patterns/qr_code.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [data] as a QR code in a centred dialog, the desktop counterpart of
/// [showQrCodeFullscreen]: a [title], an optional [caption], the code, the
/// value itself as selectable mono text (unless [showData] is off) and a
/// close button labelled [closeLabel].
///
/// Data over [kMaxStaticQrDataLength] characters renders as an
/// [AnimatedQrCode]; an app that wants to tell the user so checks that
/// length and says it in [caption]. A tap on the code enlarges it with
/// [showQrCodeFullscreen], dismissed by another tap or Escape. The code is
/// encoded off the main thread where the platform allows, with a spinner in
/// its place meanwhile, and is always black on white whatever the theme.
Future<void> showQrCodeDialog(
  BuildContext context, {
  required String data,
  required String title,
  required String closeLabel,
  String? caption,
  bool showData = true,
}) => showDialog<void>(
  context: context,
  builder: (context) => QrCodeDialog(
    data: data,
    title: title,
    closeLabel: closeLabel,
    caption: caption,
    showData: showData,
  ),
);

/// The dialog [showQrCodeDialog] opens; use that unless the dialog has to be
/// placed by hand.
class QrCodeDialog extends StatelessWidget {
  const QrCodeDialog({
    super.key,
    required this.data,
    required this.title,
    required this.closeLabel,
    this.caption,
    this.showData = true,
  });

  final String data;
  final String title;
  final String closeLabel;
  final String? caption;
  final bool showData;

  /// The widest the dialog's content grows.
  static const double maxContentWidth = 480;

  static const double _padding = 24;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final text = context.bitcrText;
    final viewport = MediaQuery.sizeOf(context);

    // The code stays square and leaves room for the text around it on a
    // short window.
    final contentWidth = math.min(
      maxContentWidth,
      viewport.width - 2 * 40 - 2 * _padding,
    );
    final qrSide = math.max(
      0.0,
      math.min(contentWidth, viewport.height * 0.45),
    );

    final isAnimated = data.length > kMaxStaticQrDataLength;

    return Dialog(
      backgroundColor: colors.elevation50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BitcrRadius.lg),
        side: BorderSide(color: colors.divider75),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: maxContentWidth + 2 * _padding,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: text.textLgMedium()),
              ),
              if (caption case final caption?) ...[
                const SizedBox(height: 8),
                Text(caption, style: text.textSmRegular(color: colors.text200)),
              ],
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  width: qrSide,
                  child: isAnimated
                      ? AnimatedQrCode(
                          data: data,
                          padding: EdgeInsets.zero,
                          contentPadding: const EdgeInsets.all(8),
                        )
                      : QrCode(data: data, padding: EdgeInsets.zero),
                ),
              ),
              if (showData) ...[
                const SizedBox(height: 16),
                SelectableText(data, style: text.mono()),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Button(
                  variant: ButtonVariant.outline,
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(closeLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
