import 'package:drift/drift.dart';

import '../../database/app_database.dart';

part 'story_dao.g.dart';

/// Read/write access to stories, pages, vocabulary and quizzes.
///
/// Every query here is served from the local SQLite file, so results are
/// available on first launch with no network access.
@DriftAccessor(tables: [
  Stories,
  StoryPages,
  Authors,
  StoryKeywords,
  Categories,
  Languages,
  VocabularyWords,
  StoryVocabulary,
  Quizzes,
  QuizQuestions,
  QuizOptions,
])
class StoryDao extends DatabaseAccessor<AppDatabase> with _$StoryDaoMixin {
  StoryDao(super.db);

  /// Story metadata joined with author, category and language names.
  ///
  /// [search] matches title, description and indexed keywords so a child
  /// can find a story by a word they remember.
  Future<List<StorySummaryRow>> listStories({
    String? search,
    String? categorySlug,
    int? languageId,
    bool? featuredOnly,
    int? limit,
  }) async {
    final query = select(stories).join([
      innerJoin(authors, authors.id.equalsExp(stories.authorId)),
      innerJoin(categories, categories.id.equalsExp(stories.categoryId)),
      innerJoin(languages, languages.id.equalsExp(stories.languageId)),
    ]);

    if (search != null && search.trim().isNotEmpty) {
      final term = search.trim().toLowerCase();
      // A story matches when a keyword row for that story contains the term,
      // so a child can search by a word they remember from the text.
      final keywordMatch = existsQuery(
        select(storyKeywords)
          ..where(
            (t) =>
                t.storyId.equalsExp(stories.id) &
                t.keyword.lower().contains(term),
          ),
      );

      query.where(
        stories.title.lower().contains(term) |
            stories.description.lower().contains(term) |
            keywordMatch,
      );
    }
    if (categorySlug != null) {
      query.where(categories.slug.equals(categorySlug));
    }
    if (languageId != null) {
      query.where(stories.languageId.equals(languageId));
    }
    if (featuredOnly == true) {
      query.where(stories.isFeatured.equals(true));
    }

    query.orderBy([
      OrderingTerm.desc(stories.isFeatured),
      OrderingTerm.desc(stories.popularity),
      OrderingTerm.asc(stories.title),
    ]);

    if (limit != null) {
      query.limit(limit);
    }

    final rows = await query.get();
    return rows
        .map(
          (row) => StorySummaryRow(
            story: row.readTable(stories),
            authorName: row.readTable(authors).name,
            categoryName: row.readTable(categories).name,
            categorySlug: row.readTable(categories).slug,
            languageName: row.readTable(languages).name,
            languageCode: row.readTable(languages).code,
          ),
        )
        .toList();
  }

  Future<StorySummaryRow?> findStoryById(int id) async {
    final query = select(stories).join([
      innerJoin(authors, authors.id.equalsExp(stories.authorId)),
      innerJoin(categories, categories.id.equalsExp(stories.categoryId)),
      innerJoin(languages, languages.id.equalsExp(stories.languageId)),
    ])
      ..where(stories.id.equals(id));

    final row = await query.getSingleOrNull();
    if (row == null) return null;

    return StorySummaryRow(
      story: row.readTable(stories),
      authorName: row.readTable(authors).name,
      categoryName: row.readTable(categories).name,
      categorySlug: row.readTable(categories).slug,
      languageName: row.readTable(languages).name,
      languageCode: row.readTable(languages).code,
    );
  }

  Future<List<StoryPage>> pagesForStory(int storyId) async {
    final query = select(storyPages)
      ..where((page) => page.storyId.equals(storyId))
      ..orderBy([(page) => OrderingTerm.asc(page.pageNumber)]);
    return query.get();
  }

  Future<List<VocabularyLink>> vocabularyForStory(int storyId) async {
    final query = select(storyVocabulary).join([
      innerJoin(
        vocabularyWords,
        vocabularyWords.id.equalsExp(storyVocabulary.wordId),
      ),
    ])
      ..where(storyVocabulary.storyId.equals(storyId))
      ..orderBy([OrderingTerm.asc(vocabularyWords.word)]);

    final rows = await query.get();
    return rows
        .map(
          (row) => VocabularyLink(
            word: row.readTable(vocabularyWords),
            pageNumber: row.readTable(storyVocabulary).pageNumber,
          ),
        )
        .toList();
  }

  Future<List<QuizRow>> quizForStory(int storyId) async {
    final quizQuery = select(quizzes)
      ..where((quiz) => quiz.storyId.equals(storyId))
      ..limit(1);
    final quiz = await quizQuery.getSingleOrNull();
    if (quiz == null) return const [];

    final questionQuery = select(quizQuestions)
      ..where((question) => question.quizId.equals(quiz.id))
      ..orderBy([(question) => OrderingTerm.asc(question.sortOrder)]);
    final questions = await questionQuery.get();

    final result = <QuizRow>[];
    for (final question in questions) {
      final options = await optionsForQuestion(question.id);
      if (options.isEmpty) continue;

      final correctIndex = options.indexWhere((option) => option.isCorrect);
      result.add(
        QuizRow(
          id: question.id,
          prompt: question.prompt,
          explanation: question.explanation,
          options: options.map((option) => option.label).toList(),
          correctIndex: correctIndex < 0 ? 0 : correctIndex,
        ),
      );
    }
    return result;
  }

  Future<List<QuizOption>> optionsForQuestion(int questionId) async {
    final query = select(quizOptions)
      ..where((option) => option.questionId.equals(questionId))
      ..orderBy([(option) => OrderingTerm.asc(option.sortOrder)]);
    return query.get();
  }

  Future<List<Category>> listCategories() async {
    final query = select(categories)
      ..orderBy([(category) => OrderingTerm.asc(category.name)]);
    return query.get();
  }

  Future<List<Language>> listLanguages() async {
    final query = select(languages)
      ..orderBy([(language) => OrderingTerm.desc(language.isDefault)]);
    return query.get();
  }

  /// Counts stories per category for the Discover tab badges.
  ///
  /// Only categories that have at least one story appear in the result.
  Future<Map<int, int>> storyCountsByCategory() async {
    final count = stories.id.count();
    final query = selectOnly(stories)
      ..addColumns([stories.categoryId, count])
      ..groupBy([stories.categoryId]);
    final rows = await query.get();

    return {
      for (final row in rows)
        row.read(stories.categoryId)!: row.read(count) ?? 0,
    };
  }
}

/// Story row plus the display names the UI needs, avoiding a lookup per story.
class StorySummaryRow {
  const StorySummaryRow({
    required this.story,
    required this.authorName,
    required this.categoryName,
    required this.categorySlug,
    required this.languageName,
    required this.languageCode,
  });

  final Story story;
  final String authorName;
  final String categoryName;
  final String categorySlug;
  final String languageName;
  final String languageCode;
}

class VocabularyLink {
  const VocabularyLink({required this.word, this.pageNumber});

  final VocabularyWord word;
  final int? pageNumber;
}

class QuizRow {
  const QuizRow({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final int id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
