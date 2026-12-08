import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:flutter/services.dart';

/// Content package format for bundled stories.
///
/// Each story lives in `assets/stories/<packageId>/story.json`. A manifest at
/// the package root lists every story plus the catalog they share
/// (languages, categories, achievements).
///
/// Content is data, not code: adding a story means adding a JSON package, so
/// no Dart changes are needed and the app still ships fully offline.
class StoryContent {
  const StoryContent({
    required this.packageId,
    required this.slug,
    required this.title,
    required this.description,
    required this.author,
    required this.authorBio,
    required this.categorySlug,
    required this.languageCode,
    required this.minAge,
    required this.maxAge,
    required this.readingMinutes,
    required this.difficulty,
    required this.isFeatured,
    required this.popularity,
    required this.keywords,
    required this.pages,
    required this.vocabulary,
    required this.quiz,
    this.coverAsset,
    this.reviewStatus = 'pending_human_language_review',
  });

  factory StoryContent.fromJson(
    Map<String, dynamic> json, {
    required String packageId,
  }) {
    _validateReview(json, packageId);
    final story = StoryContent(
      packageId: packageId,
      slug: _requireString(json, 'slug'),
      title: _requireString(json, 'title'),
      description: _requireString(json, 'description'),
      author: _requireString(json, 'author'),
      authorBio: json['author_bio'] as String? ?? '',
      categorySlug: _requireString(json, 'category'),
      languageCode: json['language'] as String? ?? 'fil',
      minAge: (json['min_age'] as num?)?.toInt() ?? 4,
      maxAge: (json['max_age'] as num?)?.toInt() ?? 8,
      readingMinutes: (json['reading_minutes'] as num?)?.toInt() ?? 5,
      difficulty: json['difficulty'] as String? ?? 'madali',
      isFeatured: json['is_featured'] as bool? ?? false,
      popularity: (json['popularity'] as num?)?.toInt() ?? 0,
      keywords: ((json['keywords'] as List<dynamic>?) ?? const [])
          .map((word) => word.toString().toLowerCase())
          .toList(),
      pages: _parsePages(json['pages'], packageId),
      vocabulary: _parseVocabulary(json['vocabulary']),
      quiz: _parseQuiz(json['quiz']),
      coverAsset: _packageAsset(json['cover'] as String?, packageId),
      reviewStatus:
          json['review_status'] as String? ?? 'pending_human_language_review',
    );
    story._validate();
    return story;
  }

  final String packageId;
  final String slug;
  final String title;
  final String description;
  final String author;
  final String authorBio;
  final String categorySlug;
  final String languageCode;
  final int minAge;
  final int maxAge;
  final int readingMinutes;
  final String difficulty;
  final bool isFeatured;
  final int popularity;
  final List<String> keywords;
  final List<PageContent> pages;
  final List<WordContent> vocabulary;
  final QuizContent? quiz;
  final String? coverAsset;
  final String reviewStatus;

  void _validate() {
    if (pages.isEmpty) throw FormatException('$packageId has no pages');
    for (final entry in pages.indexed) {
      if (entry.$2.pageNumber != entry.$1 + 1) {
        throw FormatException(
            '$packageId page numbers must be consecutive from 1');
      }
    }
    if (minAge < 0 || maxAge < minAge || readingMinutes <= 0) {
      throw FormatException('$packageId has invalid age or reading duration');
    }
    final words = <String>{};
    for (final word in vocabulary) {
      if (!words.add(word.word.toLowerCase())) {
        throw FormatException(
            '$packageId has duplicate vocabulary: ${word.word}');
      }
      final page = word.pageNumber;
      if (page != null && (page < 1 || page > pages.length)) {
        throw FormatException(
            '$packageId vocabulary references an absent page');
      }
    }
    if (!const {'pending_human_language_review', 'approved'}
        .contains(reviewStatus)) {
      throw FormatException('$packageId has an unknown review status');
    }
  }

  int get pageCount => pages.length;
}

/// Approval covers the exact reviewed package, including its artwork paths.
/// Review metadata itself is excluded so recording approval doesn't invalidate
/// the educator's digest. Canonical JSON is shared with tools/review_content.py.
String contentReviewDigest(Map<String, dynamic> json) {
  dynamic canonical(dynamic value) {
    if (value is Map) {
      final keys = value.keys.cast<String>().toList()..sort();
      return {for (final key in keys) key: canonical(value[key])};
    }
    if (value is List) return value.map(canonical).toList();
    return value;
  }

  final content = Map<String, dynamic>.of(json)
    ..remove('review')
    ..remove('review_status');
  return sha256.convert(utf8.encode(jsonEncode(canonical(content)))).toString();
}

