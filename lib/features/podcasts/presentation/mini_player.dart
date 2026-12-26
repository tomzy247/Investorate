import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_text.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    if (!player.hasEpisode) return const SizedBox.shrink();
    final colors = context.colors;

    return Material(
      color: colors.bgSurfaceRaised,
      child: InkWell(
        onTap: () => context.push('/podcasts/episode/${player.episode!.id}'),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              Icon(Icons.graphic_eq, color: colors.iconAccent),
              const SizedBox(width: MetricsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MetricsText(
                      player.episode!.title,
                      variant: MetricsTextVariant.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    MetricsText(
                      player.show?.title ?? '',
                      variant: MetricsTextVariant.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: player.playing ? 'Pause' : 'Play',
                onPressed: () => ref.read(playerProvider.notifier).toggle(),
                icon: Icon(player.playing ? Icons.pause : Icons.play_arrow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
