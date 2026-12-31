import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/category_picker_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/forum/presentation/forum_composer_screen.dart';
import '../features/forum/presentation/forum_guidelines_screen.dart';
import '../features/forum/presentation/forum_home_screen.dart';
import '../features/forum/presentation/forum_profile_screen.dart';
import '../features/forum/presentation/forum_thread_screen.dart';
import '../features/news/presentation/all_news_screen.dart';
import '../features/news/presentation/article_screen.dart';
import '../features/news/presentation/news_home_screen.dart';
import '../features/news/presentation/news_search_screen.dart';
import '../features/news/presentation/saved_stories_screen.dart';
import '../features/podcasts/presentation/player_screen.dart';
import '../features/podcasts/presentation/podcasts_home_screen.dart';
import '../features/podcasts/presentation/show_screen.dart';
import '../features/settings/presentation/display_settings_screen.dart';
import '../features/settings/presentation/notifications_settings_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/videos/presentation/videos_feed_screen.dart';
import 'providers.dart';

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final refresh = _RouterRefresh();
  ref.listen(authProvider, (previous, next) {
    if (previous?.onboardingComplete != next.onboardingComplete) {
      refresh.ping();
    }
  });
  ref.onDispose(refresh.dispose);

  final onboardingComplete = ref.read(authProvider).onboardingComplete;

  return GoRouter(
    navigatorKey: ChuckerFlutter.navigatorKey,
    refreshListenable: refresh,
    initialLocation: onboardingComplete ? '/news' : '/welcome',
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loggingIn = state.matchedLocation == '/welcome' ||
          state.matchedLocation == '/auth' ||
          state.matchedLocation.startsWith('/categories');
      if (!auth.onboardingComplete && !loggingIn) {
        return '/welcome';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/auth',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => SignInScreen(
          reason: state.uri.queryParameters['reason'],
        ),
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => CategoryPickerScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/news',
                builder: (context, state) => const NewsHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'all',
                    builder: (context, state) => const AllNewsScreen(),
                  ),
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const NewsSearchScreen(),
                  ),
                  GoRoute(
                    path: 'story/:id',
                    builder: (context, state) => ArticleScreen(
                      storyId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/videos',
                builder: (context, state) => const VideosFeedScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => VideosFeedScreen(
                      initialVideoId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/podcasts',
                builder: (context, state) => const PodcastsHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'show/:id',
                    builder: (context, state) => ShowScreen(
                      showId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'episode/:id',
                    builder: (context, state) => PlayerScreen(
                      episodeId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/forum',
                builder: (context, state) => const ForumHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'post/:id',
                    builder: (context, state) => ForumThreadScreen(
                      postId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'compose',
                    builder: (context, state) => ForumComposerScreen(
                      quotedPostId: state.uri.queryParameters['quote'],
                      storyId: state.uri.queryParameters['story'],
                    ),
                  ),
                  GoRoute(
                    path: 'user/:id',
                    builder: (context, state) => ForumProfileScreen(
                      userId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'guidelines',
                    builder: (context, state) => ForumGuidelinesScreen(
                      requireAccept:
                          state.uri.queryParameters['first'] == '1',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'display',
            parentNavigatorKey: ChuckerFlutter.navigatorKey,
            builder: (context, state) => const DisplaySettingsScreen(),
          ),
          GoRoute(
            path: 'notifications',
            parentNavigatorKey: ChuckerFlutter.navigatorKey,
            builder: (context, state) => const NotificationsSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/saved',
        parentNavigatorKey: ChuckerFlutter.navigatorKey,
        builder: (context, state) => const SavedStoriesScreen(),
      ),
    ],
  );
});
