import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../data/mock_forum_data.dart';
import '../../domain/forum.dart';
String _forumInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  if (name.isEmpty) return '?';
  return name.length >= 2
      ? name.substring(0, 2).toUpperCase()
      : name[0].toUpperCase();
}

/// Suggested accounts shown at the top of the Following feed.
const forumWhoToFollowOrder = <String>['u5', 'u4', 'u3', 'u2', 'u1'];

List<ForumUser> forumWhoToFollowSuggestions(Set<String> followedIds) {
  final users = <ForumUser>[];
  for (final id in forumWhoToFollowOrder) {
    if (id == currentForumUserId) continue;
    if (followedIds.contains(id)) continue;
    final user = mockForumUsers.where((u) => u.id == id).firstOrNull;
    if (user != null) users.add(user);
    if (users.length >= 3) break;
  }
  return users;
}

class MetricsForumWhoToFollow extends ConsumerWidget {
  const MetricsForumWhoToFollow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final followed = ref.watch(forumEngagementProvider).followedIds;
    final suggestions = forumWhoToFollowSuggestions(followed);
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MetricsSpacing.lg,
            MetricsSpacing.sm,
            MetricsSpacing.lg,
            MetricsSpacing.md,
          ),
          child: MetricsText(
            'WHO TO FOLLOW',
            variant: MetricsTextVariant.labelSmall,
            tone: MetricsTextTone.tertiary,
            fontWeight: FontWeight.w700,
          ),
        ),
        for (final user in suggestions)
          _WhoToFollowRow(user: user),
        Divider(height: 1, color: colors.borderDefault),
      ],
    );
  }
}

class _WhoToFollowRow extends ConsumerWidget {
  const _WhoToFollowRow({required this.user});

  final ForumUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final following = ref.watch(forumEngagementProvider).followedIds.contains(
          user.id,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.xs,
        MetricsSpacing.lg,
        MetricsSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.push('/forum/user/${user.id}'),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: colors.bgAccentSubtle,
              child: MetricsText(
                _forumInitials(user.name),
                variant: MetricsTextVariant.labelLarge,
                color: colors.textLink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: MetricsSpacing.md),
          Expanded(
            child: GestureDetector(
              onTap: () => context.push('/forum/user/${user.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetricsText(
                    user.name,
                    variant: MetricsTextVariant.labelLarge,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: 2),
                  MetricsText(
                    user.subtitle,
                    variant: MetricsTextVariant.labelSmall,
                    tone: MetricsTextTone.secondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: MetricsSpacing.sm),
          FilledButton(
            onPressed: () async {
              if (following) {
                await ref.read(forumEngagementProvider.notifier).toggleFollow(
                      user.id,
                    );
                return;
              }
              final ok = await ref
                  .read(forumEngagementProvider.notifier)
                  .toggleFollow(user.id);
              if (!ok && context.mounted) {
                await context.push(
                  '/auth?reason=Sign in to follow readers.',
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor:
                  following ? colors.bgSubtle : colors.bgAccent,
              foregroundColor: following
                  ? colors.textPrimary
                  : colors.textOnAccent,
              minimumSize: const Size(80, 36),
              padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: MetricsRadius.fullAll,
              ),
            ),
            child: MetricsText(
              following ? 'Following' : 'Follow',
              variant: MetricsTextVariant.labelMedium,
              color: following ? colors.textPrimary : colors.textOnAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}