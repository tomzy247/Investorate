import '../domain/podcast.dart';

const _audioA =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
const _audioB =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3';
const _audioC =
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3';

final mockShows = <PodcastShow>[
  const PodcastShow(
    id: 'daily-brief',
    title: 'Nairametrics Daily Brief',
    host: 'Newsroom',
    description:
        'A short audio briefing of the day’s most important markets and economy stories.',
    artworkUrl:
        'https://images.unsplash.com/photo-1478737270239-2f02b77fc618?w=400',
    featured: true,
  ),
  const PodcastShow(
    id: 'ftm',
    title: 'FTM with Ugodre',
    host: 'Ugodre Obi-Chukwu',
    description:
        'Conversations on markets, policy and the decisions behind Nigeria’s biggest companies.',
    artworkUrl:
        'https://images.unsplash.com/photo-1590602847861-f357a9332bbc?w=400',
    featured: false,
  ),
  const PodcastShow(
    id: 'coffee-table',
    title: 'The Coffee Table with Ugodre',
    host: 'Ugodre Obi-Chukwu',
    description:
        'A slower conversation on money, careers and the habits of long-term investors.',
    artworkUrl:
        'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?w=400',
    featured: false,
  ),
];

final mockEpisodes = <PodcastEpisode>[
  PodcastEpisode(
    id: 'ep-brief-1',
    showId: 'daily-brief',
    title: 'MPC hold, naira calm, banks rebound',
    description:
        'Today’s Top 10 in audio: rates, FX, and the stories moving markets.',
    audioUrl: _audioA,
    durationSeconds: 372,
    publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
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
    title: 'What a rate hold means for borrowers',
    description:
        'Ugodre unpacks the MPC decision and what households should watch next.',
    audioUrl: _audioB,
    durationSeconds: 1480,
    publishedAt: DateTime.now().subtract(const Duration(days: 1)),
    takeaways: const [
      'A hold is not the same as cheaper credit.',
      'Real yields matter more than headline rates.',
      'SMEs should plan for sticky lending costs.',
    ],
    chapters: const [
      PodcastChapter(title: 'The decision', startSeconds: 0),
      PodcastChapter(title: 'Credit markets', startSeconds: 420),
      PodcastChapter(title: 'What to do now', startSeconds: 980),
    ],
    relatedStoryId: 's3',
  ),
  PodcastEpisode(
    id: 'ep-coffee-1',
    showId: 'coffee-table',
    title: 'Building a cash buffer before chasing returns',
    description:
        'A practical conversation on emergency funds, T-bills and patience.',
    audioUrl: _audioC,
    durationSeconds: 1860,
    publishedAt: DateTime.now().subtract(const Duration(days: 3)),
    takeaways: const [
      'Keep 3–6 months of expenses liquid.',
      'Use regulated funds for idle cash.',
      'Do not invest money you may need this quarter.',
    ],
    chapters: const [
      PodcastChapter(title: 'Why a buffer', startSeconds: 0),
      PodcastChapter(title: 'Where to keep cash', startSeconds: 540),
      PodcastChapter(title: 'Common mistakes', startSeconds: 1200),
    ],
    relatedStoryId: 's6',
  ),
];
