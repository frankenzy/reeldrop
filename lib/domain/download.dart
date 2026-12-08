import 'video_source.dart';

enum DownloadStatus { running, verifying, completed, failed }

/// État d'un téléchargement à un instant donné.
class DownloadTask {
  const DownloadTask({
    required this.source,
    required this.status,
    this.receivedBytes = 0,
    this.totalBytes,
    this.filePath,
    this.error,
  });

  final ResolvedVideoSource source;
  final DownloadStatus status;
  final int receivedBytes;
  final int? totalBytes;
  final String? filePath;
  final String? error;
}

abstract interface class DownloadRepository {
  /// Émet la progression, puis un état terminal (`completed` ou `failed`).
  Stream<DownloadTask> download(ResolvedVideoSource source);
}

class DownloadRecord {
  const DownloadRecord({
    required this.videoId,
    required this.uri,
    required this.sizeBytes,
    required this.downloadedAt,
    this.title,
    this.author,
  });

  final String videoId;

  /// Adresse de la vidéo dans la galerie Android.
  final String uri;
  final int sizeBytes;
  final DateTime downloadedAt;
  final String? title;
  final String? author;
}

abstract interface class DownloadHistoryRepository {
  /// Du plus récent au plus ancien.
  Future<List<DownloadRecord>> list();
  Future<void> add(DownloadRecord record);
  Future<void> remove(String videoId);
}
