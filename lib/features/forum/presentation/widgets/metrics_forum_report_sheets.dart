import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_button.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../data/mock_forum_data.dart';
import '../../domain/forum.dart';

ForumUser forumUserById(String userId) {
  return mockForumUsers.firstWhere(
    (user) => user.id == userId,
    orElse: () => mockForumUsers.first,
  );
}

Future<void> showForumReportPostFlow({
  required BuildContext context,
  required WidgetRef ref,
  required ForumPost post,
}) async {
  if (!ref.read(authProvider).isSignedIn) {
    await context.push('/auth?reason=Sign in to report posts.');
    return;
  }
  final reason = await _showForumReportReasonSheet(
    context: context,
    headline: 'Why are you reporting this post?',
  );
  if (reason == null || !context.mounted) return;

  final ok = await ref.read(forumEngagementProvider.notifier).reportPost(
        post.id,
        reason: reason,
      );
  if (!ok || !context.mounted) return;

  final author = forumUserById(post.authorId);
  await _showForumReportSuccessSheet(
    context: context,
    ref: ref,
    targetUserId: post.authorId,
    body:
        'We’ve hidden this post for you. Do you also want to block @${author.handle}? They won’t be able to see or reply to your posts.',
  );
}

Future<void> showForumReportUserFlow({
  required BuildContext context,
  required WidgetRef ref,
  required ForumUser user,
}) async {
  if (!ref.read(authProvider).isSignedIn) {
    await context.push('/auth?reason=Sign in to report users.');
    return;
  }
  final reason = await _showForumReportReasonSheet(
    context: context,
    headline: 'Why are you reporting this user?',
  );
  if (reason == null || !context.mounted) return;

  final ok = await ref.read(forumEngagementProvider.notifier).reportUser(
        user.id,
        reason: reason,
      );
  if (!ok || !context.mounted) return;

  await _showForumReportSuccessSheet(
    context: context,
    ref: ref,
    targetUserId: user.id,
    body:
        'We’ve received your report. Do you also want to block @${user.handle}? They won’t be able to see or reply to your posts.',
  );
}

Future<ForumReportReason?> _showForumReportReasonSheet({
  required BuildContext context,
  required String headline,
}) {
  return showModalBottomSheet<ForumReportReason>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ForumReportReasonSheet(headline: headline),
  );
}

Future<void> _showForumReportSuccessSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String targetUserId,
  required String body,
}) async {
  final author = forumUserById(targetUserId);
  final colors = context.colors;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return Container(
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(MetricsRadius.lg),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          MetricsSpacing.lg,
          MetricsSpacing.sm,
          MetricsSpacing.lg,
          bottom + MetricsSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ForumSheetHandle(colors: colors),
            const SizedBox(height: MetricsSpacing.lg),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.bgGainSubtle,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: colors.textGain, size: 32),
            ),
            const SizedBox(height: MetricsSpacing.lg),
            const MetricsText(
              'Thanks, report sent',
              variant: MetricsTextVariant.headlineSmall,
              fontWeight: FontWeight.w800,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.md),
            MetricsText(
              body,
              variant: MetricsTextVariant.bodyLarge,
              tone: MetricsTextTone.secondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: MetricsSpacing.xl),
            if (targetUserId != currentForumUserId) ...[
              MetricsButton(
                label: 'Block @${author.handle}',
                variant: MetricsButtonVariant.secondary,
                onPressed: () async {
                  await ref
                      .read(forumEngagementProvider.notifier)
                      .blockUser(targetUserId);
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
              ),
              const SizedBox(height: MetricsSpacing.sm),
            ],
            MetricsButton(
              label: 'Done',
              variant: MetricsButtonVariant.brand,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}

class _ForumReportReasonSheet extends StatefulWidget {
  const _ForumReportReasonSheet({required this.headline});

  final String headline;

  @override
  State<_ForumReportReasonSheet> createState() =>
      _ForumReportReasonSheetState();
}

class _ForumReportReasonSheetState extends State<_ForumReportReasonSheet> {
  ForumReportReason _selected = ForumReportReason.scam;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(MetricsRadius.lg),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.sm,
        MetricsSpacing.lg,
        bottom + MetricsSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ForumSheetHandle(colors: colors),
          const SizedBox(height: MetricsSpacing.md),
          MetricsText(
            widget.headline,
            variant: MetricsTextVariant.headlineSmall,
            fontWeight: FontWeight.w800,
          ),
          const SizedBox(height: MetricsSpacing.sm),
          const MetricsText(
            'Your report is anonymous. Our moderators review every report.',
            variant: MetricsTextVariant.bodyMedium,
            tone: MetricsTextTone.secondary,
          ),
          const SizedBox(height: MetricsSpacing.lg),
          for (final reason in ForumReportReason.values)
            _ForumReportReasonTile(
              reason: reason,
              groupValue: _selected,
              onSelected: (value) => setState(() => _selected = value),
            ),
          const SizedBox(height: MetricsSpacing.xl),
          MetricsButton(
            label: 'Submit report',
            variant: MetricsButtonVariant.brand,
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}

class _ForumReportReasonTile extends StatelessWidget {
  const _ForumReportReasonTile({
    required this.reason,
    required this.groupValue,
    required this.onSelected,
  });

  final ForumReportReason reason;
  final ForumReportReason groupValue;
  final ValueChanged<ForumReportReason> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: () => onSelected(reason),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: MetricsSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: MetricsText(
                reason.label,
                variant: MetricsTextVariant.bodyLarge,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              groupValue == reason
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: groupValue == reason
                  ? colors.bgAccent
                  : colors.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ForumSheetHandle extends StatelessWidget {
  const _ForumSheetHandle({required this.colors});

  final MetricsColors colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: colors.borderDefault,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}