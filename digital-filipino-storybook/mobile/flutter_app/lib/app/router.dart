import 'package:go_router/go_router.dart';

import '../features/discover/screens/discover_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/library/screens/library_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/stories/screens/reader_screen.dart';
import '../features/stories/screens/story_detail_screen.dart';
import 'main_shell.dart';

/// App routes.
///
/// The four tab destinations live in a shell so the bottom navigation bar
/// persists across them. Reader and story detail are full-screen routes with
/// their own app bar.
final appRouter = createAppRouter();

GoRouter createAppRouter({String initialLocation = '/'}) => GoRouter(
      initialLocation: initialLocation,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/',
                  name: 'home',
                  builder: (context, state) => const HomeScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/discover',
                  name: 'discover',
                  builder: (context, state) => DiscoverScreen(
                      initialCategorySlug:
                          state.uri.queryParameters['category'])),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/library',
                  name: 'library',
                  builder: (context, state) => const LibraryScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/profile',
                  name: 'profile',
                  builder: (context, state) => const ProfileScreen()),
            ]),
          ],
        ),
        GoRoute(
          path: '/story/:storyId',
          name: 'story-detail',
          builder: (context, state) {
            final storyId = int.tryParse(state.pathParameters['storyId'] ?? '');
            // Invalid ids render the existing missing-story state.
            return StoryDetailScreen(storyId: storyId ?? 0);
          },
        ),
        GoRoute(
          path: '/reader/:storyId',
          name: 'reader',
          builder: (context, state) {
            final storyId = int.tryParse(state.pathParameters['storyId'] ?? '');
            return ReaderScreen(storyId: storyId ?? 0);
          },
        ),
      ],
    );
