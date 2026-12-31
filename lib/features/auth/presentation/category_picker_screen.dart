import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/category.dart';
import '../../../core/tokens/metrics_colors.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_chip.dart';
import '../../../core/widgets/metrics_snackbar.dart';
import '../../../core/widgets/metrics_text.dart';

class CategoryPickerScreen extends ConsumerStatefulWidget {
  const CategoryPickerScreen({super.key, this.fromSettings = false});

  final bool fromSettings;

  @override
  ConsumerState<CategoryPickerScreen> createState() =>
      _CategoryPickerScreenState();
}

class _CategoryPickerScreenState extends ConsumerState<CategoryPickerScreen> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {...ref.read(authProvider).categories};
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else if (widget.fromSettings) {
      context.go('/settings');
    } else {
      context.go('/auth');
    }
  }

  Future<void> _save() async {
    await ref.read(authProvider.notifier).saveCategories(_selected.toList());
    if (!mounted) return;
    showMetricsSnackBar(context, 'Your categories were saved.');
    if (widget.fromSettings) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/settings');
      }
    } else {
      context.go('/news');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = _selected.length;
    final countLabel = count == 1 ? '1 selected' : '$count selected';

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Back',
                onPressed: _handleBack,
                icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  MetricsSpacing.lg,
                  MetricsSpacing.md,
                  MetricsSpacing.lg,
                  MetricsSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.fromSettings) ...[
                      const MetricsText(
                        'Categories',
                        variant: MetricsTextVariant.headlineLarge,
                      ),
                      const SizedBox(height: MetricsSpacing.md),
                      const MetricsText(
                        'Stories from these categories get a boost in Your '
                        'Top 10. Pick at least one.',
                        variant: MetricsTextVariant.bodyLarge,
                        tone: MetricsTextTone.secondary,
                      ),
                    ] else ...[
                      const MetricsText(
                        'What do you want to follow?',
                        variant: MetricsTextVariant.headlineLarge,
                      ),
                      const SizedBox(height: MetricsSpacing.md),
                      const MetricsText(
                        'Your Top 10 gives these a boost. You can change them '
                        'anytime in Settings.',
                        variant: MetricsTextVariant.bodyLarge,
                        tone: MetricsTextTone.secondary,
                      ),
                    ],
                    const SizedBox(height: MetricsSpacing.xxxl),
                    Wrap(
                      spacing: MetricsSpacing.md,
                      runSpacing: MetricsSpacing.md,
                      children: [
                        for (final category in kAppCategories)
                          MetricsChip(
                            label: category.label,
                            selected: _selected.contains(category.label),
                            brandWhenSelected: true,
                            onTap: () {
                              setState(() {
                                if (!_selected.add(category.label)) {
                                  _selected.remove(category.label);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                MetricsSpacing.lg,
                MetricsSpacing.md,
                MetricsSpacing.lg,
                MetricsSpacing.xxl,
              ),
              child: Column(
                children: [
                  if (!widget.fromSettings) ...[
                    MetricsText(
                      countLabel,
                      variant: MetricsTextVariant.bodySmall,
                      tone: MetricsTextTone.secondary,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: MetricsSpacing.md),
                  ],
                  MetricsButton(
                    label: widget.fromSettings ? 'Save changes' : 'Continue',
                    variant: MetricsButtonVariant.brand,
                    onPressed: _selected.isEmpty ? null : _save,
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