void _validateReview(Map<String, dynamic> json, String packageId) {
  if (json['review_status'] != 'approved') return;
  final review = json['review'];
  const checks = [
    'narrative',
    'vocabulary',
    'quiz',
    'reading_level',
    'artwork'
  ];
  if (review is! Map ||
      review['reviewer'] is! String ||
      (review['reviewer'] as String).trim().isEmpty ||
      review['reviewed_on'] is! String ||
      !_isReviewDate(review['reviewed_on'] as String) ||
      review['sources'] is! List ||
      (review['sources'] as List).isEmpty ||
      !(review['sources'] as List).every((source) {
        final uri = source is String ? Uri.tryParse(source) : null;
        return uri != null &&
            const ['http', 'https'].contains(uri.scheme) &&
            uri.host.isNotEmpty;
      }) ||
      review['checks'] is! Map ||
      !checks.every((check) => review['checks'][check] == true) ||
      review['content_digest'] != contentReviewDigest(json) ||
      review['asset_digests'] is! Map ||
      (review['asset_digests'] as Map).length !=
          _reviewedAssetNames(json).length ||
      !_reviewedAssetNames(json).every((asset) =>
          review['asset_digests'][asset] is String &&
          RegExp(r'^[a-f0-9]{64}$')
              .hasMatch(review['asset_digests'][asset] as String))) {
    throw FormatException(
        '$packageId approval is incomplete or refers to changed content');
  }
}

bool _isReviewDate(String date) =>
    RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) &&
    DateTime.tryParse(date)?.toIso8601String().substring(0, 10) == date;

Set<String> _reviewedAssetNames(Map<String, dynamic> json) {
  final pages = json['pages'];
  return {
    if (json['cover'] is String && (json['cover'] as String).isNotEmpty)
      json['cover'] as String,
    if (pages is List)
      for (final page in pages.whereType<Map>())
        for (final field in ['illustration', 'narration'])
          if (page[field] is String && (page[field] as String).isNotEmpty)
            page[field] as String,
  };
}

class PageContent {
  const PageContent({
    required this.pageNumber,
    required this.title,
    required this.content,
    this.illustrationAsset,
    this.narrationAsset,
  });

  final int pageNumber;
  final String title;
  final String content;

  /// Relative path inside the story package, for example `page_01.png`.
  /// Null when the page renders a designed placeholder instead.
  final String? illustrationAsset;

  /// Relative narration path inside the story package, for example
  /// `page_01.mp3`. Null when narration is not bundled.
  final String? narrationAsset;
}

class WordContent {
  const WordContent({
    required this.word,
    required this.translation,
    required this.definition,
    required this.exampleSentence,
    this.hasNarration = false,
    this.pageNumber,
  });

  final String word;
  final String translation;
  final String definition;
  final String exampleSentence;
  final bool hasNarration;
  final int? pageNumber;
}

class QuizContent {
  const QuizContent({required this.title, required this.questions});

  final String title;
  final List<QuestionContent> questions;
}

