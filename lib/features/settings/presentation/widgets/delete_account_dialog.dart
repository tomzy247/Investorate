import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_button.dart';
import '../../../../core/widgets/metrics_text.dart';

Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => const DeleteAccountDialog(),
  );
  return result ?? false;
}

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: MetricsRadius.xlAll),
      insetPadding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.xxl),
      child: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MetricsText(
              'Delete your account?',
              variant: MetricsTextVariant.headlineSmall,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: MetricsSpacing.md),
            const MetricsText(
              'This permanently removes your saved stories, followed shows '
              'and listening history. You can’t undo this.',
              variant: MetricsTextVariant.bodyMedium,
              tone: MetricsTextTone.secondary,
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: MetricsSpacing.xxxl),
            MetricsButton(
              label: 'Delete account',
              variant: MetricsButtonVariant.destructive,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: MetricsSpacing.md),
            MetricsButton(
              label: 'Cancel',
              variant: MetricsButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}