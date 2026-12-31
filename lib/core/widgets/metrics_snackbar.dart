import 'package:flutter/material.dart';

import 'metrics_text.dart';

void showMetricsSnackBar(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      content: MetricsText(
        message,
        tone: MetricsTextTone.onBrand,
      ),
    ),
  );
}

void showMetricsSuccess(BuildContext context, String message) =>
    showMetricsSnackBar(context, message);