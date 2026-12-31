import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/widgets/metrics_text.dart';

/// Show-card backgrounds for **Your shows** and **Latest episodes** thumbs.
const podcastShowCardBackgroundAssets = <String>[
  'assets/images/podcast_show_card_0.png',
  'assets/images/podcast_show_card_1.png',
  'assets/images/podcast_show_card_2.png',
];

String podcastShowCardAssetFor(int artworkVariant) {
  return podcastShowCardBackgroundAssets[
      artworkVariant % podcastShowCardBackgroundAssets.length];
}

class MetricsPodcastArtwork extends StatelessWidget {
  const MetricsPodcastArtwork({
    super.key,
    required this.variant,
    this.size = 72,
    this.borderRadius,
    this.title,
    this.titleInside = false,
  });

  final int variant;
  final double size;
  final BorderRadius? borderRadius;
  final String? title;
  final bool titleInside;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? MetricsRadius.lgAll;
    final asset = podcastShowCardAssetFor(variant);

    Widget imageLayer = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
    );

    if (title != null && titleInside) {
      return ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageLayer,
              Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: MetricsText(
                    title!,
                    variant: MetricsTextVariant.titleMedium,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: imageLayer,
      ),
    );
  }

}

/// Cover art on the continue-listening card (left thumbnail).
const podcastsContinueCoverArtAsset =
    'assets/images/podcasts_continue_cover_art.png';

class MetricsPodcastContinueArtwork extends StatelessWidget {
  const MetricsPodcastContinueArtwork({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        podcastsContinueCoverArtAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}