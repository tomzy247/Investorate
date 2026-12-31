import 'package:flutter/material.dart';

import '../../../../core/tokens/metrics_colors.dart';
import '../../../../core/tokens/metrics_spacing.dart';
import '../../../../core/widgets/metrics_text.dart';
import '../../../../core/widgets/metrics_ticker_chip.dart';

class ForumTrendingQuote {
  const ForumTrendingQuote({
    required this.symbol,
    required this.changePercent,
  });

  final String symbol;
  final double changePercent;
}

const defaultForumTrendingQuotes = <ForumTrendingQuote>[
  ForumTrendingQuote(symbol: 'DANGCEM', changePercent: 8.04),
  ForumTrendingQuote(symbol: 'MTNN', changePercent: -2.10),
  ForumTrendingQuote(symbol: 'GTCO', changePercent: 3.12),
  ForumTrendingQuote(symbol: 'NGXASI', changePercent: 0.82),
];

class MetricsForumTrendingStrip extends StatelessWidget {
  const MetricsForumTrendingStrip({
    super.key,
    this.quotes = defaultForumTrendingQuotes,
  });

  final List<ForumTrendingQuote> quotes;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: MetricsSpacing.lg,
            bottom: MetricsSpacing.sm,
          ),
          child: MetricsText(
            'Trending',
            variant: MetricsTextVariant.labelMedium,
            tone: MetricsTextTone.tertiary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: MetricsSpacing.lg),
            itemCount: quotes.length,
            separatorBuilder: (_, _) => const SizedBox(width: MetricsSpacing.sm),
            itemBuilder: (context, index) {
              final quote = quotes[index];
              return MetricsTickerChip(
                ticker: quote.symbol,
                change: quote.changePercent,
              );
            },
          ),
        ),
        const SizedBox(height: MetricsSpacing.md),
        Divider(height: 1, color: colors.borderDefault),
      ],
    );
  }
}