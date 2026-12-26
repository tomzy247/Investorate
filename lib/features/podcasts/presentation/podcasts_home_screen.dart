import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_avatar_button.dart';
import '../../../core/widgets/metrics_states.dart';
import '../../../core/widgets/metrics_text.dart';
import '../data/mock_podcast_data.dart';

class PodcastsHomeScreen extends ConsumerWidget {
  const PodcastsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final shows = ref.watch(showsProvider);
    final featuredEpisode = mockEpisodes.first;

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Podcasts',
          variant: MetricsTextVariant.headlineSmall,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: MetricsSpacing.sm),
            child: MetricsAvatarButton(
              size: 32,
              onPressed: () => context.push('/profile'),
            ),
          ),
        ],
      ),
      body: shows.when(
        loading: () => const MetricsLoadingState(label: 'Loading shows'),
        error: (_, _) => MetricsErrorState(
          message: 'Shows could not be loaded.',
          onRetry: () => ref.invalidate(showsProvider),
        ),
        data: (items) {
          final featured = items.firstWhere((show) => show.featured);
          return ListView(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            children: [
              const MetricsText(
                'Featured',
                variant: MetricsTextVariant.headlineSmall,
              ),
              const SizedBox(height: MetricsSpacing.md),
              Material(
                color: colors.bgBrand,
                borderRadius: MetricsRadius.xlAll,
                child: InkWell(
                  borderRadius: MetricsRadius.xlAll,
                  onTap: () => context.push('/podcasts/episode/${featuredEpisode.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(MetricsSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MetricsText(
                          featured.title,
                          variant: MetricsTextVariant.labelMedium,
                          color: colors.bgHighlight,
                        ),
                        const SizedBox(height: MetricsSpacing.sm),
                        MetricsText(
                          featuredEpisode.title,
                          variant: MetricsTextVariant.headlineSmall,
                          tone: MetricsTextTone.onBrand,
                        ),
                        const SizedBox(height: MetricsSpacing.sm),
                        MetricsText(
                          featuredEpisode.description,
                          color: colors.textOnBrand.withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              const MetricsText(
                'Shows',
                variant: MetricsTextVariant.headlineSmall,
              ),
              const SizedBox(height: MetricsSpacing.md),
              for (final show in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: MetricsRadius.mdAll,
                    child: Image.network(
                      show.artworkUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 56,
                        height: 56,
                        color: colors.bgSubtle,
                      ),
                    ),
                  ),
                  title: MetricsText(show.title),
                  subtitle: MetricsText(
                    show.host,
                    tone: MetricsTextTone.secondary,
                  ),
                  onTap: () => context.push('/podcasts/show/${show.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
