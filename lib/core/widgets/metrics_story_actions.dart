import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_icon.dart';

class MetricsStoryActions extends StatelessWidget {
  const MetricsStoryActions({
    super.key,
    required this.liked,
    required this.saved,
    required this.onLike,
    required this.onSave,
    required this.onShare,
  });

  final bool liked;
  final bool saved;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionIcon(
          tooltip: liked ? 'Unlike' : 'Like',
          asset: MetricsIcons.like,
          color: liked ? colors.iconAccent : colors.iconSecondary,
          onPressed: onLike,
        ),
        const SizedBox(width: MetricsSpacing.md),
        _ActionIcon(
          tooltip: saved ? 'Remove saved story' : 'Save story',
          asset: MetricsIcons.save,
          color: saved ? colors.iconAccent : colors.iconSecondary,
          onPressed: onSave,
        ),
        const SizedBox(width: MetricsSpacing.md),
        _ActionIcon(
          tooltip: 'Share',
          asset: MetricsIcons.share,
          color: colors.iconSecondary,
          onPressed: onShare,
        ),
      ],
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.tooltip,
    required this.asset,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final String asset;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      icon: MetricsIcon(asset: asset, size: 22, color: color),
    );
  }
}
