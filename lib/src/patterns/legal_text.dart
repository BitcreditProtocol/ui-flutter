import 'package:bitcr_ui/src/core/button.dart';
import 'package:bitcr_ui/src/core/scroll_hint.dart';
import 'package:bitcr_ui/src/navigation/navigate_back_button.dart';
import 'package:bitcr_ui/src/navigation/topbar.dart';
import 'package:bitcr_ui/src/navigation/topbar_action_button.dart';
import 'package:bitcr_ui/src/overlays/bottom_drawer.dart';
import 'package:bitcr_ui/src/patterns/scrollable_page.dart';
import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/fonts.dart';
import 'package:bitcr_ui/src/theme/spacing.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// One part of a [LegalDocument]: an optional [heading] over [text].
///
/// Blank lines in [text] separate paragraphs; a single newline breaks a line
/// within one.
class LegalSection {
  const LegalSection({this.heading, required this.text});

  final String? heading;
  final String text;

  List<String> get paragraphs => text
      .split('\n\n')
      .map((paragraph) => paragraph.trim())
      .where((paragraph) => paragraph.isNotEmpty)
      .toList();
}

/// A legal text as the app supplies it — terms, a legal notice, a privacy
/// policy. Everything in it is the app's copy; nothing here is translated.
///
/// [emphasis] picks out a lead-in to set in bold, line by line: a line it
/// matches is drawn as group 1 in bold, then group 2 after a space. For
/// numbered rules such as `§3 Fees: …`, pass `RegExp(r'^(§\d+\s+[^:]+:)\s*(.*)$')`.
///
/// [footnote] closes the text in a smaller type: a "last updated" date, the
/// issuer's details.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.sections,
    this.footnote,
    this.emphasis,
  });

  /// A text with no sections of its own.
  LegalDocument.plain({
    required this.title,
    required String body,
    this.footnote,
    this.emphasis,
  }) : sections = [LegalSection(text: body)];

  final String title;
  final List<LegalSection> sections;
  final String? footnote;
  final RegExp? emphasis;

  /// [line] split into its bold lead-in and the rest, or null when
  /// [emphasis] doesn't match it.
  ({String lead, String rest})? _emphasised(String line) {
    final match = emphasis?.firstMatch(line);
    if (match == null || match.groupCount < 1) return null;

    return (
      lead: match.group(1) ?? '',
      rest: match.groupCount >= 2 ? match.group(2) ?? '' : '',
    );
  }
}

/// Hands a rendered PDF to the app, which shares or saves it — `share_plus`,
/// `path_provider` and the like stay out of this package.
///
/// [origin] is the share button's rect in global coordinates, for the popover
/// an iPad anchors the share sheet to.
typedef LegalPdfShare = Future<void> Function(
  Uint8List bytes,
  String filename,
  Rect? origin,
);

/// Reports a failed render or share. Without one the error goes to
/// [FlutterError.reportError].
typedef LegalShareErrorCallback = void Function(
  Object error,
  StackTrace stackTrace,
);

/// Renders [document] as an A4 PDF in Geist, the way [LegalText] lays it out.
///
/// [regular] and [bold] default to the Geist weights this package ships;
/// pass others for a script Geist doesn't cover.
Future<Uint8List> buildLegalPdf(
  LegalDocument document, {
  pw.Font? regular,
  pw.Font? bold,
}) async {
  final base =
      regular ?? pw.Font.ttf(await rootBundle.load(BitcrFonts.regular));
  final strong =
      bold ?? pw.Font.ttf(await rootBundle.load(BitcrFonts.semiBold));

  const bodySize = 11.0;
  const body = pw.TextStyle(fontSize: bodySize, lineSpacing: 3);

  pw.Widget line(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: BitcrSpacing.xxs),
    child: switch (document._emphasised(text)) {
      (:final lead, :final rest) => pw.RichText(
        text: pw.TextSpan(
          style: body,
          children: [
            pw.TextSpan(
              text: lead,
              style: pw.TextStyle(font: strong),
            ),
            if (rest.isNotEmpty) pw.TextSpan(text: ' $rest'),
          ],
        ),
      ),
      null => pw.Text(text, style: body),
    },
  );

  final pdf = pw.Document(title: document.title);

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      theme: pw.ThemeData.withFont(base: base, bold: strong),
      build: (context) => [
        pw.Text(
          document.title,
          style: pw.TextStyle(font: strong, fontSize: 16),
        ),
        pw.SizedBox(height: BitcrSpacing.lg),
        for (final section in document.sections) ...[
          if (section.heading case final heading?) ...[
            pw.Text(heading, style: pw.TextStyle(font: strong, fontSize: 13)),
            pw.SizedBox(height: 10),
          ],
          for (final paragraph in section.paragraphs) ...[
            for (final text in paragraph.split('\n')) line(text),
            pw.SizedBox(height: 10),
          ],
        ],
        if (document.footnote case final footnote?)
          pw.Text(
            footnote,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
      ],
    ),
  );

  return pdf.save();
}

