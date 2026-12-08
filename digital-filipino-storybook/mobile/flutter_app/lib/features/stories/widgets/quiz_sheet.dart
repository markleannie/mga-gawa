import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/achievements/achievement_service.dart';
import '../../../shared/widgets/badge_icon.dart';
import '../../progress/providers/progress_provider.dart';
import '../models/story.dart';

/// Read-aloud-free comprehension quiz shown after a story is finished.
///
/// Answers are graded locally and the attempt is stored in SQLite, so scores
/// and achievements survive restarts.
class QuizSheet extends StatefulWidget {
  const QuizSheet({super.key, required this.storyId, required this.questions});

  final int storyId;
  final List<QuizQuestion> questions;

  static Future<void> show(
    BuildContext context, {
    required int storyId,
    required List<QuizQuestion> questions,
  }) {
    if (questions.isEmpty) return Future<void>.value();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => QuizSheet(storyId: storyId, questions: questions),
    );
  }

  @override
  State<QuizSheet> createState() => _QuizSheetState();
}

class _QuizSheetState extends State<QuizSheet> {
  final Map<int, int> _answers = {};
  bool _submitted = false;
  bool _isSaving = false;
  String? _saveError;

  int get _score =>
      widget.questions.where((q) => _answers[q.id] == q.correctIndex).length;

  bool get _isPerfect => _score == widget.questions.length;

  Future<void> _submit() async {
    if (_submitted || _isSaving) return;
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    final progress = context.read<ProgressProvider>();
    final achievementService = context.read<AchievementService>();
    try {
      await progress.recordQuizAttempt(
        storyId: widget.storyId,
        score: _score,
        totalQuestions: widget.questions.length,
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = 'Hindi na-save ang mga sagot. Subukan muli.';
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _submitted = true;
      _isSaving = false;
    });
    // The attempt is already durable. Badge failures must never resubmit it.
    List<AchievementSummary> achievements;
    try {
      achievements = await achievementService.evaluate();
    } catch (_) {
      if (mounted) {
        setState(() => _saveError =
            'Na-save ang mga sagot. Makikita ang mga badge kapag muling binuksan ang iyong profile.');
      }
      return;
    }
    if (!mounted || achievements.isEmpty) return;

    // Only celebrate what this attempt actually unlocked.
    for (final achievement in achievements) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: BadgeIcon(code: achievement.code, size: 40),
          title: const Text('Bagong badge!'),
          content: Text(
            '${achievement.name}\n\n${achievement.description}',
            textAlign: TextAlign.center,
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Salamat!'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _submitted ? 'Resulta' : 'Pag-unawa sa kuwento',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _submitted
                    ? '$_score/${widget.questions.length} ang tamang sagot.'
                    : 'Piliin ang pinakawastong sagot sa bawat tanong.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              for (final entry in widget.questions.indexed)
                _QuestionCard(
                  position: entry.$1,
                  question: entry.$2,
                  selectedIndex: _answers[entry.$2.id],
                  submitted: _submitted,
                  onSelected: (index) {
                    if (!_isSaving) {
                      setState(() => _answers[entry.$2.id] = index);
                    }
                  },
                ),
              const SizedBox(height: 20),
              if (_saveError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(liveRegion: true, child: Text(_saveError!)),
                ),
              if (!_submitted)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                        !_isSaving && _answers.length == widget.questions.length
                            ? _submit
                            : null,
                    child: Text(_isSaving
                        ? 'Sine-save ang mga sagot…'
                        : 'Ipasa ang sagot'),
                  ),
                )
              else
                Column(
                  children: [
                    if (_isPerfect)
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Icon(
                            Icons.emoji_events_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const Text(
                            'Perpekto ang iyong sagot!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Tapos na'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.position,
    required this.question,
    required this.selectedIndex,
    required this.submitted,
    required this.onSelected,
  });

  final int position;
  final QuizQuestion question;
  final int? selectedIndex;
  final bool submitted;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${position + 1}. ${question.prompt}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final entry in question.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _OptionTile(
                label: entry.$2,
                isSelected: selectedIndex == entry.$1,
                isCorrect: submitted && entry.$1 == question.correctIndex,
                isWrong: submitted &&
                    selectedIndex == entry.$1 &&
                    entry.$1 != question.correctIndex,
                onTap: submitted ? null : () => onSelected(entry.$1),
              ),
            ),
          if (submitted && question.explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              question.explanation,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color background = theme.colorScheme.surfaceContainerHighest;
    IconData? trailingIcon;

    if (isCorrect) {
      background = theme.colorScheme.primaryContainer;
      trailingIcon = Icons.check_circle_rounded;
    } else if (isWrong) {
      background = theme.colorScheme.errorContainer;
      trailingIcon = Icons.cancel_rounded;
    } else if (isSelected) {
      background = theme.colorScheme.secondaryContainer;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label)),
              if (trailingIcon != null)
                Icon(
                  trailingIcon,
                  size: 18,
                  color: isWrong
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onPrimaryContainer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reads the quiz questions already loaded by [StoryProvider] and opens the
/// sheet. Kept out of the sheet so screens do not depend on provider state
/// after it is disposed.
Future<void> openQuiz(
  BuildContext context, {
  required int storyId,
  required List<QuizQuestion> questions,
}) =>
    QuizSheet.show(context, storyId: storyId, questions: questions);
