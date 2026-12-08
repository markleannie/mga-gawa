import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as path;
import 'package:portfolioph/core/utils/file_utils.dart';
import 'account_session.dart';

class ShareService {
  final Future<ShareResult> Function(ShareParams) share;
  ShareService({Future<ShareResult> Function(ShareParams)? share})
    : share = share ?? SharePlus.instance.share;
  Future<void> shareText(String text, {Rect? origin}) async {
    AccountSession.instance.requireUser();
    await share(ShareParams(text: text, sharePositionOrigin: origin));
  }

  Future<void> sharePdf(
    String filePath, {
    required int userId,
    Rect? origin,
  }) async {
    final session = AccountSession.instance;
    session.requireUser(userId);
    final epoch = session.generation;
    final directory = await FileUtils.getAccountDirectory('exports');
    session.check(epoch);
    if (!path.isWithin(
      directory.path,
      path.normalize(path.absolute(filePath)),
    )) {
      throw StateError('This file does not belong to the current account.');
    }
    await share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'application/pdf')],
        sharePositionOrigin: origin,
      ),
    );
  }
}
