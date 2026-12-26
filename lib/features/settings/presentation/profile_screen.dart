import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_text.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Profile',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          MetricsText(
            auth.isSignedIn ? (auth.email ?? 'Signed in') : 'Guest reader',
            variant: MetricsTextVariant.headlineSmall,
          ),
          const SizedBox(height: MetricsSpacing.sm),
          MetricsText(
            auth.isSignedIn
                ? 'Saved stories, videos and listening position follow this account.'
                : 'Sign in to save stories and videos, follow shows and sync progress.',
          ),
          const SizedBox(height: MetricsSpacing.xxl),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Saved'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/saved'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings'),
          ),
          const SizedBox(height: MetricsSpacing.xxl),
          if (!auth.isSignedIn)
            MetricsButton(
              label: 'Sign in',
              onPressed: () => context.push('/auth'),
            )
          else ...[
            MetricsButton(
              label: 'Sign out',
              variant: MetricsButtonVariant.secondary,
              onPressed: () async {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) context.go('/news');
              },
            ),
            const SizedBox(height: MetricsSpacing.md),
            MetricsButton(
              label: 'Delete account',
              variant: MetricsButtonVariant.ghost,
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const MetricsText(
                      'Delete account?',
                      variant: MetricsTextVariant.headlineSmall,
                    ),
                    content: const MetricsText(
                      'This removes your local account data from this device.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const MetricsText(
                          'Cancel',
                          variant: MetricsTextVariant.labelLarge,
                          tone: MetricsTextTone.link,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const MetricsText(
                          'Delete',
                          variant: MetricsTextVariant.labelLarge,
                          tone: MetricsTextTone.loss,
                        ),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(authProvider.notifier).deleteAccount();
                  if (context.mounted) context.go('/welcome');
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
