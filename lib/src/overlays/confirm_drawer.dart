import 'package:bitcr_ui/src/core/app_checkbox.dart';
import 'package:bitcr_ui/src/core/button.dart';
import 'package:bitcr_ui/src/overlays/bottom_drawer.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the user to confirm an action in a bottom drawer: a warning icon, the
/// [title] and [description], then the confirm and cancel buttons.
///
/// [isDestructive] marks an action that can't be undone (delete, reset): a red
/// octagon and a red title instead of the warning triangle. With
/// [acknowledgeLabel] the confirm button stays disabled until the user ticks
/// that checkbox.
///
/// Resolves to true only when the user confirms; cancelling or dismissing the
/// drawer resolves to false.
Future<bool> showConfirmDrawer(
  BuildContext context, {
  required String title,
  required String description,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = false,
  String? acknowledgeLabel,
}) async {
  final confirmed = await showBottomDrawer<bool>(
    context,
    builder: (_) => ConfirmDrawer(
      title: title,
      description: description,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      isDestructive: isDestructive,
      acknowledgeLabel: acknowledgeLabel,
    ),
  );

  return confirmed ?? false;
}

/// The content of [showConfirmDrawer]; pops true on confirm and false on
/// cancel.
class ConfirmDrawer extends StatefulWidget {
  const ConfirmDrawer({
    super.key,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.cancelLabel,
    this.isDestructive = false,
    this.acknowledgeLabel,
  });

  final String title;
  final String description;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDestructive;
  final String? acknowledgeLabel;

  @override
  State<ConfirmDrawer> createState() => _ConfirmDrawerState();
}

class _ConfirmDrawerState extends State<ConfirmDrawer> {
  var _hasAcknowledged = false;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final acknowledgeLabel = widget.acknowledgeLabel;
    final canConfirm = acknowledgeLabel == null || _hasAcknowledged;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  widget.isDestructive
                      ? LucideIcons.octagonAlert
                      : LucideIcons.triangleAlert,
                  size: 20,
                  color: widget.isDestructive
                      ? colors.signalError
                      : colors.signalAlert,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: BitcrTheme.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: widget.isDestructive
                            ? colors.signalError
                            : colors.text300,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.description,
                      style: TextStyle(
                        fontFamily: BitcrTheme.fontFamily,
                        fontSize: 14,
                        height: 20 / 14,
                        color: colors.text200,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (acknowledgeLabel != null) ...[
            const SizedBox(height: 16),
            MergeSemantics(
              child: Semantics(
                checked: _hasAcknowledged,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      setState(() => _hasAcknowledged = !_hasAcknowledged),
                  child: Row(
                    children: [
                      AppCheckbox(value: _hasAcknowledged),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          acknowledgeLabel,
                          style: TextStyle(
                            fontFamily: BitcrTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: colors.text300,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Button(
            buttonSize: ButtonSize.large,
            disabled: !canConfirm,
            onPressed: canConfirm
                ? () => Navigator.of(context).pop(true)
                : null,
            child: Text(widget.confirmLabel),
          ),
          const SizedBox(height: 12),
          Button(
            variant: ButtonVariant.outline,
            buttonSize: ButtonSize.large,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(widget.cancelLabel),
          ),
        ],
      ),
    );
  }
}
