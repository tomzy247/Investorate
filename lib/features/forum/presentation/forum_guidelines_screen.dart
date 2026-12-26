import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_forum_data.dart';

class ForumGuidelinesScreen extends ConsumerWidget {
  const ForumGuidelinesScreen({super.key, this.requireAccept = false});

  final bool requireAccept;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Community guidelines',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          const MetricsText(
            communityGuidelines,
            variant: MetricsTextVariant.bodyLarge,
          ),
          if (requireAccept) ...[
            const SizedBox(height: MetricsSpacing.xxl),
            MetricsButton(
              label: 'I agree',
              onPressed: () async {
                await ref
                    .read(forumEngagementProvider.notifier)
                    .acceptGuidelines();
                if (context.mounted) context.pop(true);
              },
            ),
          ],
        ],
      ),
    );
  }
}
