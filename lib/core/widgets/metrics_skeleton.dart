import 'package:flutter/material.dart';

import '../tokens/metrics_radius.dart';
import '../tokens/metrics_spacing.dart';

/// Neutral placeholder fill — not theme accent colors.
const _kBone = Color(0xFFEAEDF2);
const _kBoneDim = Color(0xFFF4F6F8);
const _kBoneOnDark = Color(0x1FFFFFFF);

class MetricsSkeletonScope extends StatefulWidget {
  const MetricsSkeletonScope({
    super.key,
    required this.child,
    this.onDark = false,
  });

  final Widget child;
  final bool onDark;

  @override
  State<MetricsSkeletonScope> createState() => _MetricsSkeletonScopeState();
}

class _MetricsSkeletonScopeState extends State<MetricsSkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = 0.55 + _controller.value * 0.35;
        return Opacity(opacity: t, child: child);
      },
      child: _SkeletonTone(onDark: widget.onDark, child: widget.child),
    );
  }
}

class _SkeletonTone extends InheritedWidget {
  const _SkeletonTone({required this.onDark, required super.child});

  final bool onDark;

  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_SkeletonTone>()
            ?.onDark ??
        false;
  }

  @override
  bool updateShouldNotify(_SkeletonTone oldWidget) =>
      oldWidget.onDark != onDark;
}

class _Bone extends StatelessWidget {
  const _Bone({
    this.width,
    this.height = 12,
    this.radius = MetricsRadius.sm,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final onDark = _SkeletonTone.of(context);
    final fill = onDark ? _kBoneOnDark : _kBone;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius:
            circle ? null : BorderRadius.circular(radius),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
    );
  }
}

class _StoryCardSkeleton extends StatelessWidget {
  const _StoryCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kBoneDim,
        borderRadius: MetricsRadius.xlAll,
        border: Border.all(color: const Color(0xFFE8EAEE)),
      ),
      padding: const EdgeInsets.all(MetricsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Bone(width: 20, height: 20, radius: MetricsRadius.sm),
              const SizedBox(width: MetricsSpacing.sm),
              const _Bone(width: 64, height: 12),
              const SizedBox(width: MetricsSpacing.sm),
              const Expanded(child: _Bone(height: 12)),
            ],
          ),
          const SizedBox(height: MetricsSpacing.md),
          AspectRatio(
            aspectRatio: 16 / 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _kBone,
                borderRadius: BorderRadius.circular(MetricsRadius.lg),
              ),
            ),
          ),
          const SizedBox(height: MetricsSpacing.md),
          const _Bone(height: 16, radius: MetricsRadius.sm),
          const SizedBox(height: MetricsSpacing.sm),
          const _Bone(height: 16, width: 280, radius: MetricsRadius.sm),
          const SizedBox(height: MetricsSpacing.sm),
          const _Bone(height: 14, radius: MetricsRadius.sm),
          const SizedBox(height: MetricsSpacing.xs),
          const _Bone(height: 14, width: 240, radius: MetricsRadius.sm),
          const SizedBox(height: MetricsSpacing.lg),
          Row(
            children: [
              const _Bone(width: 56, height: 28, radius: MetricsRadius.full),
              const SizedBox(width: MetricsSpacing.sm),
              const _Bone(width: 56, height: 28, radius: MetricsRadius.full),
              const Spacer(),
              const _Bone(width: 28, height: 28, radius: MetricsRadius.sm),
              const SizedBox(width: MetricsSpacing.sm),
              const _Bone(width: 28, height: 28, radius: MetricsRadius.sm),
            ],
          ),
        ],
      ),
    );
  }
}

class MetricsTop10Skeleton extends StatelessWidget {
  const MetricsTop10Skeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MetricsSkeletonScope(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          MetricsSpacing.lg,
          MetricsSpacing.lg,
          MetricsSpacing.lg,
          MetricsSpacing.giant,
        ),
        children: [
          const _Bone(height: 36, radius: MetricsRadius.lg),
          const SizedBox(height: MetricsSpacing.lg),
          for (var i = 0; i < 3; i++) ...[
            const _StoryCardSkeleton(),
            const SizedBox(height: MetricsSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class MetricsArticleSkeleton extends StatelessWidget {
  const MetricsArticleSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MetricsSkeletonScope(
      child: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          const _Bone(width: 72, height: 12),
          const SizedBox(height: MetricsSpacing.md),
          const _Bone(height: 22),
          const SizedBox(height: MetricsSpacing.sm),
          const _Bone(height: 22, width: 300),
          const SizedBox(height: MetricsSpacing.sm),
          const _Bone(width: 140, height: 12),
          const SizedBox(height: MetricsSpacing.lg),
          AspectRatio(
            aspectRatio: 16 / 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _kBone,
                borderRadius: BorderRadius.circular(MetricsRadius.lg),
              ),
            ),
          ),
          const SizedBox(height: MetricsSpacing.xl),
          for (var i = 0; i < 8; i++) ...[
            const _Bone(height: 12),
            const SizedBox(height: MetricsSpacing.sm),
            if (i.isEven) ...[
              const _Bone(height: 12, width: 260),
              const SizedBox(height: MetricsSpacing.md),
            ],
          ],
        ],
      ),
    );
  }
}

