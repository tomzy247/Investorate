import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../application/video_pip_notifier.dart';

class MetricsVideoPipFloater extends ConsumerStatefulWidget {
  const MetricsVideoPipFloater({super.key});

  @override
  ConsumerState<MetricsVideoPipFloater> createState() =>
      _MetricsVideoPipFloaterState();
}

class _MetricsVideoPipFloaterState extends ConsumerState<MetricsVideoPipFloater> {
  static const _width = 112.0;
  static const _height = 200.0;

  Offset? _offset;

  @override
  Widget build(BuildContext context) {
    final pip = ref.watch(videoPipProvider);
    if (!pip.active || pip.video == null) return const SizedBox.shrink();

    final media = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final defaultOffset = Offset(
      media.width - _width - MetricsSpacing.lg,
      media.height - _height - padding.bottom - 88,
    );
    final position = _offset ?? defaultOffset;
    final controller = ref.read(videoPipProvider.notifier).controller;
    final playing = pip.playing;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      left: position.dx.clamp(
        MetricsSpacing.sm,
        media.width - _width - MetricsSpacing.sm,
      ),
      top: position.dy.clamp(
        padding.top + MetricsSpacing.sm,
        media.height - _height - padding.bottom - MetricsSpacing.sm,
      ),
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            final next = (position + details.delta);
            _offset = Offset(
              next.dx.clamp(
                MetricsSpacing.sm,
                media.width - _width - MetricsSpacing.sm,
              ),
              next.dy.clamp(
                padding.top + MetricsSpacing.sm,
                media.height - _height - padding.bottom - MetricsSpacing.sm,
              ),
            );
          });
        },
        child: Material(
          elevation: 12,
          shadowColor: Colors.black.withValues(alpha: isDark ? 0.6 : 0.25),
          borderRadius: BorderRadius.circular(MetricsRadius.md),
          clipBehavior: Clip.antiAlias,
          color: isDark ? MetricsPrimitives.navy900 : MetricsPrimitives.gray0,
          child: SizedBox(
            width: _width,
            height: _height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (pip.ready && controller != null)
                  FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: controller.value.size.width,
                      height: controller.value.size.height,
                      child: VideoPlayer(controller),
                    ),
                  )
                else
                  Image.network(
                    pip.video!.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Colors.black,
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.35),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () =>
                          ref.read(videoPipProvider.notifier).dismiss(),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close, color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ),
                if (!playing)
                  Center(
                    child: Material(
                      color: Colors.black38,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        iconSize: 36,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: () =>
                            ref.read(videoPipProvider.notifier).togglePlay(),
                        icon: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        final id = pip.video!.id;
                        await ref.read(videoPipProvider.notifier).dismiss();
                        if (!context.mounted) return;
                        context.go('/videos/$id');
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          MetricsSpacing.sm,
                          MetricsSpacing.sm,
                          MetricsSpacing.sm,
                          MetricsSpacing.sm,
                        ),
                        child: MetricsText(
                          'Back to video · ${formatDuration(pip.position)}',
                          variant: MetricsTextVariant.labelSmall,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
                if (playing)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () =>
                          ref.read(videoPipProvider.notifier).togglePlay(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}