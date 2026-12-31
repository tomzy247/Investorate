import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_button.dart';
import '../../../../core/widgets/metrics_text.dart';

Future<void> showPodcastPlaybackSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _PlaybackSettingsSheet(),
  );
}

class _PlaybackSettingsSheet extends ConsumerWidget {
  const _PlaybackSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(podcastPlaybackPrefsProvider);
    final notifier = ref.read(podcastPlaybackPrefsProvider.notifier);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(MetricsRadius.xl)),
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
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: MetricsSpacing.lg),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const MetricsText(
            'Playback speed',
            variant: MetricsTextVariant.titleMedium,
            fontWeight: FontWeight.w800,
          ),
          const SizedBox(height: MetricsSpacing.md),
          _ChipRow(
            labels: const ['0.75x', '1x', '1.25x', '1.5x', '2x'],
            selectedIndex: _speedIndex(ref.watch(playerProvider).speed),
            onSelected: (i) => ref
                .read(playerProvider.notifier)
                .setSpeed([0.75, 1.0, 1.25, 1.5, 2.0][i]),
          ),
          const SizedBox(height: MetricsSpacing.xl),
          const MetricsText(
            'Sleep timer',
            variant: MetricsTextVariant.titleMedium,
            fontWeight: FontWeight.w800,
          ),
          const SizedBox(height: MetricsSpacing.md),
          _ChipRow(
            labels: const ['Off', '15 min', '30 min', 'End of ep'],
            selectedIndex: prefs.sleepTimer.index,
            onSelected: notifier.setSleepTimer,
          ),
          const SizedBox(height: MetricsSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MetricsText(
                      'Skip silences',
                      variant: MetricsTextVariant.titleMedium,
                      fontWeight: FontWeight.w800,
                    ),
                    const SizedBox(height: MetricsSpacing.xs),
                    const MetricsText(
                      'Trims pauses without changing the voice',
                      variant: MetricsTextVariant.bodySmall,
                      tone: MetricsTextTone.secondary,
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: prefs.skipSilences,
                onChanged: notifier.setSkipSilences,
              ),
            ],
          ),
          const SizedBox(height: MetricsSpacing.xl),
          MetricsButton(
            label: 'Done',
            variant: MetricsButtonVariant.brand,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  int _speedIndex(double speed) {
    const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
    var best = 2;
    var delta = double.infinity;
    for (var i = 0; i < speeds.length; i++) {
      final d = (speeds[i] - speed).abs();
      if (d < delta) {
        delta = d;
        best = i;
      }
    }
    return best;
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: MetricsSpacing.sm,
      runSpacing: MetricsSpacing.sm,
      children: [
        for (var i = 0; i < labels.length; i++)
          _PillChip(
            label: labels[i],
            selected: i == selectedIndex,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFF0A1628) : const Color(0xFFF1F5F9),
      borderRadius: MetricsRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: MetricsRadius.fullAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.md,
            vertical: MetricsSpacing.sm,
          ),
          child: MetricsText(
            label,
            variant: MetricsTextVariant.labelLarge,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF0A1628),
          ),
        ),
      ),
    );
  }
}