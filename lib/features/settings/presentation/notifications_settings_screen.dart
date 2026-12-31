import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrics_text.dart';
import 'widgets/metrics_settings_group.dart';

class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(settingsProvider.notifier).reloadFromPrefs();
    });
  }

  Widget _accentSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
    required MetricsColors colors,
  }) {
    return Switch.adaptive(
      value: value,
      activeTrackColor: colors.bgAccent,
      onChanged: onChanged,
    );
  }

  Future<void> _pickQuietTime({
    required int currentMinutes,
    required ValueChanged<int> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: currentMinutes ~/ 60,
        minute: currentMinutes % 60,
      ),
    );
    if (picked == null || !mounted) return;
    onSelected(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    ref.watch(settingsProvider);
    final prefs = ref.read(prefsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: colors.bgSurface,
              child: Padding(
                padding: const EdgeInsets.only(left: MetricsSpacing.xs),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                    ),
                    const MetricsText(
                      'Notifications',
                      variant: MetricsTextVariant.headlineSmall,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: MetricsSpacing.xxxl),
                children: [
                  const MetricsSettingsSectionHeader(label: 'ALERTS'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Breaking news',
                        subtitle: 'Major market moves and big stories',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyBreaking,
                          onChanged: notifier.setNotifyBreaking,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'Morning Top 10',
                        subtitle: 'Every day at 7:00 am',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyMorning,
                          onChanged: notifier.setNotifyMorning,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'New episodes',
                        subtitle: 'From shows you follow',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyPodcast,
                          onChanged: notifier.setNotifyPodcast,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'New Videos',
                        subtitle: 'From shows you follow',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyVideos,
                          onChanged: notifier.setNotifyVideos,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'New Podcasts',
                        subtitle: 'From shows you follow',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyNewPodcasts,
                          onChanged: notifier.setNotifyNewPodcasts,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'Categories',
                        subtitle: 'From categories you follow',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.notifyCategories,
                          onChanged: notifier.setNotifyCategories,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  const MetricsSettingsSectionHeader(label: 'QUIET HOURS'),
                  MetricsSettingsSectionCard(
                    children: [
                      MetricsSettingsTile(
                        title: 'Quiet hours',
                        subtitle: 'No alerts while you sleep',
                        trailing: _accentSwitch(
                          colors: colors,
                          value: prefs.quietHoursEnabled,
                          onChanged: notifier.setQuietHoursEnabled,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'From',
                        trailingValue: formatMinutesOfDay(
                          prefs.quietHoursStartMinutes,
                        ),
                        onTap: () => _pickQuietTime(
                          currentMinutes: prefs.quietHoursStartMinutes,
                          onSelected: notifier.setQuietHoursStartMinutes,
                        ),
                      ),
                      const MetricsSettingsDivider(),
                      MetricsSettingsTile(
                        title: 'To',
                        trailingValue:
                            formatMinutesOfDay(prefs.quietHoursEndMinutes),
                        onTap: () => _pickQuietTime(
                          currentMinutes: prefs.quietHoursEndMinutes,
                          onSelected: notifier.setQuietHoursEndMinutes,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxl),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
                    child: MetricsText(
                      'We send at most 3 alerts a day.',
                      variant: MetricsTextVariant.bodySmall,
                      tone: MetricsTextTone.secondary,
                    ),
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