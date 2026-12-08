import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'content_loader.dart';

/// Writes bundled content into SQLite.
///
/// Seeding runs once per content version. Progress, bookmarks and quiz
/// attempts are never touched, so upgrading content preserves everything the
/// child has done.
class ContentSeeder {
  ContentSeeder({
    required AppDatabase database,
    ContentLoader loader = const ContentLoader(),
  })  : _db = database,
        _loader = loader;

  final AppDatabase _db;
  final ContentLoader _loader;

  /// Key used to detect which content version has already been seeded.
  static const _versionKey = 'seeded_content_version';

  /// Returns `true` when this call performed the initial seed.
  ///
  /// Pass [force] to re-apply the same content version, which is how a content
  /// fix is picked up without bumping the manifest version. Progress and
  /// bookmarks survive either way.
  Future<bool> seedIfNeeded({bool force = false}) async {
    final manifest = await _loader.loadManifest();
    if (!force && await _alreadySeeded(manifest.version)) return false;

    await _db.transaction(() async {
      await _seedCatalog(manifest);
      final stories = await _loader.loadStories(manifest.storyPackages);
      await _seedStories(stories);
      await _writeVersion(manifest.version);
    });

    return true;
  }

  Future<bool> _alreadySeeded(int version) async {
    final row = await (_db.select(_db.appSettings)
          ..where((setting) => setting.key.equals(_versionKey)))
        .getSingleOrNull();
    return row?.value == version.toString();
  }

  Future<void> _writeVersion(int version) async {
    await _db.into(_db.appSettings).insert(
          AppSettingsCompanion.insert(
            key: _versionKey,
            value: version.toString(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> _seedCatalog(ContentManifest manifest) async {
    for (final language in manifest.languages) {
      final existing = await (_db.select(_db.languages)
            ..where((row) => row.code.equals(language.code)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.languages).insert(
              LanguagesCompanion.insert(
                code: language.code,
                name: language.name,
                nativeName: language.nativeName,
                isDefault: Value(language.isDefault),
              ),
            );
      } else {
        await (_db.update(_db.languages)
              ..where((row) => row.id.equals(existing.id)))
            .write(
          LanguagesCompanion(
            name: Value(language.name),
            nativeName: Value(language.nativeName),
            isDefault: Value(language.isDefault),
          ),
        );
      }
    }

    for (final category in manifest.categories) {
      final existing = await (_db.select(_db.categories)
            ..where((row) => row.slug.equals(category.slug)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.categories).insert(
              CategoriesCompanion.insert(
                slug: category.slug,
                name: category.name,
                description: Value(category.description),
              ),
            );
      } else {
        await (_db.update(_db.categories)
              ..where((row) => row.id.equals(existing.id)))
            .write(
          CategoriesCompanion(
            name: Value(category.name),
            description: Value(category.description),
          ),
        );
      }
    }

    for (final achievement in manifest.achievements) {
      final existing = await (_db.select(_db.achievements)
            ..where((row) => row.code.equals(achievement.code)))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.achievements).insert(
              AchievementsCompanion.insert(
                code: achievement.code,
                name: achievement.name,
                description: achievement.description,
                emoji: achievement.emoji,
                threshold: Value(achievement.threshold),
              ),
            );
      } else {
        await (_db.update(_db.achievements)
              ..where((row) => row.id.equals(existing.id)))
            .write(
          AchievementsCompanion(
            name: Value(achievement.name),
            description: Value(achievement.description),
            emoji: Value(achievement.emoji),
            threshold: Value(achievement.threshold),
          ),
        );
      }
    }
  }

  Future<void> _seedStories(List<StoryContent> stories) async {
    for (final story in stories) {
      await _db.transaction(() async {
        final authorId = await _ensureAuthor(story);
        final categoryId = await _categoryId(story.categorySlug);
        final languageId = await _languageId(story.languageCode);
        final storyId =
            await _ensureStory(story, authorId, categoryId, languageId);

        await _seedPages(storyId, story);
        await _seedKeywords(storyId, story);
        await _seedVocabulary(storyId, story);
        await _seedQuiz(storyId, story);
      });
    }
  }

  Future<int> _ensureAuthor(StoryContent story) async {
    final existing = await (_db.select(_db.authors)
          ..where((row) => row.name.equals(story.author)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.authors)
            ..where((row) => row.id.equals(existing.id)))
          .write(AuthorsCompanion(bio: Value(story.authorBio)));
      return existing.id;
    }

    final row = await _db.into(_db.authors).insertReturning(
          AuthorsCompanion.insert(
            name: story.author,
            bio: Value(story.authorBio),
          ),
        );
    return row.id;
  }

  Future<int> _ensureStory(
    StoryContent story,
    int authorId,
    int categoryId,
    int languageId,
  ) async {
    final existing = await (_db.select(_db.stories)
          ..where((row) => row.slug.equals(story.slug)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.stories)
            ..where((row) => row.id.equals(existing.id)))
          .write(
        StoriesCompanion(
          title: Value(story.title),
          description: Value(story.description),
          coverAsset: Value(story.coverAsset),
          authorId: Value(authorId),
          categoryId: Value(categoryId),
          languageId: Value(languageId),
          minAge: Value(story.minAge),
          maxAge: Value(story.maxAge),
          readingMinutes: Value(story.readingMinutes),
          difficulty: Value(story.difficulty),
          isFeatured: Value(story.isFeatured),
          popularity: Value(story.popularity),
        ),
      );
      return existing.id;
    }

    final row = await _db.into(_db.stories).insertReturning(
          StoriesCompanion.insert(
            slug: story.slug,
            title: story.title,
            description: story.description,
            coverAsset: Value(story.coverAsset),
            authorId: authorId,
            categoryId: categoryId,
            languageId: languageId,
            minAge: Value(story.minAge),
            maxAge: Value(story.maxAge),
            readingMinutes: Value(story.readingMinutes),
            difficulty: Value(story.difficulty),
            isFeatured: Value(story.isFeatured),
            popularity: Value(story.popularity),
          ),
        );
    return row.id;
  }

