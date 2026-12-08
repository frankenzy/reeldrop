import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reeldrop/data/json_download_history_repository.dart';
import 'package:reeldrop/domain/download.dart';

void main() {
  test('historique relu après redémarrage, plus récent en premier', () async {
    final dir = await Directory.systemTemp.createTemp('history');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/h.json');
    DownloadRecord record(String id) => DownloadRecord(
      videoId: id,
      uri: 'content://$id',
      sizeBytes: 1,
      downloadedAt: DateTime(2026, 12, 4),
      author: 'É',
    );
    final repo = JsonDownloadHistoryRepository(file);
    await repo.add(record('a'));
    await repo.add(record('b'));
    await repo.add(record('a'));
    final reread = await JsonDownloadHistoryRepository(file).list();
    expect(reread.map((r) => r.videoId), ['a', 'b']);
    expect(reread.first.author, 'É');
    await repo.remove('a');
    expect((await repo.list()).single.videoId, 'b');
  });
}
