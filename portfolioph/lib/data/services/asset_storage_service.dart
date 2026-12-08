import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:portfolioph/core/utils/file_utils.dart';
import 'account_session.dart';

class AssetStorageService {
  Future<String> store(
    XFile file, {
    required String category,
    required int maxBytes,
  }) async {
    final session = AccountSession.instance;
    session.requireUser();
    final epoch = session.generation;
    final bytes = await file.readAsBytes();
    session.check(epoch);
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw StateError(
        'Choose an image smaller than ${(maxBytes / 1000).round()} KB.',
      );
    }
    final ext = path.extension(file.name).toLowerCase();
    if (!['.jpg', '.jpeg', '.png', '.webp'].contains(ext)) {
      throw StateError('Choose a JPEG, PNG, or WebP image.');
    }
    if (kIsWeb) {
      return 'data:${ext == '.png'
          ? 'image/png'
          : ext == '.webp'
          ? 'image/webp'
          : 'image/jpeg'};base64,${base64Encode(bytes)}';
    }
    final directory = category == 'projects'
        ? await FileUtils.getProjectsImageDirectory()
        : category == 'certifications'
        ? await FileUtils.getCertificatesImageDirectory()
        : await FileUtils.getAccountDirectory('avatars');
    session.check(epoch);
    final destination = File(
      path.join(
        directory.path,
        FileUtils.generateUniqueFilename(extension: ext),
      ),
    );
    await destination.writeAsBytes(bytes, flush: true);
    session.check(epoch);
    return destination.path;
  }

  /// Files saved by older versions remain readable. Cleanup is allowed only
  /// inside the active account's managed directory; legacy files are retained.
  Future<void> deleteManaged(
    String imagePath, {
    required String category,
  }) async {
    if (kIsWeb || imagePath.startsWith('data:')) {
      return;
    }
    final epoch = AccountSession.instance.generation;
    final directory = category == 'projects'
        ? await FileUtils.getProjectsImageDirectory()
        : await FileUtils.getCertificatesImageDirectory();
    AccountSession.instance.check(epoch);
    final normalized = path.normalize(path.absolute(imagePath));
    if (!path.isWithin(directory.path, normalized)) {
      return;
    }
    final file = File(normalized);
    if (await file.exists()) {
      AccountSession.instance.check(epoch);
      await file.delete();
    }
  }
}
