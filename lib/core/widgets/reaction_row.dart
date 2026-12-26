import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import '../tokens/metrics_spacing.dart';
import 'metrics_text.dart';

enum StoryReaction { up, fire, down }

class ReactionRow extends StatelessWidget {
  const ReactionRow({
    super.key,
    required this.upCount,
    required this.fireCount,
    required this.downCount,
    required this.selected,
    required this.onReact,
    required this.saved,
    required this.onSave,
    required this.onShare,
  });

  final int upCount;
  final int fireCount;
  final int downCount;
  final StoryReaction? selected;
  final ValueChanged<StoryReaction> onReact;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ReactionButton(
          icon: Icons.thumb_up_alt_outlined,
          selectedIcon: Icons.thumb_up_alt,
          count: upCount,
          selected: selected == StoryReaction.up,
          onTap: () => onReact(StoryReaction.up),
          semanticLabel: 'Thumbs up',
        ),
        const SizedBox(width: MetricsSpacing.md),
        _ReactionButton(
          icon: Icons.local_fire_department_outlined,
          selectedIcon: Icons.local_fire_department,
          count: fireCount,
          selected: selected == StoryReaction.fire,
          onTap: () => onReact(StoryReaction.fire),
          semanticLabel: 'Fire',
        ),
        const SizedBox(width: MetricsSpacing.md),
        _ReactionButton(
          icon: Icons.thumb_down_alt_outlined,
          selectedIcon: Icons.thumb_down_alt,
          count: downCount,
          selected: selected == StoryReaction.down,
          onTap: () => onReact(StoryReaction.down),
          semanticLabel: 'Thumbs down',
        ),
        const Spacer(),
        IconButton(
          tooltip: saved ? 'Remove saved story' : 'Save story',
          onPressed: onSave,
          icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
        ),
        IconButton(
          tooltip: 'Share',
          onPressed: onShare,
          icon: const Icon(Icons.ios_share),
        ),
      ],
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.icon,
    required this.selectedIcon,
    required this.count,
    required this.selected,
    required this.onTap,
    required this.semanticLabel,
  });

  final IconData icon;
  final IconData selectedIcon;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.iconAccent : colors.iconSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MetricsSpacing.xs,
          vertical: MetricsSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(selected ? selectedIcon : icon, size: 18, color: color),
            const SizedBox(width: MetricsSpacing.xs),
            MetricsText(
              '$count',
              variant: MetricsTextVariant.labelMedium,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
