import '../domain/video_source.dart';

class DirectUrlProvider implements VideoSourceResolver {
  const DirectUrlProvider();

  @override
  String get id => 'direct_url';

  @override
  bool supports(Uri url) => url.path.toLowerCase().endsWith('.mp4');

  @override
  Future<ResolvedVideoSource> resolve(Uri url) async => ResolvedVideoSource(
    fileUrl: url,
    providerId: id,
    metadata: VideoMetadata(id: url.pathSegments.last),
  );
}
