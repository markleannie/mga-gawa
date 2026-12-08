import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:digital_filipino_storybook/core/content/content_loader.dart';
import 'package:digital_filipino_storybook/core/content/content_seeder.dart';
import 'package:digital_filipino_storybook/features/stories/data/local_story_repository.dart';
import 'helpers/fakes.dart';

class ReviewedFixtureBundle extends CachingAssetBundle {
  ReviewedFixtureBundle(this.json, this.artwork);
  final Map<String, dynamic> json;
  Uint8List artwork;
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(key.endsWith('story.json')
          ? Uint8List.fromList(utf8.encode(jsonEncode(json)))
          : artwork);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Map<String, dynamic> source() =>
      jsonDecode(File('assets/stories/story_001/story.json').readAsStringSync())
          as Map<String, dynamic>;
  StoryContent parse(Map<String, dynamic> json) =>
      StoryContent.fromJson(json, packageId: 'story_001');

  // Test-only records. The bundled stories remain pending human review.
  Map<String, dynamic> approvedFixture(Uint8List artwork) {
    final json = source()..['review_status'] = 'approved';
    json['review'] = {
      'reviewer': 'Test fixture reviewer',
      'reviewed_on': '2026-10-12',
      'sources': ['https://example.com/test-fixture'],
      'content_digest': contentReviewDigest(json),
      'asset_digests': {'cover.webp': sha256.convert(artwork).toString()},
      'checks': {
        for (final key in [
          'narrative',
          'vocabulary',
          'quiz',
          'reading_level',
          'artwork'
        ])
          key: true
      },
    };
    return json;
  }

  test('approval cannot be asserted without a complete review record', () {
    final json = source()..['review_status'] = 'approved';
    expect(() => parse(json), throwsFormatException);
  });

  test('recorded approval becomes invalid after a narrative change', () {
    final json = approvedFixture(Uint8List.fromList([1, 2, 3]));
    expect(parse(json).reviewStatus, 'approved');
    json['pages'][0]['content'] += ' Test fixture change.';
    expect(() => parse(json), throwsFormatException);
  });

  test('review dates must be actual calendar dates', () {
    final json = approvedFixture(Uint8List.fromList([1, 2, 3]));
    json['review']['reviewed_on'] = '2026-02-31';
    expect(() => parse(json), throwsFormatException);
  });

  test('Dart review digests match the Python canonical Unicode JSON contract',
      () {
    expect(
        contentReviewDigest({
          'title': 'Kuwento ni ñ',
          'pages': [
            {'n': 1, 'content': 'Kaibigan "na"'}
          ],
          'review_status': 'pending_human_language_review'
        }),
        '6ca30a30be1da299d72f37b16e287e689f5141c0d8cd81cae419eb761c4ee63b');
  });

  test('loader rejects artwork modified after its recorded approval', () async {
    final artwork = Uint8List.fromList([1, 2, 3]);
    final bundle = ReviewedFixtureBundle(approvedFixture(artwork), artwork);
    final loader = ContentLoader(bundle: bundle);
    expect(await loader.loadStories(['story_001']), hasLength(1));
    bundle.artwork = Uint8List.fromList([9, 8, 7]);
    await expectLater(loader.loadStories(['story_001']), throwsFormatException);
  });

  test('rejects duplicate or out-of-order page numbers', () {
    final json = source();
    (json['pages'] as List<dynamic>)[1]['page_number'] = 1;
    expect(() => parse(json), throwsFormatException);
  });
  test('rejects vocabulary that references a nonexistent page', () {
    final json = source();
    (json['vocabulary'] as List<dynamic>)[0]['page_number'] = 99;
    expect(() => parse(json), throwsFormatException);
  });
  test('rejects invalid quiz answers instead of silently dropping questions',
      () {
    final json = source();
    json['quiz']['questions'][0]['correct_index'] = 99;
    expect(() => parse(json), throwsFormatException);
  });
  test('missing translation is flagged rather than invented', () {
    final json = source();
    (json['vocabulary'] as List<dynamic>)[0].remove('translation');
    expect(() => parse(json), throwsFormatException);
  });
  for (final path in [
    'https://example.com/cover.png',
    '../cover.png',
    '/cover.png'
  ]) {
    test('rejects nonlocal cover path $path', () {
      final json = source()..['cover'] = path;
      expect(() => parse(json), throwsFormatException);
    });
  }
  test('covers and illustrations decode from the offline Flutter bundle',
      () async {
    const loader = ContentLoader();
    final manifest = await loader.loadManifest();
    final stories = await loader.loadStories(manifest.storyPackages);
    expect(stories.map((story) => story.coverAsset).toSet(), hasLength(10));
    final decoded = <String>{};
    for (final story in stories) {
      expect(story.coverAsset, isNotNull);
      for (final path in [
        story.coverAsset!,
        ...story.pages.map((page) => page.illustrationAsset!)
      ]) {
        if (!decoded.add(path)) continue;
        final bytes = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
        final frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThan(0));
        expect(frame.image.height, greaterThan(0));
        frame.image.dispose();
        codec.dispose();
      }
    }
  });
  test('seeder carries cover paths and valid page links into SQLite', () async {
    final storage = await TestDatabase.openTestDatabase();
    addTearDown(storage.close);
    await ContentSeeder(database: storage.database).seedIfNeeded();
    final repository = LocalStoryRepository(database: storage.database);
    for (final summary in await repository.fetchStories()) {
      expect(summary.coverAsset, startsWith('assets/stories/'));
      final story = (await repository.fetchStoryById(summary.id))!;
      expect(
          story.pages.every((page) => page.illustrationAsset != null), isTrue);
      for (final word in story.vocabularyWords) {
        if (word.pageNumber != null) {
          expect(word.pageNumber, inInclusiveRange(1, story.pages.length));
        }
      }
    }
  });
}
