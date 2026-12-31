import '../../../core/models/category.dart';
import '../domain/video.dart';

const _hlsA =
    'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8';
const _hlsB =
    'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8';
const _hlsC =
    'https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/bipbop_4x3_variant.m3u8';

const _mp4A =
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4';
const _mp4B =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4';
const _mp4C =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4';

const _thumbs = [
  'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
  'https://images.unsplash.com/photo-1526304640581-d334cdbbf45e?w=800',
  'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=800',
  'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=800',
  'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800',
];

const _fxChips = [
  VideoStockChip(symbol: 'DANGCEM', changePercent: 8.04),
  VideoStockChip(symbol: 'GTCO', changePercent: 3.12),
];

List<VideoCaption> _captions(List<String> lines) {
  return [
    for (var i = 0; i < lines.length; i++)
      VideoCaption(
        start: Duration(seconds: i * 4),
        end: Duration(seconds: (i + 1) * 4),
        text: lines[i],
      ),
  ];
}

final mockVideos = <NmtvVideo>[
  NmtvVideo(
    id: 'v1',
    title: 'MPC hold: what 27.5% means for borrowers',
    description:
        'Why the policy rate pause matters for loans and the naira — in under a minute.',
    category: NewsCategory.markets,
    thumbnailUrl: _thumbs[0],
    hlsUrl: _hlsA,
    mp4Url: _mp4A,
    durationSeconds: 46,
    likeCount: 4200,
    commentCount: 128,
    relatedStoryId: 's3',
    hashtags: const ['#CBN', '#Rates', '#Inflation'],
    stockChips: _fxChips,
    captions: _captions(const [
      'The CBN kept the policy rate at 27.5 percent.',
      'Inflation eased for a third month, but stayed high.',
      'Borrowing costs are unlikely to fall quickly.',
      'Watch the naira and credit markets next.',
    ]),
  ),
  NmtvVideo(
    id: 'v2',
    title: 'Naira firms as CBN clears FX backlog',
    description:
        'Why the naira just had its best week in 5 months, in 60 seconds 👇',
    category: NewsCategory.economy,
    thumbnailUrl: _thumbs[1],
    hlsUrl: _hlsB,
    mp4Url: _mp4B,
    durationSeconds: 62,
    likeCount: 12400,
    commentCount: 486,
    relatedStoryId: 's2',
    hashtags: const ['#Naira', '#CBN', '#Forex'],
    stockChips: _fxChips,
    captions: _captions(const [
      'The naira held a tighter range this week.',
      '...the CBN cleared about \$2 billion of the FX backlog, and traders reacted.',
      'Importers reported slightly better lead times.',
      'Retail FX demand is still elevated.',
    ]),
  ),
  NmtvVideo(
    id: 'v3',
    title: 'Bank stocks lead the NGX rebound',
    description: 'GTCO and tier-one names drove turnover after two weak sessions.',
    category: NewsCategory.markets,
    thumbnailUrl: _thumbs[2],
    hlsUrl: _hlsC,
    mp4Url: _mp4C,
    durationSeconds: 41,
    likeCount: 8900,
    commentCount: 214,
    relatedStoryId: 's4',
    hashtags: const ['#NGX', '#Banks', '#Markets'],
    stockChips: const [
      VideoStockChip(symbol: 'GTCO', changePercent: 3.12),
      VideoStockChip(symbol: 'ACCESSCORP', changePercent: 2.41),
    ],
    captions: _captions(const [
      'Bank shares recovered after profit-taking.',
      'The All-Share Index closed higher.',
      'Local institutions were net buyers.',
    ]),
  ),
  NmtvVideo(
    id: 'v4',
    title: 'Dangote Cement volumes pick up',
    description: 'Energy costs eased at key plants — what it means for margins.',
    category: NewsCategory.companies,
    thumbnailUrl: _thumbs[3],
    hlsUrl: _hlsA,
    mp4Url: _mp4A,
    durationSeconds: 38,
    likeCount: 6100,
    commentCount: 92,
    relatedStoryId: 's1',
    hashtags: const ['#Dangote', '#Cement', '#NGX'],
    stockChips: const [
      VideoStockChip(symbol: 'DANGCEM', changePercent: 8.04),
    ],
    captions: _captions(const [
      'Domestic cement volumes rose.',
      'Gas supply improved at major plants.',
      'Construction activity is picking up.',
    ]),
  ),
  NmtvVideo(
    id: 'v5',
    title: 'What cheaper data means for fintech apps',
    description: 'Session lengths are up after the latest tariff moves.',
    category: NewsCategory.tech,
    thumbnailUrl: _thumbs[4],
    hlsUrl: _hlsB,
    mp4Url: _mp4B,
    durationSeconds: 44,
    likeCount: 7300,
    commentCount: 156,
    hashtags: const ['#Fintech', '#Data', '#Startups'],
    stockChips: const [
      VideoStockChip(symbol: 'MTNN', changePercent: 8.84),
    ],
    captions: _captions(const [
      'Fintech apps saw longer sessions.',
      'Payments traffic rose in the evening peak.',
      'Founders still watch FX for server costs.',
    ]),
  ),
];