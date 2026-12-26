import 'package:flutter/material.dart';

import '../tokens/metrics_colors.dart';
import 'metrics_icon.dart';

class MetricsIconButton extends StatelessWidget {
  const MetricsIconButton({
    super.key,
    required this.asset,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.size = 24,
  });

  final String asset;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: MetricsIcon(
        asset: asset,
        size: size,
        color: color ?? context.colors.iconPrimary,
      ),
    );
  }
}

class MetricsSearchButton extends StatelessWidget {
  const MetricsSearchButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return MetricsIconButton(
      asset: MetricsIcons.search,
      tooltip: 'Search',
      onPressed: onPressed,
    );
  }
}
