import '../../../core/models/category.dart';
import '../domain/story.dart';

final _now = DateTime.now();

DateTime _hoursAgo(int hours) => _now.subtract(Duration(hours: hours));

const _images = [
  'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
  'https://images.unsplash.com/photo-1526304640581-d334cdbbf45e?w=800',
  'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=800',
  'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=800',
  'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=800',
];

final mockStories = <Story>[
  Story(
    id: 's1',
    rank: 1,
    category: NewsCategory.markets,
    publishedAt: _hoursAgo(2),
    headline:
        'Dangote Cement shares rally 8% as investors price in higher dividend payout',
    summary: const [
      'The cement maker\'s stock hit a new 52-week high on the NGX after its board proposed a ₦30 final dividend.',
      'Analysts said the payout, if approved, would be the largest cash return to shareholders in three years.',
    ],
    body:
        'Dangote Cement shares jumped on the Nigerian Exchange after the board proposed a ₦30 final dividend. The stock touched a new 52-week high as investors priced in a larger cash return.\n\nThe rally came with heavier volume than the recent average. Dealers said local institutions added to positions after the filing.\n\nShareholders will vote on the payout at the next annual meeting. Analysts said a confirmed dividend could keep the stock supported even if broader market volumes cool.',
    imageUrl: _images[4],
    upCount: 214,
    fireCount: 96,
    downCount: 18,
    importance: 5,
    ticker: 'DANGCEM',
    tickerChange: 8.04,
    keyNumbers: const [
      KeyNumber(
        label: 'Share price',
        value: '₦712.00',
        changePercent: 8.04,
      ),
      KeyNumber(label: 'Final dividend', value: '₦30.00'),
      KeyNumber(label: '52-week high', value: '₦712.00'),
    ],
  ),
  Story(
    id: 's2',
    rank: 2,
    category: NewsCategory.economy,
    publishedAt: _hoursAgo(4),
    headline: 'Naira firms to ₦1,482/\$ as CBN clears FX backlog',
    summary: const [
      'The naira held a tighter range after the CBN sold dollars to authorised dealers for a second day.',
      'Importers said lead times for raw materials improved slightly, though retail FX demand remains high.',
    ],
    body:
        'The naira closed little changed against the dollar after the official window recorded stronger turnover. Traders said improved dollar supply from oil receipts and portfolio inflows helped calm the market.\n\nThe parallel market premium narrowed, a sign that pent-up demand is easing. Economists cautioned that one quiet week does not confirm a lasting trend.\n\nBusinesses that import inputs said they still budget for volatility, but fewer of them are delaying shipments.',
    imageUrl: _images[1],
    upCount: 168,
    fireCount: 74,
    downCount: 22,
    importance: 5,
    keyNumbers: const [
      KeyNumber(label: 'Official', value: '₦1,480'),
      KeyNumber(label: 'Premium', value: '2.1%'),
    ],
  ),
  Story(
    id: 's3',
    rank: 3,
    category: NewsCategory.markets,
    publishedAt: _hoursAgo(5),
    headline: 'CBN holds rate at 27.5% as inflation eases for third month',
    summary: const [
      'The Monetary Policy Committee kept the policy rate unchanged, citing a gradual slowdown in headline inflation.',
      'Analysts expect the hold to support the naira while leaving borrowing costs elevated for households and SMEs.',
    ],
    body:
        'The Central Bank of Nigeria held the monetary policy rate at 27.5 percent after a two-day meeting in Abuja. Officials said the decision balances the need to keep inflation on a downward path with signs of strain in credit markets.\n\nHeadline inflation slowed for a third consecutive month, helped by a firmer naira and improved food supply in some northern markets. Core inflation remains sticky, which is why the committee resisted a cut.\n\nBanks said lending rates to small businesses are unlikely to fall quickly. Manufacturers welcomed the pause but asked for clearer guidance on FX liquidity.',
    imageUrl: _images[0],
    upCount: 121,
    fireCount: 55,
    downCount: 9,
    importance: 4,
    keyNumbers: const [
      KeyNumber(label: 'MPR', value: '27.5%'),
      KeyNumber(label: 'Inflation', value: '21.4%'),
      KeyNumber(label: 'Hold streak', value: '3 meetings'),
    ],
  ),
  Story(
    id: 's4',
    rank: 4,
    category: NewsCategory.markets,
    publishedAt: _hoursAgo(6),
    headline:
        'Banking stocks lead NGX gains as Access, Zenith rise',
    summary: const [
      'Bank shares recovered after two sessions of profit-taking, lifting the broader market.',
      'Turnover improved as local institutions returned to large-cap names.',
    ],
    body:
        'The NGX All-Share Index closed higher as banking stocks recovered. Dealers said bargain hunting returned after valuations cooled last week.\n\nInsurance and industrial names were mixed. Market breadth was positive, with more advancers than decliners.\n\nAnalysts said foreign participation remains thin, so local pension funds continue to set the tone.',
    imageUrl: _images[0],
    upCount: 98,
    fireCount: 41,
    downCount: 11,
    importance: 4,
    keyNumbers: const [
      KeyNumber(label: 'ASI', value: '+1.2%'),
      KeyNumber(label: 'Turnover', value: '₦18.6bn'),
    ],
  ),
  Story(
    id: 's5',
    rank: 5,
    category: NewsCategory.tech,
    publishedAt: _hoursAgo(7),
    headline: 'Fintech lenders tighten credit as default rates stay elevated',
    summary: const [
      'Digital lenders are shortening tenors and raising pricing after a rise in missed repayments.',
      'The shift is pushing some borrowers back to informal credit and salary-advance products.',
    ],
    body:
        'Several Nigerian fintech lenders have tightened underwriting after default rates stayed above internal targets. Firms said they are using more bank-statement and payroll data before approving loans.\n\nConsumer advocates warned that higher pricing could exclude first-time borrowers. Operators argued that survival depends on better collections.\n\nRegulators have asked for clearer disclosure of total cost of credit on loan offers.',
    imageUrl: _images[3],
    upCount: 87,
    fireCount: 63,
    downCount: 27,
    importance: 3,
  ),
  Story(
    id: 's6',
    rank: 6,
    category: NewsCategory.people,
    publishedAt: _hoursAgo(8),
    headline: 'Ugodre: investors should watch real yields, not just headline rates',
    summary: const [
      'In a note to readers, Ugodre said falling inflation can raise real returns even if policy rates stay high.',
      'He urged households to compare after-inflation yields on funds, T-bills and dollar assets.',
    ],
    body:
        'Nairametrics founder Ugodre Obi-Chukwu said retail investors should focus on real yields as inflation cools. A high nominal rate can still destroy purchasing power if inflation stays close behind.\n\nHe recommended comparing money-market funds, treasury bills and dollar holdings on an after-inflation basis. The note also warned against chasing short-term equity rallies without a cash buffer.\n\nReaders asked for a simple weekly dashboard. That product sits outside this Phase 1 release.',
    imageUrl: _images[2],
    upCount: 143,
    fireCount: 88,
    downCount: 6,
    importance: 3,
  ),
  Story(
    id: 's7',
    rank: 7,
    category: NewsCategory.economy,
    publishedAt: _hoursAgo(10),
    headline: 'FAAC disbursement rises as oil receipts and VAT collections improve',
    summary: const [
      'States received a larger monthly allocation after oil earnings and VAT both increased.',
      'Analysts said the extra cash may ease salary delays but will not fix structural deficits.',
    ],
    body:
        'The Federation Account Allocation Committee shared a larger sum with federal, state and local governments. Higher oil receipts and stronger VAT collections drove the increase.\n\nState officials said the inflow will help with salaries and counterpart funding. Economists noted that debt service still absorbs a large share of revenue.\n\nThe next test is whether collections stay firm if oil prices slip.',
    imageUrl: _images[1],
    upCount: 76,
    fireCount: 29,
    downCount: 8,
    importance: 4,
    keyNumbers: const [
      KeyNumber(label: 'FAAC', value: '₦1.62tn'),
    ],
  ),
  Story(
    id: 's8',
    rank: 8,
    category: NewsCategory.companies,
    publishedAt: _hoursAgo(12),
    headline: 'MTN Nigeria grows data revenue as smartphone usage deepens',
    summary: const [
      'Data remains the main growth engine as more customers move from voice to apps and video.',
      'The operator said network investment will stay high to protect quality in major cities.',
    ],
    body:
        'MTN Nigeria reported another quarter of data-led growth. Average usage per subscriber rose as video and social apps took a larger share of traffic.\n\nThe company said 4G coverage expansion remains a priority, with selective 5G rollout in dense urban areas. Cost pressure from energy and FX is still a margin risk.\n\nInvestors will look for evidence that price adjustments are sticking without slowing subscriber growth.',
    imageUrl: _images[3],
    upCount: 91,
    fireCount: 37,
    downCount: 14,
    importance: 3,
    ticker: 'MTNN',
    tickerChange: 1.45,
  ),
  Story(
    id: 's9',
    rank: 9,
    category: NewsCategory.markets,
    publishedAt: _hoursAgo(14),
    headline: 'T-bill stop rates ease as liquidity stays flush in the banking system',
    summary: const [
      'Stop rates at the latest auction declined slightly as banks sought to deploy excess cash.',
      'Real yields remain positive for now, keeping bills attractive versus some deposit products.',
    ],
    body:
        'Treasury bill stop rates eased at the latest auction. Liquidity in the banking system remained high, and demand concentrated on the longer tenor.\n\nFund managers said bills still offer a clean way to earn a real return while inflation trends down. A sharper drop in stop rates would push some cash toward equities or longer bonds.\n\nRetail investors can access similar exposure through regulated money-market funds.',
    imageUrl: _images[2],
    upCount: 64,
    fireCount: 22,
    downCount: 5,
    importance: 3,
    keyNumbers: const [
      KeyNumber(label: '364-day', value: '18.9%'),
    ],
  ),
  Story(
    id: 's10',
    rank: 10,
    category: NewsCategory.tech,
    publishedAt: _hoursAgo(16),
    headline: 'Nigeria data centre pipeline expands as cloud demand from banks rises',
    summary: const [
      'New capacity is being planned around Lagos as banks and fintechs move more workloads to local cloud.',
      'Power reliability and fibre access remain the main constraints for operators.',
    ],
    body:
        'Developers are lining up new data-centre capacity as Nigerian banks and fintechs increase local hosting. Data-residency expectations and latency needs are driving the shift.\n\nOperators said reliable power is still the hardest part of the business case. Those with captive generation and diverse fibre routes have an advantage.\n\nAnalysts expect more partnerships between telcos, cloud firms and colocation providers over the next year.',
    imageUrl: _images[4],
    upCount: 58,
    fireCount: 31,
    downCount: 7,
    importance: 2,
  ),
  Story(
    id: 's11',
    rank: 11,
    category: NewsCategory.people,
    publishedAt: _hoursAgo(20),
    headline: 'SEC urges retail investors to verify platforms before sending funds',
    summary: const [
      'The regulator repeated a warning after a rise in cloned investment pages on social media.',
      'Investors were asked to confirm licences on the SEC portal before paying anyone.',
    ],
    body:
        'The Securities and Exchange Commission urged retail investors to verify platforms before transferring money. Officials said cloned websites and chat-based schemes continue to target first-time investors.\n\nThe commission asked the public to check registration status and to report suspicious offers. It also reminded fund managers to keep client communication on official channels.',
    imageUrl: _images[2],
    upCount: 44,
    fireCount: 19,
    downCount: 3,
    importance: 2,
  ),
  Story(
    id: 's12',
    rank: 12,
    category: NewsCategory.companies,
    publishedAt: _hoursAgo(22),
    headline: 'Flour mills flag wheat costs as bakers adjust loaf sizes again',
    summary: const [
      'Millers said input costs remain high even after the naira steadied.',
      'Bakers are using smaller loaf sizes to protect margins without a fresh price jump.',
    ],
    body:
        'Flour millers said wheat and energy costs are still elevated. Some bakers responded by adjusting loaf sizes rather than posting another sharp price increase.\n\nConsumers in major cities said bread remains one of the most visible household costs. Industry groups want clearer FX access for imported wheat.',
    imageUrl: _images[1],
    upCount: 39,
    fireCount: 17,
    downCount: 12,
    importance: 2,
    ticker: 'FLOURMILL',
    tickerChange: -0.82,
  ),
];

const mockBanner = BreakingBanner(
  text: 'NGX halts trading after system outage',
  storyId: 's4',
);
