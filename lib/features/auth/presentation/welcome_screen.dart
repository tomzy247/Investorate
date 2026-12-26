import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.bgBrand,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(MetricsSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: MetricsSpacing.sm,
                  vertical: MetricsSpacing.xs,
                ),
                color: colors.bgHighlight,
                child: const MetricsText(
                  'NAIRAMETRICS',
                  variant: MetricsTextVariant.labelMedium,
                  tone: MetricsTextTone.onHighlight,
                ),
              ),
              const SizedBox(height: MetricsSpacing.lg),
              const MetricsText(
                'METRICS',
                variant: MetricsTextVariant.displayLarge,
                tone: MetricsTextTone.onBrand,
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsText(
                'The day’s important financial news, in minutes.',
                variant: MetricsTextVariant.bodyLarge,
                color: colors.textOnBrand.withValues(alpha: 0.86),
              ),
              const Spacer(),
              MetricsButton(
                label: 'Continue as guest',
                variant: MetricsButtonVariant.primary,
                onPressed: () async {
                  await ref.read(authProvider.notifier).continueAsGuest();
                  if (context.mounted) context.go('/news');
                },
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsButton(
                label: 'Sign in or create account',
                variant: MetricsButtonVariant.secondary,
                onPressed: () => context.push('/auth'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
