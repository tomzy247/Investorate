import '../domain/podcast.dart';

const _audioA =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
const _audioB =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3';
const _audioC =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3';
const _audioD =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3';

final mockShows = <PodcastShow>[
  const PodcastShow(
    id: 'morning-brief',
    title: 'Morning Brief',
    host: 'Newsroom',
    description:
        'The 10-minute market briefing before you trade. Top movers, FX and the one story to watch, every weekday.',
    artworkUrl:
        'https://images.unsplash.com/photo-1478737270239-2f02b77fc618?w=400',
    featured: true,
    scheduleLabel: 'Daily · 7am',
    scheduleHeadline: 'Daily at 7am',
    episodeCount: 214,
    category: PodcastCategory.morningBrief,
    artworkVariant: 0,
  ),
  const PodcastShow(
    id: 'market-close',
    title: 'Market Close',
    host: 'Markets desk',
    description:
        'ASI moves, sector leaders and closing prices in under twenty-five minutes.',
    artworkUrl:
        'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=400',
    featured: false,
    scheduleLabel: 'Weekdays · 5pm',
    category: PodcastCategory.marketClose,
    artworkVariant: 1,
  ),
  const PodcastShow(
    id: 'money-talks',
    title: 'Money Talks',
    host: 'Ugodre Obi-Chukwu',
    description:
        'Long-form conversations on money, careers and building wealth slowly.',
    artworkUrl:
        'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400',
    featured: false,
    scheduleLabel: 'Weekly',
    category: PodcastCategory.interview,
    artworkVariant: 2,
  ),
  const PodcastShow(
    id: 'ftm',
    title: 'FTM with Ugodre',
    host: 'Ugodre Obi-Chukwu',
    description:
        'Interviews with CEOs, policymakers and investors shaping Nigerian markets.',
    artworkUrl:
        'https://images.unsplash.com/photo-1496293455974-f038cb710f44?w=400',
    featured: false,
    scheduleLabel: 'Biweekly',
    category: PodcastCategory.interview,
    artworkVariant: 3,
  ),
];

PodcastShow showForId(String id) {
  return mockShows.firstWhere((show) => show.id == id);
}

final mockEpisodes = <PodcastEpisode>[
  PodcastEpisode(
    id: 'ep-morning-214',
    showId: 'morning-brief',
    episodeNumber: 214,
    title: 'NGX opens the week higher as banks rally',
    description:
        'Banks lead the rebound; cement names steady ahead of dividend season.',
    audioUrl: _audioA,
    durationSeconds: 30 * 60 + 26,
    publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
    takeaways: const [
      'Banks led gains: GTCO +3.1%, Zenith +2.4%',
      'FX backlog clearance lifted the naira to ₦1,482/\$',
    ],
    mentionedTickers: const ['GTCO', 'ZENITHBANK'],
    chapters: const [
      PodcastChapter(title: 'Market open: what moved', startSeconds: 0),
      PodcastChapter(title: 'FX: naira’s best week in 5 months', startSeconds: 190),
      PodcastChapter(title: 'Bank earnings season', startSeconds: 502),
      PodcastChapter(title: 'Dangote’s dividend surprise', startSeconds: 880),
      PodcastChapter(title: 'One stock to watch', startSeconds: 1315),
    ],
    relatedStoryId: 's4',
  ),
  PodcastEpisode(
    id: 'ep-market-close-1',
    showId: 'market-close',
    episodeNumber: 88,
    title: 'Market Close: Naira firms at ₦1,482/\$',
    description: 'Official window liquidity improved; ASI ends flat.',
    audioUrl: _audioB,
    durationSeconds: 22 * 60,
    publishedAt: DateTime.now(),
    takeaways: const [
      'Naira firmed at the official window.',
      'FX turnover picked up into the close.',
      'Industrials lagged banks on the day.',
    ],
    chapters: const [
      PodcastChapter(title: 'FX', startSeconds: 0),
      PodcastChapter(title: 'Sectors', startSeconds: 540),
    ],
    relatedStoryId: 's2',
  ),
  PodcastEpisode(
    id: 'ep-morning-213',
    showId: 'morning-brief',
    episodeNumber: 213,
    title: 'MPC hold, naira calm, banks rebound',
    description: 'Rates unchanged; traders position for a long quarter.',
    audioUrl: _audioC,
    durationSeconds: 28 * 60,
    publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    takeaways: const [
      'CBN kept the policy rate at 27.5%.',
      'Official FX liquidity improved for a second day.',
      'Bank stocks led the NGX rebound.',
    ],
    chapters: const [
      PodcastChapter(title: 'Rates decision', startSeconds: 0),
      PodcastChapter(title: 'Naira and FX', startSeconds: 95),
      PodcastChapter(title: 'Market wrap', startSeconds: 210),
    ],
    relatedStoryId: 's3',
  ),
  PodcastEpisode(
    id: 'ep-ftm-1',
    showId: 'ftm',
    episodeNumber: 42,
    title: 'What a rate hold means for borrowers',
    description:
        'Ugodre unpacks the MPC decision and what households should watch next.',
    audioUrl: _audioD,
    durationSeconds: 1480,
    publishedAt: DateTime.now().subtract(const Duration(days: 2)),
    takeaways: const [
      'A hold is not the same as cheaper credit.',
      'Real yields matter more than headline rates.',
      'SMEs should plan for sticky lending costs.',
    ],
    chapters: const [
      PodcastChapter(title: 'The decision', startSeconds: 0),
      PodcastChapter(title: 'Credit markets', startSeconds: 420),
    ],
    relatedStoryId: 's3',
  ),
  PodcastEpisode(
    id: 'ep-money-1',
    showId: 'money-talks',
    episodeNumber: 12,
    title: 'Building a cash buffer before chasing returns',
    description:
        'Emergency funds, T-bills and the discipline of waiting.',
    audioUrl: _audioC,
    durationSeconds: 1860,
    publishedAt: DateTime.now().subtract(const Duration(days: 4)),
    takeaways: const [
      'Keep 3–6 months of expenses liquid.',
      'Use regulated funds for idle cash.',
    ],
    chapters: const [
      PodcastChapter(title: 'Why a buffer', startSeconds: 0),
    ],
    relatedStoryId: 's6',
  ),
];

/// Demo progress for Continue Listening when nothing is saved yet.
const podcastContinueListenDemoEpisodeId = 'ep-morning-214';
const podcastContinueListenDemoPositionSeconds = 12 * 60 + 4;