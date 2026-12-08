import 'package:flutter/material.dart';
import '../../features/stories/models/story.dart';
import 'story_cover.dart';

enum StoryCardVariant { vertical, horizontal, compact }

class StoryCard extends StatelessWidget {
  // Rails need a finite height, but their text must still follow accessibility
  // scaling. Measure the same styles used by their cards instead of fixing a
  // height that only fits the default text size.
  static double _textHeight(BuildContext context, TextStyle? style, int lines) {
    final painter = TextPainter(
      text: TextSpan(text: List.filled(lines, 'Ag').join('\n'), style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  static double verticalRailHeight(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return (140 * 4 / 3 +
            18 +
            _textHeight(context, text.labelLarge, 2) +
            _textHeight(context, text.bodySmall, 2))
        .clamp(256.0, double.infinity);
  }

  static double horizontalRailHeight(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return (64 +
            _textHeight(context, text.titleMedium, 2) +
            _textHeight(context, text.bodySmall, 4))
        .clamp(192.0, double.infinity);
  }

  const StoryCard({
    super.key,
    required this.story,
    this.variant = StoryCardVariant.vertical,
    this.onTap,
    this.showProgress = false,
    this.progress = 0.0,
    this.showBookmark = false,
    this.onBookmark,
    this.width,
    this.progressLabel,
  });

  final Story story;
  final StoryCardVariant variant;
  final VoidCallback? onTap;
  final bool showProgress;
  final double progress;
  final bool showBookmark;
  final VoidCallback? onBookmark;

  /// Fixed width for horizontal cards placed inside a horizontal rail, where
  /// the card cannot derive a width from its parent.
  final double? width;

  /// Optional override for the text under the progress bar.
  final String? progressLabel;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case StoryCardVariant.vertical:
        return _VerticalCard(
          story: story,
          onTap: onTap,
          showBookmark: showBookmark,
          onBookmark: onBookmark,
        );
      case StoryCardVariant.horizontal:
        return _HorizontalCard(
          story: story,
          onTap: onTap,
          showProgress: showProgress,
          progress: progress,
          progressLabel: progressLabel,
          showBookmark: showBookmark,
          onBookmark: onBookmark,
          width: width,
        );
      case StoryCardVariant.compact:
        return _CompactCard(
          story: story,
          onTap: onTap,
        );
    }
  }
}

class _VerticalCard extends StatelessWidget {
  const _VerticalCard({
    required this.story,
    this.onTap,
    this.showBookmark = false,
    this.onBookmark,
  });

  final Story story;
  final VoidCallback? onTap;
  final bool showBookmark;
  final VoidCallback? onBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 140,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: Stack(fit: StackFit.expand, children: [
                  StoryCover(assetPath: story.coverAsset, iconSize: 40),
                  if (showBookmark)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        tooltip: 'Alisin ang bookmark',
                        onPressed: onBookmark,
                        style: IconButton.styleFrom(
                            backgroundColor:
                                theme.colorScheme.surface.withOpacity(.92)),
                        icon: const Icon(Icons.bookmark_rounded),
                      ),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              story.title,
              style: theme.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${story.difficulty} • ${story.estimatedReadingMinutes} min',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalCard extends StatelessWidget {
  const _HorizontalCard({
    required this.story,
    this.onTap,
    this.showProgress = false,
    this.progress = 0.0,
    this.progressLabel,
    this.showBookmark = false,
    this.onBookmark,
    this.width,
  });

  final Story story;
  final VoidCallback? onTap;
  final bool showProgress;
  final double progress;
  final String? progressLabel;
  final bool showBookmark;
  final VoidCallback? onBookmark;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 70,
                  height: 100,
                  child: StoryCover(
                    assetPath: story.coverAsset,
                    iconSize: 28,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${story.author.isNotEmpty ? 'ni ${story.author}' : 'Kuwento Filipino'} • ${story.category}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${story.estimatedReadingMinutes} min • ${story.difficulty}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (showProgress) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progressLabel ??
                            '${(progress * 100).toInt()}% tapos na',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showBookmark)
                IconButton(
                  tooltip: 'Alisin ang bookmark',
                  onPressed: onBookmark,
                  icon: const Icon(Icons.bookmark_border_rounded),
                ),
            ],
          ),
        ),
      ),
    );

    // A rail gives its children unbounded width, so a fixed width is required
    // for the internal Expanded to lay out.
    return width == null ? card : SizedBox(width: width, child: card);
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({
    required this.story,
    this.onTap,
  });

  final Story story;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 50,
                height: 70,
                child: StoryCover(
                  assetPath: story.coverAsset,
                  iconSize: 40,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.title,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${story.estimatedReadingMinutes} min • ${story.difficulty}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
