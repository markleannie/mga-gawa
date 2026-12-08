import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/category_chip.dart';
import '../../../shared/widgets/search_bar.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/story_card.dart';
import '../../../shared/widgets/story_cover.dart';
import '../../../shared/widgets/content_frame.dart';
import '../../stories/models/story.dart';
import '../providers/home_provider.dart';

Future<void> _openStory(BuildContext context, int storyId) async {
  await context.push<void>('/story/$storyId');
  if (context.mounted) await context.read<HomeProvider>().load();
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<HomeProvider>();
      if (!provider.isLoading) provider.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final darkMode = context.watch<ThemeProvider>().isDarkMode;

    return Scaffold(
      body: ContentFrame(
          child: SafeArea(
        child: RefreshIndicator(
          onRefresh: provider.load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Greeting(darkMode: darkMode)),
              SliverToBoxAdapter(
                child: SearchBarWidget(
                  hintText: 'Maghanap ng kuwento...',
                  onTap: () => context.go('/discover'),
                ),
              ),
              if (provider.errorMessage != null)
                SliverToBoxAdapter(
                  child: _ErrorNotice(
                    message: provider.errorMessage!,
                    onRetry: provider.load,
                  ),
                ),
              if (provider.isLoading && provider.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(),
                )
              else ...[
                if (provider.hasStartedReading) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Magpatuloy'),
                  ),
                  SliverToBoxAdapter(
                    child: _ContinueReadingList(
                      entries: provider.continueReading,
                    ),
                  ),
                ],
                if (provider.spotlight != null) ...[
                  SliverToBoxAdapter(
                    child: SectionHeader(
                      title: 'Piling kuwento',
                      actionLabel: 'Lahat',
                      onAction: () => context.go('/discover'),
                    ),
                  ),
                  SliverToBoxAdapter(
                      child: _SpotlightCard(story: provider.spotlight!)),
                ],
                if (provider.categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Pumili ng kategorya'),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final category in provider.categories)
                                  CategoryChip(
                                    label: category.name,
                                    onTap: () => context.go(
                                      '/discover?category=${category.slug}',
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ]),
                  ),
                if (provider.moreToRead.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Iba pang babasahin'),
                  ),
                  _StoryRail(stories: provider.moreToRead),
                ],
                if (provider.hasCompleted) ...[
                  const SliverToBoxAdapter(
                    child: SectionHeader(title: 'Tapos Na'),
                  ),
                  SliverToBoxAdapter(
                    child: _CompletedList(entries: provider.completedStories),
                  ),
                ],
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      )),
    );
  }
}

class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.story});
  final Story story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(story.title,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('${story.difficulty} • ${story.estimatedReadingMinutes} minuto',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text('Buksan ang kuwento',
                  style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary)),
              Icon(Icons.arrow_forward_rounded,
                  color: theme.colorScheme.primary),
            ]),
      ]),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openStory(context, story.id),
          child: LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth >= 560) {
              return Row(children: [
                SizedBox(
                    width: 180,
                    height: 240,
                    child:
                        StoryCover(assetPath: story.coverAsset, iconSize: 64)),
                Expanded(child: details),
              ]);
            }
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                      aspectRatio: 16 / 9,
                      child: StoryCover(
                          assetPath: story.coverAsset, iconSize: 64)),
                  details,
                ]);
          }),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.darkMode});

  final bool darkMode;

  String get _timeGreeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Magandang umaga';
    if (hour < 18) return 'Magandang hapon';
    return 'Magandang gabi';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _timeGreeting,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: darkMode
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Anong kuwento ang babasahin mo ngayon?',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const _ReadingStreakChip(),
            ],
          ),
        ],
      ),
    );
  }
}

/// Reads real totals from the library rather than a hardcoded number.
class _ReadingStreakChip extends StatelessWidget {
  const _ReadingStreakChip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completed =
        context.select<HomeProvider, int>((p) => p.completedCount);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 6),
          Text(
            '$completed tapos',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingList extends StatelessWidget {
  const _ContinueReadingList({required this.entries});

  final List<StoryWithProgress> entries;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Fits a two-line title, byline, metadata row and the progress bar plus
      // its label inside the card padding.
      height: StoryCard.horizontalRailHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return StoryCard(
            story: entry.story,
            variant: StoryCardVariant.horizontal,
            width: 264,
            showProgress: true,
            progress: entry.fraction,
            progressLabel: 'Pahina ${entry.currentPage} ng ${entry.totalPages}',
            onTap: () => _openStory(context, entry.story.id),
          );
        },
      ),
    );
  }
}

class _StoryRail extends StatelessWidget {
  const _StoryRail({required this.stories});

  final List<Story> stories;

  @override
  Widget build(BuildContext context) {
    if (stories.isEmpty) return const SliverToBoxAdapter(child: SizedBox());
    return SliverToBoxAdapter(
      child: SizedBox(
        // 140 wide cover at 3:4 plus two title lines and the category label.
        height: StoryCard.verticalRailHeight(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: stories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final story = stories[index];
            return StoryCard(
              story: story,
              variant: StoryCardVariant.vertical,
              onTap: () => _openStory(context, story.id),
            );
          },
        ),
      ),
    );
  }
}

class _CompletedList extends StatelessWidget {
  const _CompletedList({required this.entries});

  final List<StoryWithProgress> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              tileColor: theme.colorScheme.surfaceContainerHighest,
              leading: const Icon(Icons.check_circle_rounded, size: 20),
              title: Text(
                entry.story.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle:
                  Text('Tapos na • ${entry.story.estimatedReadingMinutes} min'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openStory(context, entry.story.id),
            ),
          ),
      ],
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Subukan')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: 64,
            color: theme.colorScheme.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Wala pang kuwento',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ang mga kuwento ay lalabas dito kapag na-load na ang nilibrary.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