class QuestionContent {
  const QuestionContent({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Package root manifest listing the catalog and every story package.
class ContentManifest {
  const ContentManifest({
    required this.version,
    required this.languages,
    required this.categories,
    required this.achievements,
    required this.storyPackages,
  });

  factory ContentManifest.fromJson(Map<String, dynamic> json) {
    return ContentManifest(
      version: (json['version'] as num?)?.toInt() ?? 1,
      languages: ((json['languages'] as List<dynamic>?) ?? const [])
          .map((item) => LanguageContent.fromJson(item as Map<String, dynamic>))
          .toList(),
      categories: ((json['categories'] as List<dynamic>?) ?? const [])
          .map((item) => CategoryContent.fromJson(item as Map<String, dynamic>))
          .toList(),
      achievements: ((json['achievements'] as List<dynamic>?) ?? const [])
          .map(
            (item) => AchievementContent.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      storyPackages: ((json['stories'] as List<dynamic>?) ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }

  final int version;
  final List<LanguageContent> languages;
  final List<CategoryContent> categories;
  final List<AchievementContent> achievements;
  final List<String> storyPackages;
}

class LanguageContent {
  const LanguageContent({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.isDefault,
  });

  factory LanguageContent.fromJson(Map<String, dynamic> json) {
    return LanguageContent(
      code: _requireString(json, 'code'),
      name: _requireString(json, 'name'),
      nativeName: _requireString(json, 'native_name'),
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  final String code;
  final String name;
  final String nativeName;
  final bool isDefault;
}

class CategoryContent {
  const CategoryContent({
    required this.slug,
    required this.name,
    required this.description,
    required this.emoji,
  });

  factory CategoryContent.fromJson(Map<String, dynamic> json) {
    return CategoryContent(
      slug: _requireString(json, 'slug'),
      name: _requireString(json, 'name'),
      description: _requireString(json, 'description'),
      emoji: json['emoji'] as String? ?? '📚',
    );
  }

  final String slug;
  final String name;
  final String description;
  final String emoji;
}

class AchievementContent {
  const AchievementContent({
    required this.code,
    required this.name,
    required this.description,
    required this.emoji,
    required this.threshold,
  });

  factory AchievementContent.fromJson(Map<String, dynamic> json) {
    return AchievementContent(
      code: _requireString(json, 'code'),
      name: _requireString(json, 'name'),
      description: _requireString(json, 'description'),
      emoji: json['emoji'] as String? ?? '⭐',
      threshold: (json['threshold'] as num?)?.toInt() ?? 1,
    );
  }

  final String code;
  final String name;
  final String description;
  final String emoji;
  final int threshold;
}

/// Reads story packages bundled with the app.
///
/// All reads go through the asset bundle, so content is available on first
/// launch with no network access.
class ContentLoader {
  const ContentLoader({this.rootDirectory = 'assets/stories', this.bundle});

  final String rootDirectory;
  final AssetBundle? bundle;

  static const manifestPath = 'assets/stories/manifest.json';

  Future<ContentManifest> loadManifest() async {
    final raw = await (bundle ?? rootBundle).loadString(manifestPath);
    return ContentManifest.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<List<StoryContent>> loadStories(List<String> packages) async {
    final stories = <StoryContent>[];
    for (final packageId in packages) {
      final path = '$rootDirectory/$packageId/story.json';
      final raw = await (bundle ?? rootBundle).loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final story = StoryContent.fromJson(json, packageId: packageId);
      if (story.reviewStatus == 'approved') {
        for (final relativePath in _reviewedAssetNames(json)) {
          final asset = await (bundle ?? rootBundle)
              .load(assetPath(packageId, relativePath));
          final digest = sha256
              .convert(asset.buffer
                  .asUint8List(asset.offsetInBytes, asset.lengthInBytes))
              .toString();
          if (digest != json['review']['asset_digests'][relativePath]) {
            throw FormatException(
                '$packageId artwork or narration changed after review');
          }
        }
      }
      stories.add(story);
    }
    return stories;
  }

  /// Resolves a package-relative asset path to an app-absolute one.
  String assetPath(String packageId, String relativePath) =>
      '$rootDirectory/$packageId/$relativePath';
}

String _requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Missing or empty "$key" in story content');
}

List<PageContent> _parsePages(dynamic raw, String packageId) {
  final list = (raw as List<dynamic>?) ?? const [];
  return [
    for (var index = 0; index < list.length; index++)
      _parsePage(list[index] as Map<String, dynamic>, index + 1, packageId),
  ];
}

PageContent _parsePage(
    Map<String, dynamic> json, int fallbackNumber, String packageId) {
  return PageContent(
    pageNumber: (json['page_number'] as num?)?.toInt() ?? fallbackNumber,
    title: json['title'] as String? ?? '',
    content: _requireString(json, 'content'),
    illustrationAsset:
        _packageAsset(json['illustration'] as String?, packageId),
    narrationAsset: _packageAsset(json['narration'] as String?, packageId),
  );
}

String? _packageAsset(String? relativePath, String packageId) {
  if (relativePath == null || relativePath.isEmpty) return null;
  if (relativePath.startsWith('/') ||
      Uri.parse(relativePath).hasScheme ||
      relativePath.contains('\\') ||
      relativePath
          .split('/')
          .any((part) => part == '..' || part == '.' || part.isEmpty)) {
    throw FormatException('Assets must be local paths inside $packageId');
  }
  return 'assets/stories/$packageId/$relativePath';
}

List<WordContent> _parseVocabulary(dynamic raw) {
  final list = (raw as List<dynamic>?) ?? const [];
  return [
    for (final item in list)
      WordContent(
        word: _requireString(item as Map<String, dynamic>, 'word'),
        translation: _requireString(item, 'translation'),
        definition: item['definition'] as String? ?? '',
        exampleSentence: item['example_sentence'] as String? ?? '',
        hasNarration: item['has_narration'] as bool? ?? false,
        pageNumber: (item['page_number'] as num?)?.toInt(),
      ),
  ];
}

QuizContent? _parseQuiz(dynamic raw) {
  if (raw is! Map<String, dynamic>) return null;

  final questions = <QuestionContent>[];
  for (final item in (raw['questions'] as List<dynamic>?) ?? const []) {
    final json = item as Map<String, dynamic>;
    final options = ((json['options'] as List<dynamic>?) ?? const [])
        .map((option) => option.toString())
        .toList();
    final correctIndex = (json['correct_index'] as num?)?.toInt() ?? 0;

    // Reject malformed questions rather than silently dropping educational data.
    if (options.length < 2 ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      throw const FormatException(
          'Quiz questions need at least two choices and a valid answer index');
    }

    questions.add(
      QuestionContent(
        prompt: _requireString(json, 'prompt'),
        options: options,
        correctIndex: correctIndex,
        explanation: json['explanation'] as String? ?? '',
      ),
    );
  }

  if (questions.isEmpty) return null;

  return QuizContent(
    title: raw['title'] as String? ?? 'Pagsubok',
    questions: questions,
  );
}
