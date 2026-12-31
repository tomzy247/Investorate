import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';
import 'metrics_video_ui_colors.dart';

class VideoMarketQuote {
  const VideoMarketQuote({
    required this.symbol,
    required this.priceLabel,
    required this.changePercent,
  });

  final String symbol;
  final String priceLabel;
  final double changePercent;
}

const defaultVideoMarketStrip = <VideoMarketQuote>[
  VideoMarketQuote(
    symbol: 'MTNN',
    priceLabel: '₦2,930.93',
    changePercent: 8.84,
  ),
  VideoMarketQuote(
    symbol: 'DANGCEM',
    priceLabel: '₦1,309.00',
    changePercent: 8.04,
  ),
  VideoMarketQuote(
    symbol: 'GTCO',
    priceLabel: '₦48.25',
    changePercent: 3.12,
  ),
];

class MetricsVideoFeedChrome extends StatelessWidget {
  const MetricsVideoFeedChrome({
    super.key,
    required this.feedTabIndex,
    required this.onFeedTabSelected,
    required this.onSearch,
    this.captionsEnabled = false,
    this.onToggleCaptions,
    this.marketQuotes = defaultVideoMarketStrip,
  });

  final int feedTabIndex;
  final ValueChanged<int> onFeedTabSelected;
  final VoidCallback onSearch;
  final bool captionsEnabled;
  final VoidCallback? onToggleCaptions;
  final List<VideoMarketQuote> marketQuotes;

  static const _tabs = ['Following', 'For you', 'Markets'];

  @override
  Widget build(BuildContext context) {
    final vui = context.videoUi;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: vui.chromeBackground,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                MetricsSpacing.md,
                MetricsSpacing.xs,
                MetricsSpacing.sm,
                MetricsSpacing.sm,
              ),
              child: Row(
                children: [
                  if (onToggleCaptions != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      onPressed: onToggleCaptions,
                      icon: Icon(
                        captionsEnabled
                            ? Icons.closed_caption
                            : Icons.closed_caption_off,
                        color: isLight ? vui.chromeIcon : vui.chromeIcon,
                        size: 22,
                      ),
                    )
                  else
                    const SizedBox(width: 36),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _tabs.length; i++) ...[
                          if (i > 0) const SizedBox(width: MetricsSpacing.lg),
                          _FeedTab(
                            label: _tabs[i],
                            selected: feedTabIndex == i,
                            onTap: () => onFeedTabSelected(i),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    onPressed: onSearch,
                    icon: Icon(Icons.search, color: vui.chromeIcon),
                  ),
                ],
              ),
            ),
          ),
          _VideoMarketStrip(quotes: marketQuotes),
        ],
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  const _FeedTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vui = context.videoUi;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MetricsText(
            label,
            variant: MetricsTextVariant.labelLarge,
            color: selected ? vui.chromeTabSelected : vui.chromeTabMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2,
            width: selected ? 28 : 0,
            decoration: BoxDecoration(
              color: vui.chromeTabUnderline,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoMarketStrip extends StatelessWidget {
  const _VideoMarketStrip({required this.quotes});

  final List<VideoMarketQuote> quotes;

  @override
  Widget build(BuildContext context) {
    final vui = context.videoUi;
    final colors = context.colors;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final symbolColor = isLight ? colors.textPrimary : MetricsPrimitives.navy900;
    final priceColor = isLight ? colors.textSecondary : MetricsPrimitives.navy700;

    return DecoratedBox(
      decoration: BoxDecoration(color: vui.marketStripBackground),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.md),
          itemCount: quotes.length,
          separatorBuilder: (_, _) => const SizedBox(width: MetricsSpacing.lg),
          itemBuilder: (context, index) {
            final quote = quotes[index];
            final positive = quote.changePercent >= 0;
            final changeLabel =
                '${positive ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%';
            return Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MetricsText(
                    quote.symbol,
                    variant: MetricsTextVariant.labelMedium,
                    fontWeight: FontWeight.w700,
                    color: symbolColor,
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                  MetricsText(
                    quote.priceLabel,
                    variant: MetricsTextVariant.labelMedium,
                    color: priceColor,
                  ),
                  const SizedBox(width: MetricsSpacing.sm),
                  MetricsText(
                    changeLabel,
                    variant: MetricsTextVariant.labelMedium,
                    fontWeight: FontWeight.w600,
                    tone:
                        positive ? MetricsTextTone.gain : MetricsTextTone.loss,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}