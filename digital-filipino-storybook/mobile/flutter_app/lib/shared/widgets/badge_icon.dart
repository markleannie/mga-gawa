import 'package:flutter/material.dart';

/// Bundled icons render consistently even when an OS lacks an emoji glyph.
/// Adjacent badge names provide the accessible label.
class BadgeIcon extends StatelessWidget {
  const BadgeIcon({super.key, required this.code, this.size = 30});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Icon(
            switch (code) {
              'unang_kuwento' => Icons.menu_book_rounded,
              'tatlong_kuwento' => Icons.auto_stories_rounded,
              'limang_kuwento' => Icons.workspace_premium_rounded,
              'eksplorer' => Icons.explore_rounded,
              'pambasa' => Icons.quiz_rounded,
              _ => Icons.emoji_events_rounded,
            },
            size: size,
            color: Theme.of(context).colorScheme.primary),
      );
}
