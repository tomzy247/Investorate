import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_snackbar.dart';
import '../../../core/widgets/metrics_text.dart';
import 'widgets/metrics_settings_group.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static String textSizeLabel(double scale) {
    if (scale <= 0.95) return 'Small';
    if (scale <= 1.05) return 'Default';
    if (scale <= 1.2) return 'Large';
    return 'Extra large';
  }

  static String appearanceLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final settings = ref.watch(settingsProvider);
    final auth = ref.watch(authProvider);
    final categoryCount = auth.categories.length;
    final categoriesTrailing = categoryCount == 0
        ? 'None selected'
        : categoryCount == 1
            ? '1 selected'
            : '$categoryCount selected';

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: MetricsSpacing.xs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/profile');
                      }
                    },
                    icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                  ),
                  const MetricsText(
                    'Settings',
                    variant: MetricsTextVariant.headlineSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: MetricsSpacing.xxxl),
                children: [
                  const MetricsSettingsSectionHeader(label: 'PERSONALISE'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Categories',
                        trailingValue: categoriesTrailing,
                        onTap: () => context.push('/categories?from=settings'),
                      ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  const MetricsSettingsSectionHeader(label: 'NOTIFICATIONS'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Notifications',
                        subtitle: 'Breaking news, Top 10, episodes',
                        onTap: () => context.push('/settings/notifications'),
                      ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  const MetricsSettingsSectionHeader(label: 'DISPLAY'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Text size',
                        trailingValue: textSizeLabel(settings.textScale),
                        onTap: () => context.push('/settings/display'),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'Appearance',
                        trailingValue: appearanceLabel(settings.themeMode),
                        onTap: () => context.push('/settings/display'),
                      ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  const MetricsSettingsSectionHeader(label: 'DATA'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Data saver',
                        subtitle: 'Lower image quality on mobile data',
                        trailing: Switch.adaptive(
                          value: settings.dataSaver,
                          onChanged: (value) => ref
                              .read(settingsProvider.notifier)
                              .setDataSaver(value),
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      if (kDebugMode) ...[
                        const MetricsSettingsDivider(),
                        MetricsSettingsTile(
                          title: 'HTTP inspector (Chucker)',
                          subtitle: 'Log API calls and open the Chucker UI',
                          trailing: Switch.adaptive(
                            value: ref.watch(chuckerInspectorEnabledProvider),
                            onChanged: (value) => ref
                                .read(chuckerInspectorEnabledProvider.notifier)
                                .setEnabled(value),
                          ),
                        ),
                      ],
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'Demo podcasts & videos',
                        subtitle:
                            'Use sample content when the API returns nothing',
                        trailing: Switch.adaptive(
                          value: ref.watch(mockContentEnabledProvider),
                          onChanged: (value) async {
                            await ref
                                .read(mockContentEnabledProvider.notifier)
                                .setEnabled(value);
                            if (context.mounted) {
                              showMetricsSnackBar(
                                context,
                                value
                                    ? 'Demo content is on.'
                                    : 'Using API only for podcasts and videos.',
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}