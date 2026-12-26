import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_text.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const MetricsText(
          'Settings',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(MetricsSpacing.lg),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Categories'),
            subtitle: MetricsText(
              auth.categories.isEmpty
                  ? 'None selected'
                  : auth.categories.join(', '),
              tone: MetricsTextTone.secondary,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/categories?from=settings'),
          ),
          const Divider(),
          const MetricsText(
            'Appearance',
            variant: MetricsTextVariant.titleMedium,
          ),
          const SizedBox(height: MetricsSpacing.sm),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                label: MetricsText('System', variant: MetricsTextVariant.labelLarge),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: MetricsText('Light', variant: MetricsTextVariant.labelLarge),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: MetricsText('Dark', variant: MetricsTextVariant.labelLarge),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (value) {
              ref.read(settingsProvider.notifier).setThemeMode(value.first);
            },
          ),
          const SizedBox(height: MetricsSpacing.lg),
          const MetricsText(
            'Text size',
            variant: MetricsTextVariant.titleMedium,
          ),
          Slider(
            value: settings.textScale,
            min: 0.9,
            max: 1.3,
            divisions: 4,
            label: settings.textScale.toStringAsFixed(2),
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setTextScale(value);
            },
          ),
          const SizedBox(height: MetricsSpacing.md),
          const MetricsText(
            'Card snap mode',
            variant: MetricsTextVariant.titleMedium,
          ),
          const SizedBox(height: MetricsSpacing.sm),
          Wrap(
            spacing: MetricsSpacing.sm,
            children: [
              for (final mode in ['free', 'gentle', 'card'])
                ChoiceChip(
                  label: MetricsText(
                    mode[0].toUpperCase() + mode.substring(1),
                    variant: MetricsTextVariant.labelMedium,
                  ),
                  selected: settings.snapMode == mode,
                  onSelected: (_) =>
                      ref.read(settingsProvider.notifier).setSnapMode(mode),
                ),
            ],
          ),
          const Divider(height: MetricsSpacing.xxxl),
          const MetricsText(
            'Notifications',
            variant: MetricsTextVariant.titleMedium,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Breaking news'),
            value: settings.notifyBreaking,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).setNotifyBreaking(value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Morning Top 10'),
            value: settings.notifyMorning,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).setNotifyMorning(value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('New episodes of followed shows'),
            value: settings.notifyPodcast,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).setNotifyPodcast(value),
          ),
          const Divider(height: MetricsSpacing.xxxl),
          const MetricsText(
            'Video',
            variant: MetricsTextVariant.titleMedium,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const MetricsText('Data saver'),
            subtitle: const MetricsText(
              'Autoplay videos only on Wi-Fi',
              tone: MetricsTextTone.secondary,
            ),
            value: settings.dataSaver,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).setDataSaver(value),
          ),
        ],
      ),
    );
  }
}
