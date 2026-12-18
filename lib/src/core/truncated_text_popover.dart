import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/radii.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons_200.dart';

/// Utility: visual width
bool _isWideCodePoint(int cp) =>
    (cp >= 0x1100 && cp <= 0x115f) ||
    (cp >= 0x2329 && cp <= 0x232a) ||
    (cp >= 0x2600 && cp <= 0x27bf) ||
    (cp >= 0x2e80 && cp <= 0xa4cf) ||
    (cp >= 0xac00 && cp <= 0xd7a3) ||
    (cp >= 0xf900 && cp <= 0xfaff) ||
    (cp >= 0xfe10 && cp <= 0xfe19) ||
    (cp >= 0xfe30 && cp <= 0xfe6f) ||
    (cp >= 0xff00 && cp <= 0xff60) ||
    (cp >= 0xffe0 && cp <= 0xffe6) ||
    (cp >= 0x1f300 && cp <= 0x1faff) ||
    (cp >= 0x20000 && cp <= 0x3fffd);

/// Counts double-width code points as two columns, so a CJK or emoji string
/// isn't truncated to twice the intended width.
int visualWidth(String value) {
  int total = 0;
  for (final rune in value.runes) {
    total += _isWideCodePoint(rune) ? 2 : 1;
  }
  return total;
}

/// Utility: RTL detection
final _rtlPattern = RegExp(r'[֐-ࣿיִ-﷽ﹰ-ﻼ]');

bool containsRtl(String value) => _rtlPattern.hasMatch(value);

/// Utility: node-ID heuristic  (bitcr1…)
final _nodeIdPattern = RegExp(
  r'^bitcr1[023456789acdefghjklmnpqrstuvwxyz]{20,}$',
  caseSensitive: false,
);

bool isLikelyNodeId(String value) => _nodeIdPattern.hasMatch(value.trim());

/// Truncation helpers
List<String> _graphemes(String value) {
  /// Dart doesn't expose Intl.Segmenter, so we split by runes (close enough
  /// for the characters this app handles; multi-codepoint emoji still work
  /// because we iterate runes and re-encode them).
  return value.runes.map(String.fromCharCode).toList();
}

String _truncateEnd(String value, int maxLength) {
  final chars = _graphemes(value);
  if (chars.length <= maxLength) return value;
  final keep = (maxLength - 1).clamp(1, maxLength).toInt();
  return '${chars.take(keep).join()}…'; // …
}

/// Shortens [value] to [maxLength] characters by replacing its middle with an
/// ellipsis, keeping the head one character longer than the tail.
String truncateMiddle(String value, int maxLength) {
  final chars = _graphemes(value);
  if (chars.length <= maxLength) return value;
  if (maxLength <= 1) return '…';
  if (maxLength <= 3) return '${chars.take(maxLength - 1).join()}…';

  final keepCount = maxLength - 1;
  final headCount = (keepCount / 2).ceil();
  final tailCount = (keepCount / 2).floor();

  return '${chars.take(headCount).join()}…${chars.skip(chars.length - tailCount).join()}';
}

String _truncateWithSafeguard(String line, int maxLength, _TruncMode mode) {
  if (line.length <= maxLength && visualWidth(line) <= maxLength) return line;

  final useEnd = mode == _TruncMode.end || containsRtl(line);
  var effective = maxLength;
  var candidate = useEnd
      ? _truncateEnd(line, effective)
      : truncateMiddle(line, effective);

  while (visualWidth(candidate) > maxLength && effective > 1) {
    effective -= 1;
    candidate = useEnd
        ? _truncateEnd(line, effective)
        : truncateMiddle(line, effective);
  }

  return candidate;
}

enum _TruncMode { end, middle }

enum TruncationMode { auto, end, middle }

/// A text widget that truncates long strings and reveals the full content in a
/// dialog on tap.
///
/// - `TruncationMode.middle`  — always truncate in the middle.
/// - `TruncationMode.end`     — always truncate at the end.
/// - `TruncationMode.auto`    — middle for node IDs, end for ASCII-only text
///   with an explicit [maxLength]; for everything else the OS text-overflow
///   ellipsis is used and the dialog is shown only when the text actually
///   overflows its layout box.
///
/// With [showCopyButton], the widget writes to the clipboard itself and calls
/// [onCopied] — show the confirmation toast there, so the app decides how a
/// copy is confirmed.
class TruncatedTextPopover extends StatefulWidget {
  const TruncatedTextPopover({
    super.key,
    required this.text,
    this.maxLength,
    this.style,
    this.showCopyButton = false,
    this.copyLabel,
    this.onCopied,
    this.truncationMode = TruncationMode.auto,
    this.maxLines = 1,
    this.underlineOnTruncate = true,
    this.copyButtonSpacing = 6,
  }) : assert(
         !showCopyButton || copyLabel != null,
         'showCopyButton needs copyLabel: the library ships no strings of its '
         'own, so the app has to supply the translated label.',
       );