  Future<void> _seedPages(int storyId, StoryContent story) async {
    // Clear stale pages so a content revision never leaves orphaned pages
    // behind. Reading progress is preserved because it is keyed by story id.
    await (_db.delete(_db.storyPages)
          ..where((page) => page.storyId.equals(storyId)))
        .go();

    for (final page in story.pages) {
      await _db.into(_db.storyPages).insert(
            StoryPagesCompanion.insert(
              storyId: storyId,
              pageNumber: page.pageNumber,
              title: Value(page.title),
              content: page.content,
              illustrationAsset: Value(page.illustrationAsset),
              narrationAsset: Value(page.narrationAsset),
            ),
          );
    }
  }

  Future<void> _seedKeywords(int storyId, StoryContent story) async {
    await (_db.delete(_db.storyKeywords)
          ..where((keyword) => keyword.storyId.equals(storyId)))
        .go();

    final seen = <String>{};
    for (final keyword in story.keywords) {
      if (!seen.add(keyword)) continue;
      await _db.into(_db.storyKeywords).insert(
            StoryKeywordsCompanion.insert(
              storyId: storyId,
              keyword: keyword,
            ),
          );
    }
  }

  Future<void> _seedVocabulary(int storyId, StoryContent story) async {
    await (_db.delete(_db.storyVocabulary)
          ..where((link) => link.storyId.equals(storyId)))
        .go();

    for (final word in story.vocabulary) {
      final wordId = await _ensureWord(word);
      await _db.into(_db.storyVocabulary).insert(
            StoryVocabularyCompanion.insert(
              storyId: storyId,
              wordId: wordId,
              pageNumber:
                  Value(word.pageNumber ?? _pageForWord(story, word.word)),
            ),
          );
    }
  }

  /// A word can appear in more than one story, so definitions live once and
  /// each story links to the shared row.
  Future<int> _ensureWord(WordContent word) async {
    final existing = await (_db.select(_db.vocabularyWords)
          ..where((row) => row.word.equals(word.word)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.vocabularyWords)
            ..where((row) => row.id.equals(existing.id)))
          .write(
        VocabularyWordsCompanion(
          translation: Value(word.translation),
          definition: Value(word.definition),
          exampleSentence: Value(word.exampleSentence),
          hasNarration: Value(word.hasNarration),
        ),
      );
      return existing.id;
    }

    final row = await _db.into(_db.vocabularyWords).insertReturning(
          VocabularyWordsCompanion.insert(
            word: word.word,
            translation: word.translation,
            definition: Value(word.definition),
            exampleSentence: Value(word.exampleSentence),
            hasNarration: Value(word.hasNarration),
          ),
        );
    return row.id;
  }

  /// Vocabulary is attached to the first page whose text mentions the word,
  /// so tapping a word in the reader can jump to its page.
  int? _pageForWord(StoryContent story, String word) {
    final needle = RegExp(
      r'(^|[^\p{L}\p{N}])' + RegExp.escape(word) + r'(?=$|[^\p{L}\p{N}])',
      unicode: true,
      caseSensitive: false,
    );
    for (final page in story.pages) {
      if (needle.hasMatch('${page.title} ${page.content}')) {
        return page.pageNumber;
      }
    }
    return null;
  }

  Future<void> _seedQuiz(int storyId, StoryContent story) async {
    final quiz = story.quiz;

    // Questions and options cascade from the quiz, so removing the quiz is
    // enough to reset them.
    await (_db.delete(_db.quizzes)..where((row) => row.storyId.equals(storyId)))
        .go();
    if (quiz == null) return;

    final quizRow = await _db.into(_db.quizzes).insertReturning(
          QuizzesCompanion.insert(storyId: storyId, title: quiz.title),
        );
    final quizId = quizRow.id;

    for (var index = 0; index < quiz.questions.length; index++) {
      final question = quiz.questions[index];

      final questionRow = await _db.into(_db.quizQuestions).insertReturning(
            QuizQuestionsCompanion.insert(
              quizId: quizId,
              sortOrder: index,
              prompt: question.prompt,
              explanation: Value(question.explanation),
            ),
          );
      final questionId = questionRow.id;

      for (var optionIndex = 0;
          optionIndex < question.options.length;
          optionIndex++) {
        await _db.into(_db.quizOptions).insert(
              QuizOptionsCompanion.insert(
                questionId: questionId,
                sortOrder: optionIndex,
                label: question.options[optionIndex],
                isCorrect: Value(optionIndex == question.correctIndex),
              ),
            );
      }
    }
  }

  Future<int> _categoryId(String slug) async {
    final row = await (_db.select(_db.categories)
          ..where((category) => category.slug.equals(slug)))
        .getSingle();
    return row.id;
  }

  Future<int> _languageId(String code) async {
    final row = await (_db.select(_db.languages)
          ..where((language) => language.code.equals(code)))
        .getSingle();
    return row.id;
  }
}
