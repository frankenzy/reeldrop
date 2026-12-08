import 'dart:convert';
import 'dart:io';

import '../domain/download.dart';

/// Historique dans un fichier JSON, remplacé d'un bloc à chaque écriture.
class JsonDownloadHistoryRepository implements DownloadHistoryRepository {
  JsonDownloadHistoryRepository(this.file);

  final File file;

  @override
  Future<List<DownloadRecord>> list() async {
    if (!await file.exists()) return [];
    final items = jsonDecode(await file.readAsString()) as List;
    return [
      for (final Map<String, dynamic> m in items.cast())
        DownloadRecord(
          videoId: m['videoId'] as String,
          uri: m['uri'] as String,
          sizeBytes: m['sizeBytes'] as int,
          downloadedAt: DateTime.parse(m['downloadedAt'] as String),
          title: m['title'] as String?,
          author: m['author'] as String?,
        ),
    ];
  }

  @override
  Future<void> add(DownloadRecord record) async {
    final others = (await list()).where((r) => r.videoId != record.videoId);
    await _write([record, ...others]);
  }

  @override
  Future<void> remove(String videoId) async =>
      _write((await list()).where((r) => r.videoId != videoId));

  Future<void> _write(Iterable<DownloadRecord> records) async {
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(
      jsonEncode([
        for (final r in records)
          {
            'videoId': r.videoId,
            'uri': r.uri,
            'sizeBytes': r.sizeBytes,
            'downloadedAt': r.downloadedAt.toIso8601String(),
            'title': r.title,
            'author': r.author,
          },
      ]),
      flush: true,
    );
    await temp.rename(file.path);
  }
}