  final String text;

  /// Character budget for computed truncation. When omitted, defaults to 24
  /// for explicit modes; in `auto` mode the widget falls back to layout-based
  /// overflow detection.
  final int? maxLength;

  final TextStyle? style;
  final bool showCopyButton;

  /// Tooltip on the trigger's copy button, and the visible label on the
  /// dialog's. Required when [showCopyButton] is set.
  final String? copyLabel;

  /// Called after the text has been written to the clipboard.
  final VoidCallback? onCopied;

  final TruncationMode truncationMode;

  /// Maximum lines shown in the trigger. Defaults to 1.
  final int maxLines;

  /// Whether the trigger text gets a dashed underline when truncated.
  final bool underlineOnTruncate;

  /// Horizontal gap between the trigger text and the copy button.
  final double copyButtonSpacing;

  @override
  State<TruncatedTextPopover> createState() => _TruncatedTextPopoverState();
}

class _TruncatedTextPopoverState extends State<TruncatedTextPopover> {
  final GlobalKey _textKey = GlobalKey();

  static const _minMaxLength = 4;

  bool _hasLayoutOverflow = false;

  late String _displayText;
  late bool _hasComputedTruncation;
  late bool _usesMaxLengthTruncation;
  late int _currentMaxLength;

  @override
  void initState() {
    super.initState();
    _currentMaxLength = widget.maxLength ?? 24;
    _compute();
  }

  @override
  void didUpdateWidget(TruncatedTextPopover old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        old.maxLength != widget.maxLength ||
        old.truncationMode != widget.truncationMode) {
      _currentMaxLength = widget.maxLength ?? 24;
      _compute();
    }
  }

  void _compute() {
    final effectiveMaxLength = _currentMaxLength;
    final line = widget.text;

    String computed;
    var usesMaxLength = true;

    switch (widget.truncationMode) {
      case TruncationMode.middle:
        computed = _truncateWithSafeguard(
          line,
          effectiveMaxLength,
          _TruncMode.middle,
        );
      case TruncationMode.end:
        computed = _truncateWithSafeguard(
          line,
          effectiveMaxLength,
          _TruncMode.end,
        );
      case TruncationMode.auto:
        if (isLikelyNodeId(line)) {
          computed = _truncateWithSafeguard(
            line,
            effectiveMaxLength,
            _TruncMode.middle,
          );
        } else if (widget.maxLength != null &&
            !containsRtl(line) &&
            visualWidth(line) == line.length &&
            (line.length > effectiveMaxLength ||
                visualWidth(line) > effectiveMaxLength)) {
          computed = _truncateWithSafeguard(
            line,
            effectiveMaxLength,
            _TruncMode.end,
          );
        } else {
          computed = line;
          usesMaxLength = false;
        }
    }

    _displayText = computed;
    _hasComputedTruncation = computed != line;
    _usesMaxLengthTruncation = usesMaxLength;
  }

  bool get _shouldShowPopover => _hasComputedTruncation || _hasLayoutOverflow;

  void _onTap() {
    if (!_shouldShowPopover) return;
    showFullTextDialog(
      context,
      text: widget.text,
      style: widget.style,
      copyLabel: widget.showCopyButton ? widget.copyLabel : null,
      onCopied: widget.onCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final measuredStyle = DefaultTextStyle.of(context).style
        .merge(widget.style);
    final textScaler = MediaQuery.textScalerOf(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final box = _textKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final maxWidth = box.constraints.maxWidth;

      final tp = TextPainter(
        text: TextSpan(text: _displayText, style: measuredStyle),
        maxLines: widget.maxLines,
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout(maxWidth: maxWidth);
      final overflows = tp.didExceedMaxLines || tp.width > maxWidth + 0.5;

      if (_usesMaxLengthTruncation &&
          overflows &&
          _currentMaxLength > _minMaxLength) {
        setState(() {
          _currentMaxLength -= 1;
          _compute();
        });
        return;
      }

      if (!_usesMaxLengthTruncation && overflows != _hasLayoutOverflow) {
        setState(() => _hasLayoutOverflow = overflows);
      }
    });

    final textWidget = Text(
      _displayText,
      key: _textKey,
      style: _shouldShowPopover && widget.underlineOnTruncate
          ? (widget.style ?? const TextStyle()).copyWith(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dashed,
            )
          : widget.style,
      maxLines: widget.maxLines,
      overflow: TextOverflow.ellipsis,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: _shouldShowPopover
              ? GestureDetector(
                  onTap: _onTap,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: textWidget,
                  ),
                )
              : textWidget,
        ),
        if (widget.showCopyButton) ...[
          SizedBox(width: widget.copyButtonSpacing),
          _CopyButton(
            value: widget.text,
            label: widget.copyLabel!,
            onCopied: widget.onCopied,
          ),
        ],
      ],
    );
  }
}