/// The body of a [LegalDocument]: each section's heading over its
/// paragraphs, then the footnote. The title is left to the screen's top bar.
///
/// It doesn't scroll; put it in a [ScrollablePage] or a scroll view.
class LegalText extends StatelessWidget {
  const LegalText({super.key, required this.document, this.textStyle});

  final LegalDocument document;

  /// Overrides the paragraph style.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final body =
        textStyle ?? context.bitcrText.textSmRegular(color: colors.black);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, section) in document.sections.indexed) ...[
          if (index > 0) const SizedBox(height: BitcrSpacing.lg),
          if (section.heading case final heading?) ...[
            Text(
              heading,
              style: context.bitcrText.textMdMedium(color: colors.text300),
            ),
            const SizedBox(height: BitcrSpacing.md),
          ],
          for (final (index, paragraph) in section.paragraphs.indexed) ...[
            if (index > 0) const SizedBox(height: BitcrSpacing.md),
            Text.rich(_paragraph(paragraph), style: body),
          ],
        ],
        if (document.footnote case final footnote?) ...[
          const SizedBox(height: BitcrSpacing.lg),
          Text(
            footnote,
            style: context.bitcrText.textXsMedium(color: colors.text200),
          ),
        ],
      ],
    );
  }

  TextSpan _paragraph(String paragraph) => TextSpan(
    children: [
      for (final (index, line) in paragraph.split('\n').indexed) ...[
        if (index > 0) const TextSpan(text: '\n'),
        ...switch (document._emphasised(line)) {
          (:final lead, :final rest) => [
            TextSpan(
              text: lead,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (rest.isNotEmpty) TextSpan(text: ' $rest'),
          ],
          null => [TextSpan(text: line)],
        },
      ],
    ],
  );
}

/// The top-bar button that renders [document] to PDF and passes it to
/// [onShare], with a spinner while that runs. A second tap while busy is
/// ignored.
class LegalShareButton extends StatefulWidget {
  const LegalShareButton({
    super.key,
    required this.document,
    required this.onShare,
    this.filename = LegalShareButton.defaultFilename,
    this.semanticLabel,
    this.icon = LucideIcons300.download,
    this.onError,
    this.regularFont,
    this.boldFont,
  });

  final LegalDocument document;
  final LegalPdfShare onShare;
  final String filename;
  final String? semanticLabel;
  final IconData icon;
  final LegalShareErrorCallback? onError;
  final pw.Font? regularFont;
  final pw.Font? boldFont;

  static const String defaultFilename = 'legal-notice.pdf';

  @override
  State<LegalShareButton> createState() => _LegalShareButtonState();
}

class _LegalShareButtonState extends State<LegalShareButton> {
  var _isSharing = false;

