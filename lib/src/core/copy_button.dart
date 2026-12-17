import 'package:bitcr_ui/src/overlays/toast.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Copies [text] to the clipboard and confirms it with a success toast
/// saying [message].
///
/// The root overlay is looked up before copying, so the toast still shows
/// when the widget that asked is gone by then.
Future<void> copyWithToast(
  BuildContext context,
  String text, {
  required String message,
}) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);

  await Clipboard.setData(ClipboardData(text: text));

  if (overlay == null || !overlay.mounted) return;

  showSuccessToast(overlay.context, message, overlay: overlay);
}

/// An icon button that copies [value] with [copyWithToast].
class CopyButton extends StatelessWidget {
  const CopyButton({
    super.key,
    required this.value,
    required this.tooltip,
    required this.copiedMessage,
    this.iconSize = 16,
    this.color,
  });

  final String value;

  /// Names the action for screen readers and on hover, e.g. "Copy address".
  final String tooltip;
  final String copiedMessage;
  final double iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(LucideIcons.copy, size: iconSize, color: color),
    iconSize: iconSize,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
    visualDensity: VisualDensity.compact,
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    tooltip: tooltip,
    onPressed: () => copyWithToast(context, value, message: copiedMessage),
  );
}