/// Shows [text] in full, selectable, in a dialog that closes on a tap outside.
///
/// Without a [title] the text sits centred on its own, which is how
/// [TruncatedTextPopover] reveals a value it had to shorten. With one, the
/// dialog gets a header (the [title] after an optional [icon]) and the text
/// sits start-aligned in a bordered well below it: the form for showing one
/// labelled value, such as a mint or relay URL.
///
/// [style] is merged over the dialog's own text style. A [copyLabel] adds a
/// copy button with that label; it writes [text] to the clipboard and then
/// calls [onCopied], where the app shows its confirmation.
Future<void> showFullTextDialog(
  BuildContext context, {
  required String text,
  String? title,
  IconData? icon,
  TextStyle? style,
  String? copyLabel,
  VoidCallback? onCopied,
}) => showDialog<void>(
  context: context,
  builder: (context) => _FullTextDialog(
    text: text,
    title: title,
    icon: icon,
    style: style,
    copyLabel: copyLabel,
    onCopied: onCopied,
  ),
);

class _FullTextDialog extends StatelessWidget {
  const _FullTextDialog({
    required this.text,
    required this.title,
    required this.icon,
    required this.style,
    required this.copyLabel,
    required this.onCopied,
  });

  final String text;
  final String? title;
  final IconData? icon;
  final TextStyle? style;
  final String? copyLabel;
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final title = this.title;

    // Deliberately overrides the trigger's style: the dialog shows the value
    // plainly, without the dashed underline that marks it as truncated.
    final textStyle = (style ?? const TextStyle()).copyWith(
      fontSize: 14,
      color: colors.text300,
      decoration: TextDecoration.none,
    );

    final copyButton = copyLabel == null
        ? null
        : _CopyButton(
            value: text,
            label: copyLabel!,
            onCopied: onCopied,
            labeled: true,
          );

    final Widget content;

    if (title == null) {
      content = Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: SelectableText(
                  text,
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
            ),
            if (copyButton != null) ...[const SizedBox(height: 12), copyButton],
          ],
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8,
              children: [
                if (icon case final icon?)
                  Icon(icon, size: 16, color: colors.brand200),
                Expanded(
                  child: Text(title, style: context.bitcrText.textSmMedium()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(BitcrRadius.md),
                  border: Border.all(color: colors.divider75),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    text,
                    style: textStyle.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            if (copyButton != null) ...[
              const SizedBox(height: 12),
              Center(child: copyButton),
            ],
          ],
        ),
      );
    }

    return Dialog(
      backgroundColor: colors.elevation50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BitcrRadius.lg),
        side: BorderSide(color: colors.divider75),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: title == null ? 320 : 480,
          maxWidth: 400,
        ),
        child: content,
      ),
    );
  }
}

/// Copy button
class _CopyButton extends StatelessWidget {
  const _CopyButton({
    required this.value,
    required this.label,
    required this.onCopied,
    this.labeled = false,
  });

  final String value;
  final String label;
  final VoidCallback? onCopied;
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: 16,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      tooltip: label,
      icon: labeled
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons200.copy, size: 16),
                const SizedBox(width: 4),
                Text(label, style: const TextStyle(fontSize: 13)),
              ],
            )
          : const Icon(LucideIcons200.copy),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        onCopied?.call();
      },
    );
  }
}
