import 'package:portfolioph/data/services/account_session.dart';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

abstract final class FileUtils {
  static const Uuid _uuid = Uuid();

  static Future<Directory> getProjectsImageDirectory() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final imageDir = Directory(
      path.join(
        baseDir.path,
        'projects',
        'images',
        'account-${AccountSession.instance.requireUser()}',
      ),
    );
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }

  static Future<Directory> getCertificatesImageDirectory() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final imageDir = Directory(
      path.join(
        baseDir.path,
        'certifications',
        'images',
        'account-${AccountSession.instance.requireUser()}',
      ),
    );
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    return imageDir;
  }

  static Future<Directory> getAccountDirectory(String category) async {
    final userId = AccountSession.instance.requireUser();
    if (!['avatars', 'exports'].contains(category)) {
      throw ArgumentError('Unsupported file category.');
    }
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(
      path.join(root.path, category, 'account-$userId'),
    );
    await directory.create(recursive: true);
    return directory;
  }

  static String generateUniqueFilename({required String extension}) {
    final safeExtension = extension.startsWith('.')
        ? extension.toLowerCase()
        : '.${extension.toLowerCase()}';

    return '${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4()}$safeExtension';
  }

  static String fileExtension(String filePath) {
    final ext = path.extension(filePath).trim();
    return ext.isEmpty ? '.jpg' : ext;
  }
}
