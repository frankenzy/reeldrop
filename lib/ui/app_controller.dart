import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/android_bridge.dart';
import '../data/facebook_session.dart';
import '../domain/download.dart';
import '../domain/video_source.dart';

/// Télécharge les liens reçus, l'un après l'autre, vers la galerie.
class AppController extends ChangeNotifier {
  AppController({
    required this.resolvers,
    required this.downloads,
    required this.history,
    required this.android,
    required this.session,
  });

  final ResolverRegistry resolvers;
  final DownloadRepository downloads;
  final DownloadHistoryRepository history;
  final AndroidBridge android;
  final FacebookSession session;

  List<DownloadRecord> records = [];
  DownloadTask? task;
  bool busy = false;
  bool loggedIn = false;
  String? error;
  String? info;
  final _queue = <String>[];

  int get waiting => _queue.length;

  Future<void> start() async {
    records = await history.list();
    loggedIn = await session.exists;
    notifyListeners();
    await android.listenSharedText(add);
  }

  /// [text] peut contenir une phrase autour du lien, comme un partage Android.
  Future<void> add(String text) async {
    final link = RegExp(r'https?://\S+').firstMatch(text)?.group(0);
    _queue.add(link ?? text);
    notifyListeners();
    if (busy) return;
    busy = true;
    while (_queue.isNotEmpty) {
      final next = _queue.removeAt(0);
      error = info = null;
      task = null;
      notifyListeners();
      try {
        await _download(next);
      } on ResolveException catch (e) {
        error = e.message;
      } catch (e) {
        error = 'Échec : $e';
      }
    }
    busy = false;
    task = null;
    notifyListeners();
  }

  Future<void> _download(String link) async {
    final source = await resolvers.resolve(link);
    final meta = source.metadata;
    if (records.any((r) => r.videoId == meta.id)) {
      info = 'Cette vidéo est déjà téléchargée.';
      return;
    }
    await for (final t in downloads.download(source)) {
      task = t;
      notifyListeners();
    }
    final done = task!;
    if (done.status != DownloadStatus.completed) {
      error = 'Téléchargement interrompu : ${done.error}';
      return;
    }
    final file = File(done.filePath!);
    try {
      final uri = await android.saveVideo(
        file.path,
        'ReelDrop_${file.uri.pathSegments.last}',
      );
      await history.add(
        DownloadRecord(
          videoId: meta.id,
          uri: uri,
          sizeBytes: done.receivedBytes,
          downloadedAt: DateTime.now(),
          title: meta.title,
          author: meta.author,
        ),
      );
    } finally {
      await file.delete();
    }
    records = await history.list();
    info = 'Vidéo enregistrée dans la galerie.';
  }

  Future<void> refreshLogin() async {
    loggedIn = await session.exists;
    notifyListeners();
  }

  Future<void> logOut() async {
    await session.clear();
    loggedIn = false;
    notifyListeners();
  }

  Future<void> delete(DownloadRecord record) async {
    await android.delete(record.uri);
    await history.remove(record.videoId);
    records = await history.list();
    notifyListeners();
  }
}
