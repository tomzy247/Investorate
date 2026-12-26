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

const mockForumUsers = <ForumUser>[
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
  ),
  ForumUser(
    id: 'u2',
    name: 'Adaeze Okonkwo',
    handle: 'adaeze_fx',
    bio: 'FX dealer. Watching the official window and the parallel premium.',
    followerCount: 932,
  ),
  ForumUser(
    id: 'u3',
    name: 'Chidi Nwosu',
    handle: 'chidi_ngx',
    bio: 'Lagos equities. Banks, cement, and the ASI.',
    followerCount: 1504,
  ),
  ForumUser(
    id: 'u4',
    name: 'Fatima Bello',
    handle: 'fatima_credit',
    bio: 'Credit analyst covering banks and fintech lenders.',
    followerCount: 677,
  ),
];

final mockForumPosts = <ForumPost>[
  ForumPost(
    id: 'p1',
    authorId: 'u1',
    body:
        'MPC hold at 27.5%. Borrowers should not expect cheaper credit this quarter. Full note in the Top 10.',
    createdAt: _hoursAgo(1),
    likeCount: 86,
    replyCount: 2,
    repostCount: 14,
    storyId: 's3',
    pinned: true,
  ),
  ForumPost(
    id: 'p2',
    authorId: 'u2',
    body:
        'Official window liquidity looks better, but retail demand is still sticky. \$ZENITHBANK and the other banks will feel any FX squeeze first.',
    createdAt: _hoursAgo(2),
    likeCount: 41,
    replyCount: 1,
    repostCount: 7,
    storyId: 's2',
  ),
  ForumPost(
    id: 'p3',
    authorId: 'u3',
    body:
        'Bank names led the rebound. If turnover holds above ₦15bn, the ASI can keep grinding higher. \$GTCO \$ZENITHBANK',
    createdAt: _hoursAgo(3),
    likeCount: 58,
    replyCount: 1,
    repostCount: 11,
    storyId: 's4',
  ),
  ForumPost(
    id: 'p4',
    authorId: 'u4',
    body:
        'Fintech lenders shortening tenors is a credit-cycle signal, not just a pricing tweak. Watch default commentary into year-end.',
    createdAt: _hoursAgo(5),
    likeCount: 33,
    replyCount: 0,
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
    quotedPostId: 'p1',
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
    body: 'Watch the naira. A quieter FX week would do more than a 50bp cut.',
    createdAt: _hoursAgo(1),
    likeCount: 6,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'p1',
  ),
  ForumPost(
    id: 'r3',
    authorId: 'u3',
    body: 'Importers I spoke to still budget a wide band, even with better supply.',
    createdAt: _hoursAgo(2),
    likeCount: 4,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'p2',
  ),
  ForumPost(
    id: 'r4',
    authorId: 'u1',
    body: 'Breadth was positive today. That matters more than one bank rally.',
    createdAt: _hoursAgo(3),
    likeCount: 5,
    replyCount: 0,
    repostCount: 0,
    replyToId: 'p3',
  ),
];
