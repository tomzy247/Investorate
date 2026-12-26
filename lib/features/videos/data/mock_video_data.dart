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
    description: 'A 45-second NMTV brief on the latest rate decision.',
    category: NewsCategory.markets,
    thumbnailUrl: _thumbs[0],
    hlsUrl: _hlsA,
    mp4Url: _mp4A,
    durationSeconds: 46,
    likeCount: 128,
    relatedStoryId: 's3',
    captions: _captions(const [
      'The CBN kept the policy rate at 27.5 percent.',
      'Inflation eased for a third month, but stayed high.',
      'Borrowing costs are unlikely to fall quickly.',
      'Watch the naira and credit markets next.',
    ]),
  ),
  NmtvVideo(
    id: 'v2',
    title: 'Naira steadies as official window liquidity improves',
    description: 'FX dealers on why the parallel premium narrowed.',
    category: NewsCategory.economy,
    thumbnailUrl: _thumbs[1],
    hlsUrl: _hlsB,
    mp4Url: _mp4B,
    durationSeconds: 52,
    likeCount: 96,
    relatedStoryId: 's2',
    captions: _captions(const [
      'The naira held a tighter range this week.',
      'Dollar sales to authorised dealers continued.',
      'Importers reported slightly better lead times.',
      'Retail FX demand is still elevated.',
    ]),
  ),
  NmtvVideo(
    id: 'v3',
    title: 'Bank stocks lead the NGX rebound',
    description: 'Why turnover improved after two weak sessions.',
    category: NewsCategory.markets,
    thumbnailUrl: _thumbs[2],
    hlsUrl: _hlsC,
    mp4Url: _mp4C,
    durationSeconds: 41,
    likeCount: 84,
    relatedStoryId: 's4',
    captions: _captions(const [
      'Bank shares recovered after profit-taking.',
      'The All-Share Index closed higher.',
      'Local institutions were net buyers.',
    ]),
  ),
  NmtvVideo(
    id: 'v4',
    title: 'Dangote Cement volumes pick up',
    description: 'Energy costs eased at key plants this quarter.',
    category: NewsCategory.companies,
    thumbnailUrl: _thumbs[3],
    hlsUrl: _hlsA,
    mp4Url: _mp4A,
    durationSeconds: 38,
    likeCount: 61,
    relatedStoryId: 's1',
    captions: _captions(const [
      'Domestic cement volumes rose.',
      'Gas supply improved at major plants.',
      'Construction activity is picking up.',
    ]),
  ),
  NmtvVideo(
    id: 'v5',
    title: 'What cheaper data means for fintech apps',
    description: 'A short look at usage after the latest tariff moves.',
    category: NewsCategory.tech,
    thumbnailUrl: _thumbs[4],
    hlsUrl: _hlsB,
    mp4Url: _mp4B,
    durationSeconds: 44,
    likeCount: 73,
    captions: _captions(const [
      'Fintech apps saw longer sessions.',
      'Payments traffic rose in the evening peak.',
      'Founders still watch FX for server costs.',
    ]),
  ),
];
