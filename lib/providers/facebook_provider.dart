import 'dart:convert';
import 'dart:io';

import '../domain/video_source.dart';

class FacebookProvider implements VideoSourceResolver {
  FacebookProvider({HttpClient? client, this.cookieHeader})
    : _client = client ?? HttpClient();

  static const userAgent = 'ReelDrop/1.0';
  static final _sharePath = RegExp(r'^/share/(r/|v/)?[\w-]+/?$');
  static final _idPath = RegExp(r'/(?:reel|videos(?:/[^/]+)?)/(\d{8,20})/?$');
  static final _canonical = RegExp(r'<link rel="canonical" href="([^"]+)"');
  static final _jsonScript = RegExp(
    r'<script type="application/json"[^>]*>(.*?)</script>',
    dotAll: true,
  );

  final HttpClient _client;

  final Future<String?> Function()? cookieHeader;

  @override
  String get id => 'facebook';

  static bool _isFacebook(Uri url) =>
      url.host == 'facebook.com' || url.host.endsWith('.facebook.com');

  static String? videoIdOf(Uri url) {
    if (!_isFacebook(url)) return null;
    final inPath = _idPath.firstMatch(url.path)?.group(1);
    if (inPath != null) return inPath;
    final v = url.queryParameters['v'];
    return url.path.startsWith('/watch') &&
            v != null &&
            RegExp(r'^\d{8,20}$').hasMatch(v)
        ? v
        : null;
  }

  @override
  bool supports(Uri url) =>
      videoIdOf(url) != null ||
      (_isFacebook(url) && _sharePath.hasMatch(url.path)) ||
      (url.host == 'fb.watch' && url.path.length > 1);

  @override
  Future<ResolvedVideoSource> resolve(Uri url) async {
    final knownId = videoIdOf(url);
    var page = knownId != null
        ? Uri.https('www.facebook.com', '/reel/$knownId')
        : url;
    final cookies = await cookieHeader?.call();
    final String html;
    try {
      final request = await _client
          .getUrl(page)
          .timeout(const Duration(seconds: 20));
      request.headers
        ..set(HttpHeaders.userAgentHeader, userAgent)
        ..set(HttpHeaders.acceptHeader, 'text/html,application/xhtml+xml')
        ..set(HttpHeaders.acceptLanguageHeader, 'en-US,en')
        ..set('Sec-Fetch-Mode', 'navigate');
      if (cookies != null) {
        request.headers.set(HttpHeaders.cookieHeader, cookies);
      }
      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );
      for (final redirect in response.redirects) {
        page = page.resolveUri(redirect.location);
      }
      html = await response
          .transform(const Utf8Decoder(allowMalformed: true))
          .join()
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        throw ResolveException(
          ResolveFailure.notAccessible,
          'Facebook a refusé la demande (HTTP ${response.statusCode}).',
        );
      }
    } on ResolveException {
      rethrow;
    } on Exception {
      throw const ResolveException(
        ResolveFailure.network,
        'Facebook est injoignable. Vérifiez la connexion puis réessayez.',
      );
    }
    final videoId = knownId ?? videoIdOf(page) ?? canonicalId(html);
    if (videoId == null) {
      throw const ResolveException(
        ResolveFailure.notAccessible,
        'Ce lien ne mène pas à une vidéo publique.',
      );
    }
    return parse(html, videoId);
  }

  static String? canonicalId(String html) {
    final href = _canonical.firstMatch(html)?.group(1);
    final url = href == null ? null : Uri.tryParse(href);
    return url == null ? null : videoIdOf(url);
  }

  ResolvedVideoSource parse(String html, String videoId) {
    Map<String, dynamic>? delivery;
    int? durationMs;
    String? author;
    String? title;

    void walk(Object? node) {
      if (node is Map<String, dynamic>) {
        if (node['id'] == videoId) {
          if (node['browser_native_hd_url'] != null ||
              node['browser_native_sd_url'] != null) {
            delivery ??= node;
          }
          final ms = node['playable_duration_in_ms'];
          if (ms is int) durationMs ??= ms;
        }
        if (node['short_form_video_context']
            case {
              'playback_video': {'id': final Object id},
              'video_owner': {'name': final String name},
            }
            when id == videoId) {
          author ??= name;
          if (node['message'] case {'text': final String text}) title ??= text;
        }
        node.values.forEach(walk);
      } else if (node is List) {
        node.forEach(walk);
      }
    }

    var sawAnyVideo = false;
    for (final match in _jsonScript.allMatches(html)) {
      final body = match.group(1)!;
      if (!body.contains('browser_native_')) continue;
      sawAnyVideo = true;
      try {
        walk(jsonDecode(body));
      } on FormatException {
        continue;
      }
      if (delivery != null) break;
    }

    final found = delivery;
    if (found == null) {
      throw ResolveException(
        sawAnyVideo
            ? ResolveFailure.formatChanged
            : ResolveFailure.notAccessible,
        sawAnyVideo
            ? 'Vidéo introuvable dans la page. Facebook a peut-être changé son site.'
            : 'Vidéo non accessible : privée, supprimée ou réservée. '
                  'Connectez-vous à votre compte pour vos vidéos privées.',
      );
    }

    final hd = found['browser_native_hd_url'] as String?;
    final file = Uri.parse(hd ?? found['browser_native_sd_url'] as String);
    if (file.scheme != 'https' || !file.host.endsWith('.fbcdn.net')) {
      throw ResolveException(
        ResolveFailure.formatChanged,
        'Hôte vidéo inattendu : ${file.host}',
      );
    }
    return ResolvedVideoSource(
      fileUrl: file,
      providerId: id,
      quality: hd != null ? 'hd' : 'sd',
      metadata: VideoMetadata(
        id: videoId,
        title: title,
        author: author,
        duration: durationMs == null
            ? null
            : Duration(milliseconds: durationMs!),
      ),
    );
  }
}
