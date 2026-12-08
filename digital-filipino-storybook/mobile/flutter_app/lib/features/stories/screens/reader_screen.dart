import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/achievements/achievement_service.dart';
import '../../../core/narration/narration_service.dart';
import '../../../core/theme/reading_settings_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/story_cover.dart';
import '../../../shared/widgets/content_frame.dart';
import '../../../shared/widgets/badge_icon.dart';
import '../../progress/providers/progress_provider.dart';
import '../models/story.dart';
import '../providers/story_provider.dart';
import '../widgets/quiz_sheet.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.storyId});

  final int storyId;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen>
    with WidgetsBindingObserver {
  PageController? _pageController;

  /// Time spent on the page being read, so a page the child lingers on counts
  /// more than one they swipe past.
  final Stopwatch _pageTimer = Stopwatch();

  /// Captured in initState because dispose runs after the widget tree is gone
  /// and `context.read` is no longer safe there.
  late final ProgressProvider _progressProvider;
  late final NarrationService _narration;

  int currentPage = 0;
  int pageCount = 0;
  bool isBookmarked = false;
  bool _isFinishing = false;
  bool _ready = false;
  bool _canLeave = false;
  bool _isLeaving = false;
  bool _isCompleted = false;
  bool _isForeground = true;
  Story? _story;
  List<QuizQuestion> _quiz = const [];
  String? _loadError;
  String? _saveError;
  int _recordedSeconds = 0;
  Future<void> _pendingProgress = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _progressProvider = context.read<ProgressProvider>();
    _narration = context.read<NarrationService>();
    _isForeground = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_loadReadingState());
    });
  }

  /// Resume page, bookmark state and stored progress all come from SQLite so
  /// the reader agrees with the Library tab and Continue Reading.
  Future<void> _loadReadingState() async {
    setState(() => _loadError = null);
    try {
      final storyProvider = context.read<StoryProvider>();
      await storyProvider.loadStory(widget.storyId);
      if (!mounted) return;
      final story = storyProvider.selectedStory;
      if (story == null) return;
      final quiz = List<QuizQuestion>.of(storyProvider.quiz);
      await _progressProvider.loadBookmarks();
      final stored = await _progressProvider.progressForStory(widget.storyId);
      if (!mounted) return;
      pageCount = story.pages.length;
      // Construct the controller only after both content and progress load.
      // Clamp old progress when a content update has shortened the story.
      currentPage = pageCount == 0
          ? 0
          : ((stored?.currentPage ?? 1) - 1).clamp(0, pageCount - 1);
      _pageController = PageController(initialPage: currentPage);
      if (_isForeground) _pageTimer.start();
      setState(() {
        _story = story;
        _quiz = quiz;
        _isCompleted = stored?.isCompleted ?? false;
        isBookmarked = _progressProvider.isBookmarked(widget.storyId);
        _ready = true;
      });
      await _narration.applySettings(
        rate: context.read<ReadingSettingsProvider>().narrationRate,
      );
    } catch (_) {
      if (mounted) {
        setState(() =>
            _loadError = 'Hindi ma-load ang iyong pagbasa. Subukan muli.');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      if (_ready && !_isLeaving && !_isFinishing) _pageTimer.start();
    } else {
      _pageTimer.stop();
      _saveProgress();
      unawaited(_narration.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageTimer.stop();
    _saveProgress();
    unawaited(_narration.stop(notify: false));
    _pageController?.dispose();
    super.dispose();
  }

  void _saveProgress() {
    unawaited(_persistProgress().catchError((Object _) {
      // Explicit exit awaits and reports failures. Lifecycle/disposal saves
      // must not dispatch UI notifications after the widget has gone away.
    }));
  }

  Future<void> _persistProgress({bool markCompleted = false}) {
    if (!_ready || pageCount == 0) return _pendingProgress;
    final page = currentPage + 1;
    final elapsed = _pageTimer.elapsed.inSeconds;
    final totalPages = pageCount;
    final save = _pendingProgress.then((_) async {
      await _progressProvider.saveProgress(
        storyId: widget.storyId,
        page: page,
        totalPages: totalPages,
        secondsRead: elapsed - _recordedSeconds,
        completion: (page / totalPages).clamp(0.0, 1.0),
        notify: false,
        markCompleted: markCompleted,
      );
      // Advance the time ledger only after storage succeeds, so a retry
      // retains time from a failed write and repeated saves cannot count it twice.
      _recordedSeconds = elapsed;
    });
    _pendingProgress = save.catchError((Object _) {});
    return save;
  }

  Future<void> _leaveReader() async {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    _pageTimer.stop();
    try {
      await _persistProgress();
      await _narration.stop();
      if (!mounted) return;
      setState(() => _canLeave = true);
      // Let PopScope rebuild before requesting the pop.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/library');
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLeaving = false);
      if (_isForeground) _pageTimer.start();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Hindi na-save ang pagbasa. Subukan muli bago bumalik.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReadingSettingsProvider>();
    final narration = context.watch<NarrationService>();
    final storyProvider = context.watch<StoryProvider>();
    final story = _story;

    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
            child: TextButton(
          onPressed: _loadReadingState,
          child: Text(_loadError!),
        )),
      );
    }

    if (storyProvider.errorMessage != null && story == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              storyProvider.errorMessage!,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (!_ready || story == null || story.id != widget.storyId) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (story.pages.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(story.title)),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Wala pang mga pahina ang kuwentong ito. Bumalik muli kapag '
              'handa na ang kuwento.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, height: 1.5),
            ),
          ),
        ),
      );
    }

    final pageIndex = currentPage.clamp(0, story.pages.length - 1);
    final isFirstPage = pageIndex == 0;
    final isLastPage = pageIndex == story.pages.length - 1;
    final readingFraction = (pageIndex + 1) / story.pages.length;
    final page = story.pages[pageIndex];

    // Warm paper in day mode, near-black at night, for comfortable long reads.
    final backgroundColor =
        settings.nightMode ? const Color(0xFF171719) : const Color(0xFFFFFBF2);
    final foregroundColor =
        settings.nightMode ? Colors.white : const Color(0xFF29231D);
    final secondaryColor =
        settings.nightMode ? Colors.white70 : const Color(0xFF74695F);

    final pageWords = story.vocabularyWords
        .where((word) => word.pageNumber == page.pageNumber)
        .toList();

    return PopScope<Object?>(
      canPop: _canLeave,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_leaveReader());
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          leading: BackButton(onPressed: _leaveReader),
          toolbarHeight: (MediaQuery.textScalerOf(context).scale(17) * 1.25 +
                  MediaQuery.textScalerOf(context).scale(12) * 1.4 +
                  12)
              .clamp(kToolbarHeight, double.infinity),
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          titleSpacing: 4,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                story.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.25),
              ),
              Text(
                'Pahina ${pageIndex + 1} ng ${story.pages.length}',
                style:
                    TextStyle(fontSize: 12, height: 1.4, color: secondaryColor),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: narration.isSpeakingPage(page.pageNumber)
                  ? 'Ihinto ang pagbasa'
                  : 'Pakinggan ang pahina',
              onPressed: _isLeaving ? null : () => _toggleNarration(page),
              icon: Icon(
                narration.isSpeakingPage(page.pageNumber)
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_outlined,
              ),
            ),
            IconButton(
              tooltip: _progressProvider.isBookmarked(widget.storyId)
                  ? 'Alisin ang bookmark'
                  : 'I-bookmark',
              onPressed: _isLeaving ||
                      context
                          .watch<ProgressProvider>()
                          .isBookmarkSaving(widget.storyId)
                  ? null
                  : _toggleBookmark,
              icon: Icon(
                _progressProvider.isBookmarked(widget.storyId)
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Mga setting ng pagbasa',
              onPressed: _showReadingSettings,
              icon: const Icon(Icons.tune_rounded),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: readingFraction,
              minHeight: 4,
              backgroundColor: foregroundColor.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: _isLeaving || _isFinishing
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  itemCount: story.pages.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final storyPage = story.pages[index];
                    return _buildStoryPage(
                      storyPage,
                      words: index == pageIndex
                          ? pageWords
                          : story.vocabularyWords
                              .where((word) =>
                                  word.pageNumber == storyPage.pageNumber)
                              .toList(),
                      foregroundColor: foregroundColor,
                      secondaryColor: secondaryColor,
                      textSize: settings.textSize,
                      compactIllustrations: settings.compactIllustrations,
                    );
                  },
                ),
              ),
              if (_saveError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Semantics(
                      liveRegion: true,
                      child: Text(_saveError!,
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: foregroundColor, fontSize: 13))),
                ),
              if (_isFinishing)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Nakaraang pahina',
                      color: foregroundColor,
                      disabledColor: secondaryColor.withOpacity(.5),
                      onPressed: isFirstPage || _isLeaving || _isFinishing
                          ? null
                          : _previousPage,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    Expanded(
                      child: isLastPage && !_isCompleted
                          ? FilledButton.icon(
                              onPressed: _isFinishing || _isLeaving
                                  ? null
                                  : _finishStory,
                              icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18),
                              label: const Text('Tapos na'),
                            )
                          : isLastPage && _quiz.isNotEmpty
                              ? FilledButton.icon(
                                  onPressed: _isFinishing || _isLeaving
                                      ? null
                                      : () => _openQuiz(story),
                                  icon:
                                      const Icon(Icons.quiz_outlined, size: 18),
                                  label: const Text('Sagotin ang tanong'),
                                )
                              : Text(
                                  isLastPage
                                      ? 'Natapos mo na ang lahat ng pahina!'
                                      : 'Mag-swipe pakaliwa para magpatuloy',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: secondaryColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                    ),
                    IconButton(
                      tooltip: 'Susunod na pahina',
                      color: foregroundColor,
                      disabledColor: secondaryColor.withOpacity(.5),
                      onPressed: isLastPage || _isLeaving || _isFinishing
                          ? null
                          : _nextPage,
                      icon: const Icon(Icons.arrow_forward_ios_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryPage(
    StoryPage page, {
    required List<VocabularyWord> words,
    required Color foregroundColor,
    required Color secondaryColor,
    required double textSize,
    required bool compactIllustrations,
  }) {
    return ContentFrame(
        maxWidth: 720,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: double.infinity,
                  height: compactIllustrations ? 112 : 230,
                  child: StoryCover(
                    assetPath: page.illustrationAsset,
                    fit: BoxFit.contain,
                    iconSize: 56,
                  ),
                ),
              ),
              SizedBox(height: compactIllustrations ? 16 : 26),
              if (page.title.isNotEmpty)
                Text(
                  page.title,
                  style: TextStyle(
                    fontFamily: AppTheme.headingFont,
                    color: foregroundColor,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              const SizedBox(height: 18),
              Text(
                page.content,
                style: TextStyle(
                  fontFamily: AppTheme.readingFont,
                  color: foregroundColor,
                  fontSize: textSize,
                  height: 1.75,
                  letterSpacing: 0.15,
                ),
              ),
              if (words.isNotEmpty) ...[
                const SizedBox(height: 26),
                Text(
                  'Mga salita sa pahinang ito',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final word in words)
                      ActionChip(
                        onPressed: () => _showVocabulary(word),
                        label: Text(word.word),
                        backgroundColor: foregroundColor.withOpacity(0.08),
                        side:
                            BorderSide(color: secondaryColor.withOpacity(0.3)),
                        labelStyle: TextStyle(
                          color: foregroundColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ));
  }

  void _showVocabulary(VocabularyWord word) {
    showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text(word.word),
              content: SingleChildScrollView(
                  child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (word.translation.isNotEmpty) Text(word.translation),
                  if (word.definition.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(word.definition),
                  ],
                  if (word.exampleSentence.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(word.exampleSentence),
                  ],
                ],
              )),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Bumalik sa pagbasa'))
              ],
            ));
  }

  Future<void> _toggleNarration(StoryPage page) async {
    if (_narration.isSpeaking) {
      await _narration.stop();
      return;
    }

    final spoken = [page.title, page.content]
        .where((part) => part.trim().isNotEmpty)
        .join('. ');
    await _narration.speakPage(pageNumber: page.pageNumber, text: spoken);

    if (mounted && _narration.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_narration.errorMessage!)),
      );
    }
  }

  void _onPageChanged(int index) {
    setState(() => currentPage = index);
    // Persist the page now visible, rather than the page being left.
    _saveProgress();

    // Narration always follows the page the child is looking at.
    unawaited(_narration.stop());
  }

  /// Persists the final progress, then unlocks any earned achievements.
  ///
  /// Viewing a page never finishes it; the child chooses the finish action.
  Future<void> _finishStory() async {
    if (_isFinishing || _isLeaving || _isCompleted) return;
    setState(() {
      _isFinishing = true;
      _saveError = null;
    });
    try {
      try {
        await _persistProgress(markCompleted: true);
      } catch (_) {
        _showSaveError();
        return;
      }
      if (!mounted) return;
      setState(() => _isCompleted = true);
      try {
        final newlyUnlocked =
            await context.read<AchievementService>().evaluate();
        if (!mounted) return;
        await _celebrate(newlyUnlocked);
      } catch (_) {
        if (mounted) {
          setState(() => _saveError =
              'Na-save ang pagbasa. Tingnan muli ang mga badge sa Profile.');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isFinishing = false);
        if (_isForeground && !_isLeaving) _pageTimer.start();
      }
    }
  }

  void _showSaveError() {
    if (mounted) {
      setState(() => _saveError = 'Hindi na-save ang pagbasa. Subukan muli.');
    }
  }

  /// Shows one dialog per newly unlocked achievement.
  Future<void> _celebrate(List<AchievementSummary> achievements) async {
    for (final achievement in achievements) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: BadgeIcon(code: achievement.code, size: 40),
          title: const Text('Natapos mo na ang kuwento!'),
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

  Future<void> _toggleBookmark() async {
    try {
      await _progressProvider.toggleBookmark(widget.storyId);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Hindi na-save ang bookmark. Subukan muli.'),
        ));
      }
      return;
    }
    if (!mounted) return;

    setState(
      () => isBookmarked = _progressProvider.isBookmarked(widget.storyId),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isBookmarked ? 'Naka-bookmark ang kuwento.' : 'Inalis ang bookmark.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Opens the story quiz after the story is safely marked as finished.
  Future<void> _openQuiz(Story story) async {
    if (_isFinishing || _isLeaving) return;
    setState(() {
      _isFinishing = true;
      _saveError = null;
    });
    _pageTimer.stop();

    // Completion must be durable before achievements are evaluated, otherwise
    // the first-story badge would race the progress write.
    try {
      await _persistProgress();
      if (!mounted) return;
      await _narration.stop();
      if (!mounted) return;
      await QuizSheet.show(
        context,
        storyId: story.id,
        questions: _quiz,
      );
    } catch (_) {
      _showSaveError();
    } finally {
      if (mounted) {
        setState(() => _isFinishing = false);
        if (_isForeground && !_isLeaving) _pageTimer.start();
      }
    }
  }

  void _previousPage() {
    _pageController?.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _nextPage() {
    _pageController?.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _showReadingSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) =>
          ChangeNotifierProvider<ReadingSettingsProvider>.value(
        value: context.read<ReadingSettingsProvider>(),
        child: const _ReadingSettingsSheet(),
      ),
    );
  }
}

