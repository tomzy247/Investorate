import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

abstract final class MetricsIcons {
  static const search = 'assets/icons/search.svg';
  static const avatar = 'assets/icons/avatar.svg';
  static const like = 'assets/icons/like.svg';
  static const save = 'assets/icons/save.svg';
  static const share = 'assets/icons/share.svg';
  static const tabNews = 'assets/icons/tab_news.png';
  static const tabVideos = 'assets/icons/tab_videos.png';
  static const tabPodcasts = 'assets/icons/tab_podcasts.png';
  static const tabForum = 'assets/icons/tab_forum.png';
}

/// Renders a bundled PNG or SVG icon. Pass [color] to tint a single-color glyph.
class MetricsIcon extends StatelessWidget {
  const MetricsIcon({
    super.key,
    required this.asset,
    this.color,
    this.size = 24,
  });

  final String asset;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (asset.endsWith('.svg')) {
      return SvgPicture.asset(
        asset,
        width: size,
        height: size,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      );
    }

    return Image.asset(
      asset,
      width: size,
      height: size,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}
