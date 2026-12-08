import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/story_cover.dart';
import '../../progress/providers/progress_provider.dart';
import '../../stories/models/story.dart';
import '../../stories/providers/story_provider.dart';

class StoryDetailScreen extends StatefulWidget {
  const StoryDetailScreen({super.key, required this.storyId});

  final int storyId;

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  ReadingProgress? progress;
  String? _loadError;

  Future<void> _toggleBookmark() async {
    try {
      await context.read<ProgressProvider>().toggleBookmark(widget.storyId);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Hindi na-save ang bookmark. Subukan muli.'),
        ));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  /// Resume position and bookmark state both come from SQLite, so this screen
  /// agrees with what the Library tab shows.
  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final progressProvider = context.read<ProgressProvider>();
      await progressProvider.loadBookmarks();
      final stored = await progressProvider.progressForStory(widget.storyId);
      if (!mounted) return;
      setState(() => progress = stored);
      await context.read<StoryProvider>().loadStory(widget.storyId);
    } catch (_) {
      if (mounted) {
        setState(() => _loadError = 'Hindi ma-load ang kuwento. Subukan muli.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final storyProvider = context.watch<StoryProvider>();
    final selected = storyProvider.selectedStory;
    final story = selected?.id == widget.storyId ? selected : null;
    final progressProvider = context.watch<ProgressProvider>();

    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: _Message(
            title: 'May problema',
            body: _loadError!,
            actionLabel: 'Subukan muli',
            onAction: _load),
      );
    }

    if (storyProvider.errorMessage != null && story == null) {
      return Scaffold(
        appBar: AppBar(),
        body: _Message(
          title: 'Hindi mahanap ang kuwento',
          body: storyProvider.errorMessage!,
          actionLabel: 'Bumalik sa library',
          onAction: () => context.go('/library'),
        ),
      );
    }

    if (storyProvider.isLoading || story == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final hasStarted = progress != null && !progress!.isCompleted;
    final isBookmarked = progressProvider.isBookmarked(story.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(story.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Alisin ang bookmark' : 'I-bookmark',
            onPressed: progressProvider.isBookmarkSaving(story.id)
                ? null
                : _toggleBookmark,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: StoryCover(
                  assetPath: story.coverAsset,
                  iconSize: 64,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              story.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              story.description,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pill(
                  icon: Icons.person_outline_rounded,
                  label: 'ni ${story.author}',
                ),
                _Pill(
                  icon: Icons.category_outlined,
                  label: story.category,
                ),
                _Pill(
                  icon: Icons.cake_outlined,
                  label: '${story.minAge}–${story.maxAge} taon',
                ),
                _Pill(
                  icon: Icons.schedule_rounded,
                  label: '${story.estimatedReadingMinutes} min',
                ),
                _Pill(
                  icon: Icons.signal_cellular_alt_rounded,
                  label: story.difficulty,
                ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 18),
              _ProgressSummary(progress: progress!, story: story),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: story.pages.isEmpty
                    ? null
                    : () async {
                        await context.push<void>('/reader/${story.id}');
                        if (mounted) await _load();
                      },
                icon: Icon(
                  hasStarted
                      ? Icons.play_arrow_rounded
                      : Icons.auto_stories_rounded,
                ),
                label: Text(
                  story.pages.isEmpty
                      ? 'Wala pang pahina'
                      : hasStarted
                          ? 'Ipagpatuloy ang pagbasa'
                          : 'Basa ang kuwento',
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${story.pages.length} pahina • Lahat ay naka-save sa device',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (story.vocabularyWords.isNotEmpty) ...[
              const SizedBox(height: 28),
              const _SectionTitle(
                title: 'Mga salitang matututo',
                icon: Icons.menu_book_rounded,
              ),
              const SizedBox(height: 12),
              for (final word in story.vocabularyWords)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _VocabularyTile(word: word),
                ),
            ],
            if (storyProvider.quiz.isNotEmpty) ...[
              const SizedBox(height: 28),
              const _SectionTitle(
                title: 'Pag-unawa sa kuwento',
                icon: Icons.quiz_outlined,
              ),
              const SizedBox(height: 8),
              for (final entry in storyProvider.quiz.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          '${entry.$1 + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      title: Text(entry.$2.prompt),
                      subtitle: Text(
                        '${entry.$2.options.length} pagpipilian',
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Sagotin ang mga tanong pagkatapos mong basahin ang lahat ng pahina.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.progress, required this.story});

  final ReadingProgress progress;
  final Story story;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (progress.isCompleted) {
      return Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Tapos nang basahin',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    final fraction = progress.percentage.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Nakaunang: pahina ${progress.currentPage} ng ${progress.totalPages}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${(fraction * 100).toInt()}%',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: fraction,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ],
    );
  }
}

class _VocabularyTile extends StatelessWidget {
  const _VocabularyTile({required this.word});

  final VocabularyWord word;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            word.word,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (word.definition.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(word.definition, style: theme.textTheme.bodyMedium),
          ],
          if (word.exampleSentence.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              word.exampleSentence,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
