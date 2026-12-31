import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_radius.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_segmented_control.dart';
import '../../../core/widgets/metrics_text.dart';
class DisplaySettingsScreen extends ConsumerWidget {
  const DisplaySettingsScreen({super.key});

  static const _textScaleSteps = <double>[0.9, 1.0, 1.15, 1.3];
  static const _textScaleLabels = [
    'Small',
    'Default',
    'Large',
    'Extra large',
  ];

  static int _textScaleIndex(double scale) {
    var index = 0;
    var delta = (scale - _textScaleSteps[0]).abs();
    for (var i = 1; i < _textScaleSteps.length; i++) {
      final nextDelta = (scale - _textScaleSteps[i]).abs();
      if (nextDelta < delta) {
        delta = nextDelta;
        index = i;
      }
    }
    return index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final settings = ref.watch(settingsProvider);
    final scaleIndex = _textScaleIndex(settings.textScale);
    final matchSystem = settings.themeMode == ThemeMode.system;
    final appearanceIndex =
        settings.themeMode == ThemeMode.dark ? 1 : 0;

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
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                  ),
                  const MetricsText(
                    'Display',
                    variant: MetricsTextVariant.headlineSmall,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(MetricsSpacing.lg),
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: MetricsRadius.lgAll,
                      border: Border.all(color: colors.borderDefault),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(MetricsSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const MetricsText(
                            'PREVIEW',
                            variant: MetricsTextVariant.labelSmall,
                            tone: MetricsTextTone.tertiary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                          const SizedBox(height: MetricsSpacing.md),
                          MetricsText(
                            'Naira firms to ₦1,482/\$ as CBN clears FX backlog',
                            variant: MetricsTextVariant.article,
                            fontSize: 18 * settings.textScale,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: MetricsSpacing.xxxl),
                  const MetricsText(
                    'Text size',
                    variant: MetricsTextVariant.titleLarge,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(height: MetricsSpacing.lg),
                  Row(
                    children: [
                      MetricsText(
                        'A',
                        variant: MetricsTextVariant.bodySmall,
                        tone: MetricsTextTone.secondary,
                      ),
                      Expanded(
                        child: Slider(
                          value: scaleIndex.toDouble(),
                          min: 0,
                          max: (_textScaleSteps.length - 1).toDouble(),
                          divisions: _textScaleSteps.length - 1,
                          onChanged: (value) {
                            ref.read(settingsProvider.notifier).setTextScale(
                                  _textScaleSteps[value.round()],
                                );
                          },
                        ),
                      ),
                      MetricsText(
                        'A',
                        variant: MetricsTextVariant.titleLarge,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var index = 0; index < _textScaleLabels.length; index++)
                        Expanded(
                          child: MetricsText(
                            _textScaleLabels[index],
                            variant: MetricsTextVariant.labelSmall,
                            tone: index == scaleIndex
                                ? MetricsTextTone.link
                                : MetricsTextTone.secondary,
                            fontWeight: index == scaleIndex
                                ? FontWeight.w600
                                : FontWeight.w500,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: MetricsSpacing.xxxl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: MetricsRadius.lgAll,
                      border: Border.all(color: colors.borderDefault),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(MetricsSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const MetricsText(
                            'Appearance',
                            variant: MetricsTextVariant.titleLarge,
                            fontWeight: FontWeight.w700,
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          MetricsSegmentedControl(
                            labels: const ['Light', 'Dark'],
                            selectedIndex: appearanceIndex,
                            expanded: true,
                            onSelected: (index) {
                              ref.read(settingsProvider.notifier).setThemeMode(
                                    index == 0
                                        ? ThemeMode.light
                                        : ThemeMode.dark,
                                  );
                            },
                          ),
                          const SizedBox(height: MetricsSpacing.lg),
                          Divider(height: 1, color: colors.borderDefault),
                          const SizedBox(height: MetricsSpacing.md),
                          Row(
                            children: [
                              const Expanded(
                                child: MetricsText(
                                  'Match system setting',
                                  variant: MetricsTextVariant.bodyLarge,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Switch.adaptive(
                                value: matchSystem,
                                activeTrackColor: colors.bgAccent,
                                onChanged: (value) {
                                  if (value) {
                                    ref
                                        .read(settingsProvider.notifier)
                                        .setThemeMode(ThemeMode.system);
                                  } else {
                                    ref
                                        .read(settingsProvider.notifier)
                                        .setThemeMode(
                                          appearanceIndex == 1
                                              ? ThemeMode.dark
                                              : ThemeMode.light,
                                        );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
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