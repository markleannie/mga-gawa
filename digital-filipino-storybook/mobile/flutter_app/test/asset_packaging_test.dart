import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the offline packaging contract.
///
/// Flutter only bundles files directly inside a directory listed in
/// `pubspec.yaml`, so a new story package that nobody registered would load in
/// tests on disk but fail on a real device. These tests make that a build
/// failure instead of a runtime surprise.
void main() {
  late String pubspec;

  setUpAll(() {
    pubspec = File('pubspec.yaml').readAsStringSync();
  });

  /// Returns the asset paths declared under the `assets:` key.
  List<String> declaredAssets() {
    final lines = pubspec.split('\n');
    final start = lines.indexWhere((line) => line.trim() == 'assets:');
    expect(start, isNot(-1), reason: 'pubspec.yaml must declare assets:');

    final assets = <String>[];
    for (final line in lines.skip(start + 1)) {
      if (line.trim().isEmpty) break;
      final entry = line.trim();
      if (!entry.startsWith('- ')) continue;
      assets.add(
        entry.substring(2).trim().replaceAll(RegExp('[^a-zA-Z0-9_./-]'), ''),
      );
    }
    return assets;
  }

  test('the manifest is bundled', () {
    expect(
      declaredAssets(),
      contains('assets/stories/manifest.json'),
    );
  });

  test('every story package on disk is declared as an asset', () {
    final manifest = File('assets/stories/manifest.json').readAsStringSync();
    // Package directories are named story_NNN, so they can be matched without
    // decoding the manifest.
    final packagesOnDisk = Directory('assets/stories')
        .listSync()
        .whereType<Directory>()
        .map((directory) => '${directory.path}/')
        .toList();

    expect(packagesOnDisk, hasLength(10));
    expect(manifest, contains('story_001'));

    final assets = declaredAssets();
    for (final package in packagesOnDisk) {
      expect(
        assets,
        contains(package),
        reason: '$package must be declared in pubspec.yaml to be bundled',
      );
    }
  });

  test('no asset path points at a file that does not exist', () {
    for (final asset in declaredAssets()) {
      final path = asset.endsWith('/')
          ? Directory(asset)
          : File(asset) as FileSystemEntity;
      expect(path.existsSync(), isTrue, reason: '$asset does not exist');
    }
  });

  test('no remote URLs are declared as assets', () {
    for (final asset in declaredAssets()) {
      expect(asset, isNot(contains('http')));
    }
  });
}
