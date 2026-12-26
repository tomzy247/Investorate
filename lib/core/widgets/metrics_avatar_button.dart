import 'package:flutter/material.dart';

import 'metrics_icon.dart';

class MetricsAvatarButton extends StatelessWidget {
  const MetricsAvatarButton({
    super.key,
    required this.onPressed,
    this.size = 40,
  });

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Profile',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: MetricsIcon(
          asset: MetricsIcons.avatar,
          size: size,
        ),
      ),
    );
  }
}
