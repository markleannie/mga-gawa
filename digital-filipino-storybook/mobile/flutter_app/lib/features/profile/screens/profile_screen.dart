import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/achievements/achievement_service.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/content_frame.dart';
import '../../../shared/widgets/badge_icon.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ProfileProvider>();
      // Evaluate before reading so badges earned by the last action show up.
      if (!provider.isLoading) provider.load(evaluate: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<ProfileProvider>();
    final stats = provider.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aking pag-unlad'),
        centerTitle: true,
      ),
      body: ContentFrame(
          maxWidth: 720,
          child: RefreshIndicator(
            onRefresh: () => provider.load(evaluate: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 44,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Mambabasa ng Kuwentong Filipino',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Lahat ng datos ay nakatago sa device na ito.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (provider.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(children: [
                      Text(
                        provider.errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      TextButton(
                        onPressed: () => provider.load(evaluate: true),
                        child: const Text('Subukan muli'),
                      )
                    ]),
                  ),
                Text(
                  'Aking Pagbasa',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        _StatItem(
                          value: '${stats.completedStories}',
                          label: 'Tapos',
                          icon: Icons.check_circle_rounded,
                        ),
                        _StatItem(
                          value: '${stats.inProgressStories}',
                          label: 'Binabasa',
                          icon: Icons.menu_book_rounded,
                        ),
                        _StatItem(
                          value: '${stats.totalReadingMinutes}',
                          label: 'Minuto',
                          icon: Icons.schedule_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        _StatItem(
                          value: stats.quizAttempts == 0
                              ? '—'
                              : '${stats.averageQuizPercent}%',
                          label: 'Karaniwang iskor',
                          icon: Icons.quiz_outlined,
                        ),
                        _StatItem(
                          value: stats.quizAttempts == 0
                              ? '—'
                              : '${stats.bestQuizPercent}%',
                          label: 'Pinakamataas',
                          icon: Icons.emoji_events_outlined,
                        ),
                        _StatItem(
                          value: '${stats.quizAttempts}',
                          label: 'Mga pagsubok',
                          icon: Icons.task_alt_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Mga badge',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${provider.unlockedCount}/${provider.achievements.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.achievements.isEmpty)
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Wala pang badge. Basahin ang iyong unang kuwento!',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                else ...[
                  for (final achievement in provider.achievements)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AchievementTile(
                        achievement: achievement,
                        completedStories: stats.completedStories,
                        quizAttempts: stats.quizAttempts,
                      ),
                    ),
                  if (provider.nextGoal != null) ...[
                    const SizedBox(height: 6),
                    _NextGoalCard(goal: provider.nextGoal!),
                  ],
                ],
                const SizedBox(height: 24),
                Text(
                  'Mga Setting',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.collections_bookmark_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text('Aking Koleksyon'),
                    subtitle: const Text('Ayusin ang mga paboritong kuwento'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go('/library'),
                  ),
                ),
                const SizedBox(height: 10),
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side:
                            BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                      child: SwitchListTile(
                        secondary: Icon(
                          themeProvider.isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: const Text('Madilim na tema'),
                        subtitle: Text(
                          themeProvider.isDarkMode ? 'Naka-on' : 'Naka-off',
                        ),
                        value: themeProvider.isDarkMode,
                        onChanged: themeProvider.setDarkMode,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'KuwentoSprout • bersyon 1.0.0 • lubos na naka-offline',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.achievement,
    required this.completedStories,
    required this.quizAttempts,
  });

  final AchievementSummary achievement;
  final int completedStories;
  final int quizAttempts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction =
        achievement.progressFor(completedStories, quizAttempts: quizAttempts);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: achievement.isUnlocked
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(
              opacity: achievement.isUnlocked ? 1 : 0.35,
              child: BadgeIcon(code: achievement.code),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          achievement.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        achievement.isUnlocked
                            ? Icons.verified_rounded
                            : Icons.lock_outline_rounded,
                        size: 18,
                        color: achievement.isUnlocked
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!achievement.isUnlocked) ...[
                    const SizedBox(height: 6),
                    Text(
                        '${achievement.currentFor(completedStories, quizAttempts: quizAttempts).clamp(0, achievement.target)}/${achievement.target} ${achievement.code == 'pambasa' ? 'pagsubok sa quiz' : 'kuwento'}',
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextGoalCard extends StatelessWidget {
  const _NextGoalCard({required this.goal});

  final AchievementSummary goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.flag_rounded,
            color: theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Susunod: ${goal.name} (${goal.threshold})',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
