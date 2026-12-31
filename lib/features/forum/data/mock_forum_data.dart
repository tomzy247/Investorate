import '../domain/forum.dart';

const currentForumUserId = 'me';

const communityGuidelines = '''
METRICS Forum is for market discussion, not investment advice.

• Be civil. No harassment, hate, or personal attacks.
• No spam, pump-and-dump schemes, or impersonation.
• Disclose if you are talking up a stock you hold.
• Report posts that break these rules. Moderators review every report.

By posting, you agree to these guidelines.
''';

final _now = DateTime.now();

DateTime _hoursAgo(int hours) => _now.subtract(Duration(hours: hours));
DateTime _minutesAgo(int minutes) => _now.subtract(Duration(minutes: minutes));

final mockForumUsers = <ForumUser>[
  ForumUser(
    id: currentForumUserId,
    name: 'You',
    handle: 'you',
    bio: 'METRICS reader.',
    followerCount: 0,
  ),
  ForumUser(
    id: 'u1',
    name: 'Nairametrics Desk',
    handle: 'nairametrics',
    bio: 'Newsroom notes on markets, policy and companies.',
    followerCount: 12840,
    verified: true,
  ),
  ForumUser(
    id: 'u2',
    name: 'Adaeze Okafor',
    handle: 'adaeze_trades',
    bio:
        'Equities analyst in Lagos. Long-term value investor, mostly NGX industrials and banks. Not financial advice.',
    role: 'Equities analyst',
    followerCount: 1204,
    followingCount: 318,
    postCount: 86,
    joinedAt: DateTime(2025, 3, 15),
    disclosedHolds: const ['DANGCEM', 'ZENITHBANK'],
    verified: true,
  ),
  ForumUser(
    id: 'u3',
    name: 'Chidi Nwosu',
    handle: 'chidi_ngx',
    bio: 'Lagos equities. Banks, cement, and the ASI.',
    role: 'Retail equities trader',
    followerCount: 1504,
  ),
  ForumUser(
    id: 'u4',
    name: 'Fatima Bello',
    handle: 'fatima_credit',
    bio: 'Banking and credit cycles on the NGX.',
    role: 'Credit analyst, tier-one banks',
    followerCount: 677,
  ),
  ForumUser(
    id: 'u5',
    name: 'Chinedu Okafor',
    handle: 'chinedu_okafor',
    bio: 'Markets desk notes and company deep dives.',
    role: 'Nairametrics markets editor',
    followerCount: 1840,
  ),
  ForumUser(
    id: 'u6',
    name: 'Ngozi Eze',
    handle: 'ngozi_invests',
    bio: 'Telco and consumer names on the NGX.',
    role: 'Buy-side equities analyst',
    followerCount: 1204,
    verified: true,
  ),
  ForumUser(
    id: 'u7',
    name: 'Tunde Bakare',
    handle: 'tundeb',
    bio: 'Banks, recapitalisation and dividend stories.',
    role: 'Banking & markets columnist',
    followerCount: 2408,
  ),
  ForumUser(
    id: 'u8',
    name: 'Kemi Lawal',
    handle: 'kemi_l',
    bio: 'Tier-one banks and dividend outlook.',
    role: 'Equity research associate',
    followerCount: 812,
  ),
];

final mockForumPosts = <ForumPost>[
  ForumPost(
    id: 'p1',
    authorId: 'u2',
    body:
        'Dangote Cement’s ₦30 dividend is the clearest signal in industrials this week. Valuation still looks full, but cash return matters if rates stay elevated. \$DANGCEM',
    createdAt: _minutesAgo(12),
    likeCount: 82,
    replyCount: 14,
    repostCount: 6,
  ),
  ForumPost(
    id: 'p1b',
    authorId: 'u2',
    body:
        'Zenith’s payout ratio debate is back. I’m watching CET1 after the recap noise settles — dividends may lag price action. \$ZENITHBANK',
    createdAt: _now.subtract(const Duration(days: 2, hours: 3)),
    likeCount: 41,
    replyCount: 8,
    repostCount: 3,
  ),
  ForumPost(
    id: 'p2',
    authorId: 'u1',
    body:
        'Official window liquidity looks better, but retail FX demand is still sticky. We linked the full note below.',
    createdAt: _minutesAgo(34),
    likeCount: 86,
    replyCount: 12,
    repostCount: 14,
    storyId: 's2',
  ),
  ForumPost(
    id: 'p3',
    authorId: 'u7',
    body:
        'Banks rallying ahead of the recapitalisation deadline. Who’s raising next?',
    createdAt: _minutesAgo(40),
    likeCount: 204,
    replyCount: 31,
    repostCount: 12,
    storyId: 's4',
  ),
  ForumPost(
    id: 'p4',
    authorId: 'u6',
    body:
        'MTNN data yields are getting interesting again after the tariff noise. Still cautious on capex into Q1. \$MTNN',
    createdAt: _minutesAgo(5),
    likeCount: 47,
    replyCount: 6,
    repostCount: 5,
  ),
  ForumPost(
    id: 'p4b',
    authorId: 'u4',
    body:
        'Fintech lenders shortening tenors is a credit-cycle signal, not just a pricing tweak. Watch default commentary into year-end.',
    createdAt: _hoursAgo(5),
    likeCount: 33,
    replyCount: 4,
    repostCount: 4,
    storyId: 's5',
  ),
  ForumPost(
    id: 'p5',
    authorId: 'u3',
    body:
        'Quoting the desk: a hold is not a cut. Real yields still matter more than the headline MPR.',
    createdAt: _hoursAgo(6),
    likeCount: 22,
    replyCount: 0,
    repostCount: 3,
    quotedPostId: 'p2',
  ),
  ForumPost(
    id: 'r1',
    authorId: 'u4',
    body: 'Agree. Household credit is still pricing the last hiking cycle.',
    createdAt: _hoursAgo(1),
    likeCount: 9,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'p1',
  ),
  ForumPost(
    id: 'r2',
    authorId: 'u2',
    body:
        'Parallel premium narrowed today but importers are still hedging for a month ahead.',
    createdAt: _hoursAgo(1),
    likeCount: 6,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'p2',
  ),
  ForumPost(
    id: 'rt1',
    authorId: 'u6',
    body:
        'Fidelity and FCMB still need to raise. Expect rights issues before Q2.',
    createdAt: _minutesAgo(30),
    likeCount: 38,
    replyCount: 4,
    repostCount: 1,
    replyToId: 'p3',
  ),
  ForumPost(
    id: 'rt1a',
    authorId: 'u3',
    body: 'Rights timelines will be noisy — watch the CBN window in March.',
    createdAt: _minutesAgo(18),
    likeCount: 11,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'rt1',
  ),
  ForumPost(
    id: 'rt2',
    authorId: 'u8',
    body:
        'Zenith already met the threshold. The rally there is about dividends, not capital. \$ZENITHBANK',
    createdAt: _minutesAgo(22),
    likeCount: 19,
    replyCount: 2,
    repostCount: 0,
    replyToId: 'p3',
  ),
];