class MetricsVideoFeedSkeleton extends StatelessWidget {
  const MetricsVideoFeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MetricsSkeletonScope(
      onDark: true,
      child: ColoredBox(
        color: const Color(0xFF0A0A0A),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: MetricsSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MetricsSpacing.lg,
                ),
                child: Row(
                  children: const [
                    _Bone(width: 88, height: 32, radius: MetricsRadius.full),
                    Spacer(),
                    _Bone(width: 36, height: 36, circle: true),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(MetricsSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _Bone(width: 200, height: 16),
                    SizedBox(height: MetricsSpacing.sm),
                    _Bone(height: 12),
                    SizedBox(height: MetricsSpacing.xs),
                    _Bone(width: 260, height: 12),
                    SizedBox(height: MetricsSpacing.xl),
                    Row(
                      children: [
                        _Bone(width: 48, height: 48, circle: true),
                        SizedBox(width: MetricsSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Bone(width: 120, height: 12),
                              SizedBox(height: MetricsSpacing.xs),
                              _Bone(height: 10, width: 80),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: MetricsSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForumPostSkeleton extends StatelessWidget {
  const _ForumPostSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: MetricsSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Bone(width: 44, height: 44, circle: true),
          SizedBox(width: MetricsSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Bone(width: 100, height: 12),
                    SizedBox(width: MetricsSpacing.sm),
                    _Bone(width: 40, height: 10),
                  ],
                ),
                SizedBox(height: MetricsSpacing.md),
                _Bone(height: 12),
                SizedBox(height: MetricsSpacing.xs),
                _Bone(height: 12),
                SizedBox(height: MetricsSpacing.xs),
                _Bone(width: 220, height: 12),
                SizedBox(height: MetricsSpacing.lg),
                _Bone(width: 160, height: 28, radius: MetricsRadius.full),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MetricsForumFeedSkeleton extends StatelessWidget {
  const MetricsForumFeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MetricsSkeletonScope(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          MetricsSpacing.lg,
          MetricsSpacing.sm,
          MetricsSpacing.lg,
          MetricsSpacing.giant,
        ),
        children: [
          Row(
            children: const [
              Expanded(child: _Bone(height: 36, radius: MetricsRadius.lg)),
            ],
          ),
          const SizedBox(height: MetricsSpacing.lg),
          const _Bone(height: 72, radius: MetricsRadius.lg),
          const SizedBox(height: MetricsSpacing.lg),
          for (var i = 0; i < 4; i++) const _ForumPostSkeleton(),
        ],
      ),
    );
  }
}

class MetricsPodcastsHomeSkeleton extends StatelessWidget {
  const MetricsPodcastsHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return MetricsSkeletonScope(
      child: ListView(
        padding: const EdgeInsets.only(bottom: MetricsSpacing.giant),
        children: [
          SizedBox(
            height: 200,
            child: ColoredBox(
              color: _kBoneDim,
              child: Padding(
                padding: const EdgeInsets.all(MetricsSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _Bone(width: 120, height: 14),
                    Spacer(),
                    _Bone(height: 22, width: 220),
                    SizedBox(height: MetricsSpacing.sm),
                    _Bone(height: 14, width: 160),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(MetricsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Bone(width: 140, height: 14),
                const SizedBox(height: MetricsSpacing.md),
                Container(
                  padding: const EdgeInsets.all(MetricsSpacing.md),
                  decoration: BoxDecoration(
                    color: _kBoneDim,
                    borderRadius: MetricsRadius.xlAll,
                    border: Border.all(color: const Color(0xFFE8EAEE)),
                  ),
                  child: Row(
                    children: const [
                      _Bone(width: 72, height: 72, radius: MetricsRadius.md),
                      SizedBox(width: MetricsSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Bone(height: 12),
                            SizedBox(height: MetricsSpacing.sm),
                            _Bone(width: 160, height: 12),
                            SizedBox(height: MetricsSpacing.md),
                            _Bone(height: 4, radius: MetricsRadius.full),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: MetricsSpacing.xxl),
                const _Bone(width: 100, height: 14),
                const SizedBox(height: MetricsSpacing.md),
                for (var i = 0; i < 3; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: MetricsSpacing.md),
                    child: Row(
                      children: const [
                        _Bone(width: 64, height: 64, radius: MetricsRadius.md),
                        SizedBox(width: MetricsSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Bone(height: 14),
                              SizedBox(height: MetricsSpacing.sm),
                              _Bone(width: 120, height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MetricsGenericSkeleton extends StatelessWidget {
  const MetricsGenericSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const MetricsForumFeedSkeleton();
  }
}