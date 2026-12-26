import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metrics/app/app.dart';
import 'package:metrics/app/providers.dart';
import 'package:metrics/app/theme.dart';
import 'package:metrics/core/storage/app_prefs.dart';
import 'package:metrics/core/tokens/metrics_colors.dart';
import 'package:metrics/core/tokens/metrics_typography.dart';
import 'package:metrics/core/widgets/metrics_breaking_banner.dart';
import 'package:metrics/features/news/data/mock_news_data.dart';
import 'package:metrics/features/news/presentation/story_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppPrefs> _prefs([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return AppPrefs(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('welcome screen offers guest and sign-in paths', (tester) async {
    final prefs = await _prefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MetricsApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('METRICS'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.text('Sign in or create account'), findsOneWidget);
  });

  testWidgets('guest can open the Top 10 news feed', (tester) async {
    final prefs = await _prefs({'onboarding_complete': true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MetricsApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('News'), findsWidgets);
    expect(find.text('Today’s Top 10'), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);
    expect(find.text('Podcasts'), findsOneWidget);
    expect(find.text('Forum'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('See all news'), 400);
    expect(find.text('See all news'), findsOneWidget);
  });

  testWidgets('story card shows rank, headline and read more', (tester) async {
    final story = mockStories.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildMetricsTheme(brightness: Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StoryCard(
              story: story,
              saved: false,
              liked: false,
              onSave: () {},
              onLike: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);
    expect(find.text(story.headline), findsOneWidget);
    expect(find.text('Read more'), findsOneWidget);
    expect(find.text('DANGCEM'), findsOneWidget);
    expect(find.byTooltip('Like'), findsOneWidget);
    expect(find.byTooltip('Save story'), findsOneWidget);
    expect(find.byTooltip('Share'), findsOneWidget);
  });

  testWidgets('videos tab shows the NMTV feed', (tester) async {
    final prefs = await _prefs({'onboarding_complete': true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MetricsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Videos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('NMTV'), findsOneWidget);
    expect(find.text('MPC hold: what 27.5% means for borrowers'), findsOneWidget);
    expect(find.text('Read the story'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 9));
  });

  testWidgets('forum tab shows the For you feed', (tester) async {
    final prefs = await _prefs({'onboarding_complete': true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MetricsApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forum'));
    await tester.pumpAndSettle();

    expect(find.text('Market conversation'), findsOneWidget);
    expect(find.text('For you'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    expect(
      find.textContaining('MPC hold at 27.5%'),
      findsOneWidget,
    );
  });

  testWidgets('breaking banner shows the label and dismisses', (tester) async {
    var dismissed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildMetricsTheme(brightness: Brightness.light),
        home: Scaffold(
          body: MetricsBreakingBanner(
            message: 'NGX halts trading after system outage',
            onDismiss: () => dismissed = true,
          ),
        ),
      ),
    );

    expect(find.text('BREAKING'), findsOneWidget);
    expect(find.text('NGX halts trading after system outage'), findsOneWidget);
    await tester.tap(find.byTooltip('Dismiss'));
    expect(dismissed, isTrue);
  });

  test('light and dark themes expose METRICS color tokens', () {
    final light = buildMetricsTheme(brightness: Brightness.light);
    final dark = buildMetricsTheme(brightness: Brightness.dark);

    expect(light.extension<MetricsColors>()?.bgBrand, MetricsColors.light.bgBrand);
    expect(dark.extension<MetricsColors>()?.bgCanvas, MetricsColors.dark.bgCanvas);
    expect(light.textTheme.displayLarge?.fontFamily, 'Inter');
    expect(light.textTheme.bodyMedium?.fontFamily, 'Inter');
    expect(dark.textTheme.titleMedium?.fontFamily, 'Inter');
    expect(light.extension<MetricsTypeStyles>()?.pageTitle.fontFamily, 'Inter');
    expect(
      light.extension<MetricsTypeStyles>()?.articleBody.fontFamily,
      'SourceSerif4',
    );
  });
}
