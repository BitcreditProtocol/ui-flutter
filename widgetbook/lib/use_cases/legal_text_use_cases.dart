import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _document = LegalDocument(
  title: 'Legal notice',
  sections: [
    LegalSection(
      heading: 'Summary',
      text: [
        for (var i = 1; i <= 4; i++)
          'Paragraph $i. This text is supplied by the app, in the app\'s '
              'language; the component only lays it out, and renders the same '
              'content to a PDF when the share button is tapped.',
      ].join('\n\n'),
    ),
    const LegalSection(
      heading: 'Rules',
      text:
          '§1 Scope: these rules apply to every bill issued in the app.\n'
          '§2 Fees: no fees are charged for issuing a bill.\n'
          '§3 Liability: the issuer is liable for the bill as written.',
    ),
  ],
  footnote: 'Last updated 1 January 2026',
  emphasis: RegExp(r'^(§\d+\s+[^:]+:)\s*(.*)$'),
);

/// Stands in for the app's share_plus call.
Future<void> _share(BuildContext context, int bytes, String filename) async =>
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text('$filename: $bytes bytes')));

/// Opens the drawer; tap the download button to render the PDF.
@widgetbook.UseCase(name: 'Drawer', type: LegalDrawer)
Widget legalDrawer(BuildContext context) => Center(
  child: Button(
    onPressed: () => showLegalDrawer(
      context,
      document: _document,
      closeLabel: 'Close',
      shareLabel: 'Download',
      scrollHintLabel: 'Scroll to the end',
      onShare: (bytes, filename, _) => _share(context, bytes.length, filename),
    ),
    child: const Text('Show legal notice'),
  ),
);

/// The full-screen form, with the Accept and Decline buttons onboarding uses.
@widgetbook.UseCase(name: 'Page with actions', type: LegalPage)
Widget legalPage(BuildContext context) => LegalPage(
  document: _document,
  shareLabel: 'Download',
  onShare: (bytes, filename, _) => _share(context, bytes.length, filename),
  actions: const LegalPageActions(
    acceptLabel: 'Accept',
    declineLabel: 'Decline',
  ),
  onAccept: () {},
  onDecline: () {},
  onBack: () {},
);

@widgetbook.UseCase(name: 'Text', type: LegalText)
Widget legalText(BuildContext context) => SingleChildScrollView(
  padding: const EdgeInsets.all(BitcrSpacing.xl),
  child: LegalText(document: _document),
);