class _ReadingSettingsSheet extends StatelessWidget {
  const _ReadingSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ReadingSettingsProvider>();
    final narration = context.watch<NarrationService>();

    return SafeArea(
      child: SingleChildScrollView(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ayusin ang pagbasa',
              style: TextStyle(
                  fontFamily: AppTheme.headingFont,
                  fontSize: 20,
                  fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(Icons.text_decrease_rounded),
                Expanded(
                  child: Slider(
                    value: settings.textSize,
                    min: ReadingSettingsProvider.minTextSize,
                    max: ReadingSettingsProvider.maxTextSize,
                    divisions: 6,
                    label: '${settings.textSize.round()}',
                    onChanged: settings.setTextSize,
                  ),
                ),
                const Icon(Icons.text_increase_rounded),
              ],
            ),
            Text(
              'Laki ng titik: ${settings.textSize.round()}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.speed_rounded),
                Expanded(
                  child: Slider(
                    value: settings.narrationRate,
                    divisions: 4,
                    label: settings.narrationRate.toStringAsFixed(1),
                    onChanged: (value) async {
                      await settings.setNarrationRate(value);
                      await narration.applySettings(rate: value);
                    },
                  ),
                ),
                const Icon(Icons.slow_motion_video_rounded),
              ],
            ),
            Text(
              narration.isAvailable
                  ? 'Bilis ng pagbasa: ${settings.narrationRate.toStringAsFixed(1)}'
                  : 'Hindi available ang pagbasa nang malakas sa device na ito.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (!narration.isAvailable)
              TextButton(
                onPressed: () =>
                    narration.applySettings(rate: settings.narrationRate),
                child: const Text('Subukan ang pagbasa nang malakas'),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mas maliit na larawan'),
              subtitle:
                  const Text('Mas maraming teksto ang makikita sa pahina'),
              value: settings.compactIllustrations,
              onChanged: settings.setCompactIllustrations,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Madilim na pahina'),
              subtitle: const Text('Mas banayad sa mata kapag madilim'),
              value: settings.nightMode,
              onChanged: settings.setNightMode,
            ),
          ],
        ),
      )),
    );
  }
}
