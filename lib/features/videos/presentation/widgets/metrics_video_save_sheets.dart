import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_radius.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_button.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../application/video_collections_notifier.dart';
import '../../domain/video.dart';
import 'metrics_video_sheet_theme.dart';
import 'metrics_video_ui_colors.dart';

Future<void> showVideoSaveToCollectionSheet({
  required BuildContext context,
  required WidgetRef ref,
  required NmtvVideo video,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _SaveToCollectionSheet(video: video),
  );
}

class _SaveToCollectionSheet extends ConsumerStatefulWidget {
  const _SaveToCollectionSheet({required this.video});

  final NmtvVideo video;

  @override
  ConsumerState<_SaveToCollectionSheet> createState() =>
      _SaveToCollectionSheetState();
}

class _SaveToCollectionSheetState
    extends ConsumerState<_SaveToCollectionSheet> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    final collections = ref.read(videoCollectionsProvider);
    _selected = {...collections.collectionsFor(widget.video.id)};
    if (_selected.isEmpty) {
      _selected = {'all_saved', 'naira_fx'};
    } else {
      _selected.add('all_saved');
    }
  }

  void _toggle(String id) {
    setState(() {
      if (id == 'all_saved') return;
      if (!_selected.add(id)) {
        _selected.remove(id);
      }
      _selected.add('all_saved');
    });
  }

  Future<void> _openNewCollection() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _NewCollectionSheet(video: widget.video),
    );
    if (created == true && mounted) {
      final collections = ref.read(videoCollectionsProvider);
      final latest = collections.collections.last;
      setState(() => _selected.add(latest.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vui = context.videoUi;
    final collectionsState = ref.watch(videoCollectionsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: metricsVideoSheetBackground(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(MetricsRadius.lg),
        ),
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
          metricsVideoSheetHandle(context),
          Row(
            children: [
              Expanded(
                child: MetricsText(
                  'Save to collection',
                  variant: MetricsTextVariant.titleLarge,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close, color: colors.iconSecondary),
              ),
            ],
          ),
          const SizedBox(height: MetricsSpacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.bgGainSubtle,
              borderRadius: BorderRadius.circular(MetricsRadius.md),
              border: Border.all(color: colors.textGain.withValues(alpha: 0.35)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(MetricsSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: colors.textGain, size: 20),
                  const SizedBox(width: MetricsSpacing.sm),
                  Expanded(
                    child: MetricsText(
                      'Saved to All saved. Add it to a collection too?',
                      variant: MetricsTextVariant.labelMedium,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: MetricsSpacing.lg),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.42,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: collectionsState.collections.length + 1,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: MetricsSpacing.sm),
              itemBuilder: (context, index) {
                if (index == collectionsState.collections.length) {
                  return TextButton.icon(
                    onPressed: _openNewCollection,
                    icon: Icon(Icons.add_circle_outline, color: colors.textLink),
                    label: MetricsText(
                      'New collection',
                      color: colors.textLink,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }
                final item = collectionsState.collections[index];
                final checked = _selected.contains(item.id);
                final count = collectionsState.countForCollection(item.id);
                return _CollectionRow(
                  name: item.name,
                  count: count,
                  checked: checked,
                  onTap: () => _toggle(item.id),
                  rowBackground: vui.sheetRowBackground,
                );
              },
            ),
          ),
          const SizedBox(height: MetricsSpacing.lg),
          MetricsButton(
            label: 'Done',
            onPressed: () async {
              await ref
                  .read(videoCollectionsProvider.notifier)
                  .setCollectionsForVideo(widget.video.id, _selected);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class _CollectionRow extends StatelessWidget {
  const _CollectionRow({
    required this.name,
    required this.count,
    required this.checked,
    required this.onTap,
    required this.rowBackground,
  });

  final String name;
  final int count;
  final bool checked;
  final VoidCallback onTap;
  final Color rowBackground;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: rowBackground,
      borderRadius: BorderRadius.circular(MetricsRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(MetricsRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: MetricsSpacing.md,
            vertical: MetricsSpacing.sm,
          ),
          child: Row(
            children: [
              metricsVideoCollectionThumb(context),
              const SizedBox(width: MetricsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetricsText(
                      name,
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    MetricsText(
                      '$count videos',
                      variant: MetricsTextVariant.labelSmall,
                      tone: MetricsTextTone.tertiary,
                    ),
                  ],
                ),
              ),
              Icon(
                checked ? Icons.check_circle : Icons.circle_outlined,
                color: checked ? colors.textLink : colors.iconSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewCollectionSheet extends ConsumerStatefulWidget {
  const _NewCollectionSheet({required this.video});

  final NmtvVideo video;

  @override
  ConsumerState<_NewCollectionSheet> createState() =>
      _NewCollectionSheetState();
}

class _NewCollectionSheetState extends ConsumerState<_NewCollectionSheet> {
  static const _maxLength = 30;
  final _controller = TextEditingController(text: 'Earnings season');
  static const _suggestions = [
    'Dividends',
    'Banking',
    'Oil & gas',
    'Tech stocks',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final vui = context.videoUi;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final length = _controller.text.trim().length;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: metricsVideoSheetBackground(context),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(MetricsRadius.lg),
          ),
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
            metricsVideoSheetHandle(context),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                ),
                Expanded(
                  child: MetricsText(
                    'New collection',
                    variant: MetricsTextVariant.titleLarge,
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: colors.iconSecondary),
                ),
              ],
            ),
            const SizedBox(height: MetricsSpacing.lg),
            MetricsText(
              'Collection name',
              variant: MetricsTextVariant.labelMedium,
              tone: MetricsTextTone.tertiary,
            ),
            const SizedBox(height: MetricsSpacing.xs),
            TextField(
              controller: _controller,
              maxLength: _maxLength,
              style: TextStyle(color: colors.textPrimary),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: vui.sheetInputFill,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MetricsRadius.md),
                  borderSide: BorderSide(color: colors.textLink),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(MetricsRadius.md),
                  borderSide: BorderSide(color: colors.textLink, width: 2),
                ),
              ),
            ),
            Row(
              children: [
                MetricsText(
                  'Only you can see your collections',
                  variant: MetricsTextVariant.labelSmall,
                  tone: MetricsTextTone.tertiary,
                ),
                const Spacer(),
                MetricsText(
                  '$length/$_maxLength',
                  variant: MetricsTextVariant.labelSmall,
                  tone: MetricsTextTone.tertiary,
                ),
              ],
            ),
            const SizedBox(height: MetricsSpacing.lg),
            MetricsText(
              'Suggestions',
              variant: MetricsTextVariant.labelMedium,
              tone: MetricsTextTone.tertiary,
            ),
            const SizedBox(height: MetricsSpacing.sm),
            Wrap(
              spacing: MetricsSpacing.sm,
              runSpacing: MetricsSpacing.sm,
              children: [
                for (final label in _suggestions)
                  ActionChip(
                    label: Text(label),
                    backgroundColor: vui.sheetRowBackground,
                    labelStyle: TextStyle(color: colors.textPrimary),
                    side: BorderSide.none,
                    onPressed: () {
                      _controller.text = label;
                      setState(() {});
                    },
                  ),
              ],
            ),
            const SizedBox(height: MetricsSpacing.xl),
            DecoratedBox(
              decoration: BoxDecoration(
                color: vui.sheetRowBackground,
                borderRadius: BorderRadius.circular(MetricsRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(MetricsSpacing.md),
                child: Row(
                  children: [
                    metricsVideoCollectionThumb(context, size: 44),
                    const SizedBox(width: MetricsSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetricsText(
                            'ADDING',
                            variant: MetricsTextVariant.labelSmall,
                            tone: MetricsTextTone.tertiary,
                          ),
                          MetricsText(
                            widget.video.description,
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: MetricsSpacing.xl),
            MetricsButton(
              label: 'Create and save',
              onPressed: length == 0
                  ? null
                  : () async {
                      await ref
                          .read(videoCollectionsProvider.notifier)
                          .createCollection(
                            name: _controller.text.trim(),
                            videoId: widget.video.id,
                          );
                      if (context.mounted) Navigator.of(context).pop(true);
                    },
            ),
          ],
        ),
      ),
    );
  }
}