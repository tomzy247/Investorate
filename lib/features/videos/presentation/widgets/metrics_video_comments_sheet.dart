import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../data/mock_video_comments_data.dart';
import '../../domain/video.dart';
import '../../domain/video_comment.dart';
import 'metrics_video_sheet_theme.dart';
import 'metrics_video_ui_colors.dart';

Future<void> showVideoCommentsSheet({
  required BuildContext context,
  required NmtvVideo video,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _CommentsSheet(video: video),
  );
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.video});

  final NmtvVideo video;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _comments = <VideoComment>[];
  final _draftController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _comments.addAll(commentsForVideo(widget.video.id));
  }

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  String _timeLabel(int minutesAgo) {
    if (minutesAgo >= 60) return '${minutesAgo ~/ 60}h';
    return '${minutesAgo}m';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vui = context.videoUi;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.78;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: metricsVideoSheetBackground(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(MetricsRadius.lg),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              MetricsSpacing.lg,
              MetricsSpacing.sm,
              MetricsSpacing.md,
              MetricsSpacing.sm,
            ),
            child: Column(
              children: [
                metricsVideoSheetHandle(context),
                Row(
                  children: [
                    MetricsText(
                      '${formatCompactCount(widget.video.commentCount)} comments',
                      variant: MetricsTextVariant.titleMedium,
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(width: MetricsSpacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: vui.sheetRowBackground,
                        borderRadius: MetricsRadius.fullAll,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.sm,
                          vertical: 4,
                        ),
                        child: MetricsText(
                          'Top',
                          variant: MetricsTextVariant.labelSmall,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: colors.iconSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
              itemCount: _comments.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: MetricsSpacing.lg),
              itemBuilder: (context, index) =>
                  _CommentTile(comment: _comments[index], timeLabel: _timeLabel),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              MetricsSpacing.lg,
              MetricsSpacing.sm,
              MetricsSpacing.lg,
              bottom + MetricsSpacing.sm,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.textLink,
                  child: const MetricsText(
                    'K',
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: MetricsSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _draftController,
                    style: TextStyle(color: colors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Add a comment… use \$ to tag a stock',
                      hintStyle: TextStyle(color: colors.textTertiary),
                      filled: true,
                      fillColor: vui.sheetInputFill,
                      border: OutlineInputBorder(
                        borderRadius: MetricsRadius.fullAll,
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: MetricsSpacing.md,
                        vertical: MetricsSpacing.sm,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MetricsSpacing.sm),
                Material(
                  color: colors.textLink,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_upward, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.timeLabel,
  });

  final VideoComment comment;
  final String Function(int minutesAgo) timeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vui = context.videoUi;
    final positive = (comment.stockChangePercent ?? 0) >= 0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: comment.isPinned
            ? colors.textLink.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(MetricsRadius.md),
      ),
      child: Padding(
        padding: comment.isPinned
            ? const EdgeInsets.all(MetricsSpacing.md)
            : EdgeInsets.zero,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: comment.isVerified
                  ? colors.bgBrand
                  : vui.sheetRowBackground,
              child: MetricsText(
                comment.authorInitial,
                variant: MetricsTextVariant.labelSmall,
                color: comment.isVerified
                    ? colors.textOnBrand
                    : colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: MetricsSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MetricsText(
                        comment.authorName,
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      if (comment.isVerified) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.verified, size: 14, color: colors.textLink),
                      ],
                      const SizedBox(width: MetricsSpacing.xs),
                      MetricsText(
                        timeLabel(comment.minutesAgo),
                        variant: MetricsTextVariant.labelSmall,
                        tone: MetricsTextTone.tertiary,
                      ),
                      if (comment.isPinned) ...[
                        const SizedBox(width: MetricsSpacing.xs),
                        MetricsText(
                          'Pinned',
                          variant: MetricsTextVariant.labelSmall,
                          color: colors.textLink,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  MetricsText(
                    comment.body,
                    color: colors.textPrimary,
                  ),
                  if (comment.stockSymbol != null &&
                      comment.stockChangePercent != null) ...[
                    const SizedBox(height: MetricsSpacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.bgGainSubtle,
                        borderRadius: MetricsRadius.fullAll,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MetricsSpacing.sm,
                          vertical: 4,
                        ),
                        child: MetricsText(
                          '${comment.stockSymbol} ${positive ? '▲' : '▼'} ${positive ? '+' : ''}${comment.stockChangePercent!.toStringAsFixed(2)}%',
                          variant: MetricsTextVariant.labelSmall,
                          tone: positive ? MetricsTextTone.gain : MetricsTextTone.loss,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: MetricsSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        comment.likedByMe ? Icons.favorite : Icons.favorite_border,
                        size: 16,
                        color: comment.likedByMe
                            ? const Color(0xFFFF4B8B)
                            : colors.iconSecondary,
                      ),
                      const SizedBox(width: 4),
                      MetricsText(
                        formatCompactCount(comment.likeCount),
                        variant: MetricsTextVariant.labelSmall,
                        tone: MetricsTextTone.tertiary,
                      ),
                      const SizedBox(width: MetricsSpacing.lg),
                      MetricsText(
                        'Reply',
                        variant: MetricsTextVariant.labelSmall,
                        tone: MetricsTextTone.tertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                  if (comment.replyCount > 0) ...[
                    const SizedBox(height: MetricsSpacing.xs),
                    MetricsText(
                      'View ${comment.replyCount} replies',
                      variant: MetricsTextVariant.labelSmall,
                      color: colors.textLink,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}