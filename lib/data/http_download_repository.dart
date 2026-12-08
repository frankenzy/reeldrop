import 'dart:io';

import '../domain/download.dart';
import '../domain/video_source.dart';
import 'mp4_verifier.dart';

class HttpDownloadRepository implements DownloadRepository {
  HttpDownloadRepository(this.directory, {HttpClient? client})
    : _client = client ?? HttpClient();

  final Directory directory;
  final HttpClient _client;

  @override
  Stream<DownloadTask> download(ResolvedVideoSource source) async* {
    final name = source.metadata.id.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    final part = File('${directory.path}/$name.part');
    var received = 0;
    int? total;
    try {
      final request = await _client
          .getUrl(source.fileUrl)
          .timeout(const Duration(seconds: 20));
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      total = response.contentLength < 0 ? null : response.contentLength;
      final sink = part.openWrite();
      try {
        await for (final chunk in response.timeout(
          const Duration(seconds: 30),
        )) {
          sink.add(chunk);
          received += chunk.length;
          yield DownloadTask(
            source: source,
            status: DownloadStatus.running,
            receivedBytes: received,
            totalBytes: total,
          );
        }
      } finally {
        await sink.close();
      }
      yield DownloadTask(
        source: source,
        status: DownloadStatus.verifying,
        receivedBytes: received,
        totalBytes: total,
      );
      if (total != null && received != total) {
        throw HttpException('Fichier incomplet : $received / $total octets');
      }
      await verifyMp4(part);
      final file = await part.rename(
        '${directory.path}/${name.endsWith('.mp4') ? name : '$name.mp4'}',
      );
      yield DownloadTask(
        source: source,
        status: DownloadStatus.completed,
        receivedBytes: received,
        totalBytes: total,
        filePath: file.path,
      );
    } on Exception catch (e) {
      if (await part.exists()) await part.delete();
      yield DownloadTask(
        source: source,
        status: DownloadStatus.failed,
        receivedBytes: received,
        totalBytes: total,
        error: '$e',
      );
    }
  }
}