  Future<void> _share() async {
    if (_isSharing) return;

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    setState(() => _isSharing = true);

    try {
      final bytes = await buildLegalPdf(
        widget.document,
        regular: widget.regularFont,
        bold: widget.boldFont,
      );
      await widget.onShare(bytes, widget.filename, origin);
    } catch (error, stack) {
      if (widget.onError case final onError?) {
        onError(error, stack);
      } else {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'bitcr_ui',
            context: ErrorDescription('while sharing a legal text as PDF'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => TopbarActionButton(
    icon: widget.icon,
    semanticLabel: widget.semanticLabel,
    tooltip: widget.semanticLabel,
    isLoading: _isSharing,
    onPressed: _share,
  );
}

/// A legal text in a bottom drawer: the title and a close button on top, a
/// share button when [onShare] is set, the scrolling text and a Close button
/// below. Open it with [showLegalDrawer].
class LegalDrawer extends StatelessWidget {
  const LegalDrawer({
    super.key,
    required this.document,
    required this.closeLabel,
    this.onShare,
    this.shareLabel,
    this.filename = LegalShareButton.defaultFilename,
    this.onShareError,
    this.scrollHintLabel,
    this.maxHeightFactor = 0.9,
  });

  final LegalDocument document;
  final String closeLabel;
  final LegalPdfShare? onShare;
  final String? shareLabel;
  final String filename;
  final LegalShareErrorCallback? onShareError;
  final String? scrollHintLabel;

  /// The share of the screen height the drawer may take.
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: BottomDrawer(
        title: document.title,
        closeSemanticLabel: closeLabel,
        onClose: () => Navigator.of(context).pop(),
        trail: switch (onShare) {
          final onShare? => LegalShareButton(
            document: document,
            onShare: onShare,
            filename: filename,
            semanticLabel: shareLabel,
            onError: onShareError,
          ),
          null => null,
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: ScrollHint(
                backgroundColor: Material.maybeOf(context)?.color,
                semanticLabel: scrollHintLabel,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: LegalText(document: document),
                ),
              ),
            ),
            const SizedBox(height: BitcrSpacing.xxl),
            Button(
              variant: ButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
              child: Text(closeLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [document] in a [LegalDrawer].
Future<void> showLegalDrawer(
  BuildContext context, {
  required LegalDocument document,
  required String closeLabel,
  LegalPdfShare? onShare,
  String? shareLabel,
  String filename = LegalShareButton.defaultFilename,
  LegalShareErrorCallback? onShareError,
  String? scrollHintLabel,
}) => showBottomDrawer<void>(
  context,
  builder: (_) => LegalDrawer(
    document: document,
    closeLabel: closeLabel,
    onShare: onShare,
    shareLabel: shareLabel,
    filename: filename,
    onShareError: onShareError,
    scrollHintLabel: scrollHintLabel,
  ),
);

/// The labels of a [LegalPage]'s accept and decline buttons.
class LegalPageActions {
  const LegalPageActions({
    required this.acceptLabel,
    required this.declineLabel,
  });

  final String acceptLabel;
  final String declineLabel;
}

/// A legal text as a full screen: back button, title and share button on
/// top, the scrolling text, and — with [actions] — Accept and Decline
/// buttons pinned below it.
///
/// The page pops `true` on accept and `false` on back or decline, unless
/// [onAccept], [onDecline] or [onBack] take over (for a router that doesn't
/// pop with a result). [showLegalPage] pushes it and returns the answer.
class LegalPage extends StatelessWidget {
  const LegalPage({
    super.key,
    required this.document,
    this.onShare,
    this.shareLabel,
    this.filename = LegalShareButton.defaultFilename,
    this.onShareError,
    this.actions,
    this.onAccept,
    this.onDecline,
    this.onBack,
    this.scrollHintLabel,
    this.backgroundColor,
  });

  final LegalDocument document;
  final LegalPdfShare? onShare;
  final String? shareLabel;
  final String filename;
  final LegalShareErrorCallback? onShareError;
  final LegalPageActions? actions;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onBack;
  final String? scrollHintLabel;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = BitcrColors.of(context);
    final background = backgroundColor ?? colors.elevation50;
    final actions = this.actions;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BitcrSpacing.xl,
                BitcrSpacing.sm,
                BitcrSpacing.xl,
                0,
              ),
              child: Topbar(
                lead: NavigateBackButton(
                  onPressed: onBack ?? () => Navigator.of(context).pop(false),
                ),
                middle: Text(
                  document.title,
                  textAlign: TextAlign.center,
                  style: context.bitcrText.textMdMedium(color: colors.text300),
                ),
                trail: switch (onShare) {
                  final onShare? => LegalShareButton(
                    document: document,
                    onShare: onShare,
                    filename: filename,
                    semanticLabel: shareLabel,
                    onError: onShareError,
                  ),
                  null => null,
                },
              ),
            ),
            const SizedBox(height: BitcrSpacing.xl),
            Expanded(
              child: ScrollablePage(
                padding: const EdgeInsets.symmetric(
                  horizontal: BitcrSpacing.xl,
                ),
                addSafeAreaBottomInset: actions == null,
                backgroundColor: background,
                scrollHintSemanticLabel: scrollHintLabel,
                children: [
                  LegalText(document: document),
                  const SizedBox(height: 56),
                ],
              ),
            ),
            if (actions != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BitcrSpacing.xl,
                    BitcrSpacing.lg,
                    BitcrSpacing.xl,
                    BitcrSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: BitcrSpacing.sm,
                    children: [
                      Button(
                        onPressed:
                            onAccept ?? () => Navigator.of(context).pop(true),
                        child: Text(actions.acceptLabel),
                      ),
                      Button(
                        variant: ButtonVariant.outline,
                        onPressed:
                            onDecline ?? () => Navigator.of(context).pop(false),
                        child: Text(actions.declineLabel),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pushes a [LegalPage] and completes with whether the user accepted.
/// Leaving any other way — back, decline, a system gesture — is `false`.
Future<bool> showLegalPage(
  BuildContext context, {
  required LegalDocument document,
  LegalPdfShare? onShare,
  String? shareLabel,
  String filename = LegalShareButton.defaultFilename,
  LegalShareErrorCallback? onShareError,
  LegalPageActions? actions,
  String? scrollHintLabel,
}) async {
  final accepted = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => LegalPage(
        document: document,
        onShare: onShare,
        shareLabel: shareLabel,
        filename: filename,
        onShareError: onShareError,
        actions: actions,
        scrollHintLabel: scrollHintLabel,
      ),
    ),
  );

  return accepted ?? false;
}
