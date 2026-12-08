import 'package:flutter/material.dart';

/// Renders a bundled story cover, or a designed placeholder when the story
/// has no artwork.
///
/// Covers are local assets only. There is no network image path here by
/// design, so a cover can never depend on connectivity.
class StoryCover extends StatelessWidget {
  const StoryCover({
    super.key,
    required this.assetPath,
    this.iconSize = 40,
    this.fit = BoxFit.cover,
  });

  /// Bundled asset path such as `assets/stories/story_001/cover.webp`.
  final String? assetPath;
  final double iconSize;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null || path.isEmpty) {
      return StoryCoverPlaceholder(iconSize: iconSize);
    }

    return LayoutBuilder(builder: (context, constraints) {
      final ratio = MediaQuery.devicePixelRatioOf(context);
      final width = constraints.maxWidth;
      // Decode covers for their display size rather than at full resolution.
      // A width-only target preserves the illustration's aspect ratio.
      final decodeWidth = width.isFinite && width > 0
          ? (width * ratio).ceil().clamp(1, 1086)
          : null;
      return Image.asset(
        path,
        cacheWidth: decodeWidth,
        fit: fit,
        excludeFromSemantics: true,
        frameBuilder: (_, child, frame, __) =>
            frame == null ? StoryCoverPlaceholder(iconSize: iconSize) : child,
        errorBuilder: (_, __, ___) => StoryCoverPlaceholder(iconSize: iconSize),
      );
    });
  }
}

/// Illustration fallback used for covers and reader pages without artwork.
class StoryCoverPlaceholder extends StatelessWidget {
  const StoryCoverPlaceholder({
    super.key,
    this.iconSize = 40,
    this.gradientColors,
  });

  final double iconSize;

  /// Optional gradient so a story can stay visually distinct without artwork.
  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = gradientColors ??
        <Color>[scheme.primaryContainer, scheme.secondaryContainer];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        Icons.auto_stories_rounded,
        size: iconSize,
        color: scheme.onPrimaryContainer.withOpacity(0.7),
      ),
    );
  }
}
