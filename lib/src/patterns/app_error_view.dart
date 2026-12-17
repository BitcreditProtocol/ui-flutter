import 'dart:async';

import 'package:bitcr_ui/src/core/refresh_button.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

/// A failed load: an optional [icon], the [message], optional [details] and
/// a retry button that spins until [onRetry] settles.
///
/// [icon] is drawn [iconSize] in [iconColor], the error colour unless given.
/// [selectable] lets the user select and copy the message, which helps when
/// it carries a server error worth pasting into a bug report.
class AppErrorView extends StatefulWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.icon,
    this.iconColor,
    this.iconSize = 40,
    this.selectable = false,
    this.details,
    this.retryLabel,
    this.onRetry,
    this.onRetryError,
  }) : assert(
         onRetry == null || retryLabel != null,
         'onRetry needs a retryLabel',
       );

  final String message;
  final IconData? icon;
  final Color? iconColor;
  final double iconSize;
  final bool selectable;
  final Widget? details;
  final String? retryLabel;
  final FutureOr<void> Function()? onRetry;
  final void Function(Object error, StackTrace stack)? onRetryError;

  @override
  State<AppErrorView> createState() => _AppErrorViewState();
}

class _AppErrorViewState extends State<AppErrorView> {
  var _isRetrying = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.icon case final icon?) ...[
            Icon(
              icon,
              size: widget.iconSize,
              color: widget.iconColor ?? BitcrColors.of(context).signalError,
            ),
            const SizedBox(height: 16),
          ],
          if (widget.selectable)
            SelectableText(widget.message, textAlign: TextAlign.center)
          else
            Text(widget.message, textAlign: TextAlign.center),
          if (widget.details case final details?) ...[
            const SizedBox(height: 8),
            details,
          ],
          if (widget.onRetry != null)
            RefreshButton(
              label: widget.retryLabel,
              isLoading: _isRetrying,
              onPressed: _retry,
            ),
        ],
      ),
    );
  }

  Future<void> _retry() async {
    if (_isRetrying) return;

    setState(() => _isRetrying = true);

    try {
      await widget.onRetry!();
    } catch (error, stack) {
      widget.onRetryError?.call(error, stack);
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }
}
