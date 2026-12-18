import 'package:bitcr_ui/src/theme/colors.dart';
import 'package:bitcr_ui/src/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The error line under a form field; takes no space while [message] is
/// null.
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;

    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 2, right: 16),
      child: Text(
        message,
        style: context.bitcrText.textXsRegular(
          color: BitcrColors.of(context).signalError,
        ),
      ),
    );
  }
}
