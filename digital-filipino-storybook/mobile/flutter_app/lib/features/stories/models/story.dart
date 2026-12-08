import 'package:equatable/equatable.dart';

/// Domain model for a story as the UI consumes it.
///
/// Kept separate from the drift-generated row classes so presentation code
/// never depends on generated types. [fromRow] lives in the repository layer.
class Story extends Equatable {
  const Story({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.coverAsset,
    required this.author,
    required this.category,
    required this.language,
    required this.difficulty,
    required this.minAge,
    required this.maxAge,
    required this.estimatedReadingMinutes,
    required this.isFeatured,
    required this.readCount,
    required this.averageRating,
    this.pages = const [],
    this.vocabularyWords = const [],
  });

  final int id;
  final String title;
  final String slug;
  final String description;

  /// Bundled asset path, never a remote URL.
  final String coverAsset;
  final String author;
  final String category;
  final String language;
  final String difficulty;
  final int minAge;
  final int maxAge;
  final int estimatedReadingMinutes;
  final bool isFeatured;
  final int readCount;
  final double averageRating;
  final List<StoryPage> pages;
  final List<VocabularyWord> vocabularyWords;

  Story copyWith({
    List<StoryPage>? pages,
    List<VocabularyWord>? vocabularyWords,
  }) {
    return Story(
      id: id,
      title: title,
      slug: slug,
      description: description,
      coverAsset: coverAsset,
      author: author,
      category: category,
      language: language,
      difficulty: difficulty,
      minAge: minAge,
      maxAge: maxAge,
      estimatedReadingMinutes: estimatedReadingMinutes,
      isFeatured: isFeatured,
      readCount: readCount,
      averageRating: averageRating,
      pages: pages ?? this.pages,
      vocabularyWords: vocabularyWords ?? this.vocabularyWords,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        slug,
        description,
        coverAsset,
        author,
        category,
        language,
        difficulty,
        minAge,
        maxAge,
        estimatedReadingMinutes,
        isFeatured,
        readCount,
        averageRating,
        pages,
        vocabularyWords,
      ];
}

class StoryPage extends Equatable {
  const StoryPage({
    required this.pageNumber,
    required this.title,
    required this.content,
    this.illustrationAsset,
    this.narrationAsset,
  });

  final int pageNumber;
  final String title;
  final String content;

  /// Bundled asset path. Null when the page uses a designed placeholder.
  final String? illustrationAsset;

  /// Bundled narration audio path. Null when narration is unavailable.
  final String? narrationAsset;

  @override
  List<Object?> get props =>
      [pageNumber, title, content, illustrationAsset, narrationAsset];
}

class VocabularyWord extends Equatable {
  const VocabularyWord({
    required this.id,
    required this.word,
    required this.translation,
    required this.definition,
    required this.exampleSentence,
    this.hasNarration = false,
    this.pageNumber,
  });

  final int id;
  final String word;
  final String translation;
  final String definition;
  final String exampleSentence;
  final bool hasNarration;
  final int? pageNumber;

  @override
  List<Object?> get props =>
      [id, word, translation, definition, exampleSentence, hasNarration];
}

/// A quiz question with its answer choices.
///
/// [correctIndex] is derived from the stored flags at read time so the
/// UI never has to reason about which options are right.
class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation = '',
  });

  final int id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  @override
  List<Object?> get props => [id, prompt, options, correctIndex, explanation];
}

/// Reading progress for one story, used by Continue Reading and stats.
class ReadingProgress extends Equatable {
  const ReadingProgress({
    required this.storyId,
    required this.currentPage,
    required this.totalPages,
    required this.percentage,
    this.totalReadingSeconds = 0,
    this.completedAt,
    this.lastReadAt,
  });

  final int storyId;
  final int currentPage;
  final int totalPages;
  final double percentage;
  final int totalReadingSeconds;
  final DateTime? completedAt;
  final DateTime? lastReadAt;

  bool get isCompleted => completedAt != null;

  @override
  List<Object?> get props => [
        storyId,
        currentPage,
        totalPages,
        percentage,
        totalReadingSeconds,
        completedAt,
        lastReadAt
      ];
}

/// A story paired with the reading progress stored for it.
///
/// Screens that show resume/completed states read this instead of re-deriving
/// progress from a story.
class StoryWithProgress {
  const StoryWithProgress({required this.story, required this.progress});

  final Story story;
  final ReadingProgress? progress;

  /// Reading completion as a 0..1 fraction, ready for a progress bar.
  double get fraction => progress?.percentage ?? 0;
  int get currentPage => progress?.currentPage ?? 0;
  int get totalPages => progress?.totalPages ?? story.pages.length;
  bool get isCompleted => progress?.isCompleted ?? false;
}
