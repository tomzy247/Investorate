import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_snackbar.dart';
import '../../../core/widgets/metrics_text.dart';
import 'widgets/delete_account_dialog.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static String displayNameFromEmail(String? email) {
    if (email == null || email.isEmpty) return 'Reader';
    final local = email.split('@').first;
    if (local.isEmpty) return 'Reader';
    return local[0].toUpperCase() + local.substring(1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final auth = ref.watch(authProvider);
    final savedCount = ref.watch(engagementProvider).savedIds.length;
    final followedShowCount = ref.watch(followedShowsProvider).length;

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: MetricsSpacing.xxxl),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                MetricsSpacing.lg,
                MetricsSpacing.lg,
                MetricsSpacing.lg,
                MetricsSpacing.md,
              ),
              child: MetricsText(
                'Profile',
                variant: MetricsTextVariant.headlineLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.bgAccentSubtle,
                    child: Icon(
                      Icons.person_outline,
                      color: colors.iconAccent,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: MetricsSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MetricsText(
                          auth.isSignedIn
                              ? displayNameFromEmail(auth.email)
                              : 'Guest',
                          variant: MetricsTextVariant.titleLarge,
                          fontWeight: FontWeight.w700,
                        ),
                        const SizedBox(height: MetricsSpacing.xxs),
                        MetricsText(
                          auth.isSignedIn
                              ? (auth.email ?? '')
                              : 'Sign in to sync your library',
                          variant: MetricsTextVariant.bodyMedium,
                          tone: MetricsTextTone.secondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: MetricsSpacing.xxxl),
            if (auth.isSignedIn) ...[
              const _ProfileSectionHeader(label: 'LIBRARY'),
              _ProfileSectionCard(
                children: [
                  _ProfileMenuTile(
                    icon: Icons.bookmark_outline,
                    title: 'Saved stories',
                    trailingCount: savedCount,
                    onTap: () => context.push('/saved'),
                  ),
                  const _ProfileDivider(),
                  _ProfileMenuTile(
                    icon: Icons.headphones_outlined,
                    title: 'Followed shows',
                    trailingCount: followedShowCount,
                    onTap: () => context.go('/podcasts'),
                  ),
                ],
              ),
              const SizedBox(height: MetricsSpacing.xxl),
              const _ProfileSectionHeader(label: 'APP'),
              _ProfileSectionCard(
                children: [
                  _ProfileMenuTile(
                    icon: Icons.more_horiz,
                    title: 'Settings',
                    onTap: () => context.push('/settings'),
                  ),
                  const _ProfileDivider(),
                  _ProfileMenuTile(
                    icon: Icons.person_outline,
                    title: 'Privacy policy',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: MetricsText(
                            'Privacy policy will be available in a later release.',
                            tone: MetricsTextTone.onBrand,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MetricsSpacing.lg,
                  MetricsSpacing.xxxl,
                  MetricsSpacing.lg,
                  MetricsSpacing.md,
                ),
                child: MetricsButton(
                  label: 'Sign out',
                  variant: MetricsButtonVariant.secondary,
                  onPressed: () async {
                    await ref.read(authProvider.notifier).signOut();
                    if (!context.mounted) return;
                    showMetricsSnackBar(context, 'You\'ve signed out.');
                    context.go('/news');
                  },
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: () async {
                    final confirmed = await showDeleteAccountDialog(context);
                    if (confirmed && context.mounted) {
                      await ref.read(authProvider.notifier).deleteAccount();
                      if (!context.mounted) return;
                      showMetricsSnackBar(context, 'Your account was deleted.');
                      context.go('/welcome');
                    }
                  },
                  child: const MetricsText(
                    'Delete account',
                    variant: MetricsTextVariant.labelLarge,
                    tone: MetricsTextTone.loss,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.all(MetricsSpacing.lg),
                child: MetricsButton(
                  label: 'Sign in',
                  onPressed: () => context.push('/auth'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileSectionHeader extends StatelessWidget {
  const _ProfileSectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MetricsSpacing.lg,
        MetricsSpacing.sm,
        MetricsSpacing.lg,
        MetricsSpacing.sm,
      ),
      child: MetricsText(
        label,
        variant: MetricsTextVariant.labelSmall,
        tone: MetricsTextTone.tertiary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.bgSurface,
          borderRadius: MetricsRadius.lgAll,
          border: Border.all(color: colors.borderDefault),
        ),
        child: Column(children: children),
      ),
    );
  }
}

class _ProfileDivider extends StatelessWidget {
  const _ProfileDivider();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Divider(
      height: 1,
      thickness: 1,
      color: colors.borderDefault,
      indent: MetricsSpacing.lg + 24 + MetricsSpacing.lg,
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingCount,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final int? trailingCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.lg,
            vertical: MetricsSpacing.lg,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: colors.iconPrimary),
              const SizedBox(width: MetricsSpacing.lg),
              Expanded(
                child: MetricsText(
                  title,
                  variant: MetricsTextVariant.bodyLarge,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (trailingCount != null) ...[
                MetricsText(
                  '$trailingCount',
                  variant: MetricsTextVariant.bodyMedium,
                  tone: MetricsTextTone.secondary,
                ),
                const SizedBox(width: MetricsSpacing.sm),
              ],
              Icon(Icons.chevron_right, color: colors.iconSecondary, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}