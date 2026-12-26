import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/category.dart';
import '../../../core/tokens/metrics_spacing.dart';
import '../../../core/widgets/metrics_button.dart';
import '../../../core/widgets/metrics_chip.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: MetricsText(
          widget.fromSettings ? 'Categories' : 'Pick your categories',
          variant: MetricsTextVariant.headlineSmall,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(MetricsSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MetricsText(
              'Choose the topics that should shape Your Top 10. You can change this later in Settings.',
              tone: MetricsTextTone.secondary,
            ),
            const SizedBox(height: MetricsSpacing.xxl),
            Wrap(
              spacing: MetricsSpacing.sm,
              runSpacing: MetricsSpacing.sm,
              children: [
                for (final category in kAppCategories)
                  MetricsChip(
                    label: category.label,
                    selected: _selected.contains(category.label),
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
            const Spacer(),
            MetricsButton(
              label: widget.fromSettings ? 'Save categories' : 'Continue',
              onPressed: _selected.isEmpty
                  ? null
                  : () async {
                      await ref
                          .read(authProvider.notifier)
                          .saveCategories(_selected.toList());
                      if (!context.mounted) return;
                      if (widget.fromSettings) {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/settings');
                        }
                      } else {
                        context.go('/news');
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
