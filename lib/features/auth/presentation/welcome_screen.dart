import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_snackbar.dart';
import '../../../core/widgets/metrics_text.dart';
import '../../../core/widgets/metrics_ticker_chip.dart';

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
              const Wrap(
                spacing: MetricsSpacing.sm,
                runSpacing: MetricsSpacing.sm,
                children: [
                  MetricsTickerChip(ticker: 'NGXASI', change: 2.35),
                  MetricsTickerChip(ticker: 'MTNN', change: -1.12),
                ],
              ),
              const SizedBox(height: 24),
              const MetricsText(
                'METRICS',
                variant: MetricsTextVariant.displayLarge,
                tone: MetricsTextTone.onBrand,
                fontWeight: FontWeight.w700,
                fontSize: 36,
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsText(
                'Markets, money and business news from Nairametrics. '
                'Read, watch and listen in one app.',
                variant: MetricsTextVariant.bodyLarge,
                color: colors.textOnBrand.withValues(alpha: 0.86),
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              MetricsButton(
                label: 'Create account',
                onPressed: () => context.push('/auth'),
              ),
              const SizedBox(height: MetricsSpacing.md),
              MetricsButton(
                label: 'Sign in',
                variant: MetricsButtonVariant.secondary,
                onPressed: () => context.push('/auth'),
              ),
              // const SizedBox(height: MetricsSpacing.sm),
              Center(
                child: TextButton(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).continueAsGuest();
                    if (!context.mounted) return;
                    showMetricsSnackBar(
                      context,
                      'Continuing without an account.',
                    );
                    context.go('/news');
                  },
                  child: const MetricsText(
                    'Continue without an account',
                    variant: MetricsTextVariant.labelLarge,
                    tone: MetricsTextTone.onBrand,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}