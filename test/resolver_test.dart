import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reeldrop/data/mp4_verifier.dart';
import 'package:reeldrop/domain/video_source.dart';
import 'package:reeldrop/providers/direct_url_provider.dart';
import 'package:reeldrop/providers/facebook_provider.dart';

String page(String json) =>
    '<script type="application/json" data-sjs>$json</script>';

String video(String id, {String host = 'video.x.fbcdn.net'}) =>
    '{"id":"$id","browser_native_hd_url":"https:\\/\\/$host\\/$id.mp4"}';

Matcher failsWith(ResolveFailure f) =>
    throwsA(isA<ResolveException>().having((e) => e.failure, 'failure', f));

void main() {
  final fb = FacebookProvider();

  test('choisit le Reel demandé, pas un Reel recommandé', () {
    final html = page(
      '{"feed":[${video('99999999')}],"v":${video('12345678')}}',
    );
    expect(fb.parse(html, '12345678').fileUrl.path, '/12345678.mp4');
  });

  test('erreur explicite si seul un autre Reel est présent', () {
    expect(
      () => fb.parse(page(video('99999999')), '12345678'),
      failsWith(ResolveFailure.formatChanged),
    );
  });

  test('erreur explicite sans vidéo, ou hors du CDN Facebook', () {
    expect(
      () => fb.parse('<html></html>', '12345678'),
      failsWith(ResolveFailure.notAccessible),
    );
    expect(
      () => fb.parse(page(video('12345678', host: 'evil.example')), '12345678'),
      failsWith(ResolveFailure.formatChanged),
    );
  });

  test('reconnaît les formes de liens Facebook', () {
    for (final link in [
      'https://www.facebook.com/share/r/1AbCdEf/',
      'https://fb.watch/abc123/',
      'https://www.facebook.com/watch/?v=12345678',
      'https://www.facebook.com/nasa/videos/un-titre/12345678/',
    ]) {
      expect(fb.supports(Uri.parse(link)), isTrue, reason: link);
    }
    expect(fb.supports(Uri.parse('https://www.facebook.com/nasa')), isFalse);
    expect(
      FacebookProvider.canonicalId(
        '<link rel="canonical" href="https://web.facebook.com/nasa/videos/t/12345678/" />',
      ),
      '12345678',
    );
  });

  test('lit auteur et légende du bon Reel', () {
    String story(String id, String name) =>
        '{"message":{"text":"texte $name"},"short_form_video_context":'
        '{"playback_video":${video(id)},"video_owner":{"name":"$name"}}}';
    final meta = fb
        .parse(
          page('[${story('99999999', 'Autre')},${story('12345678', 'NASA')}]'),
          '12345678',
        )
        .metadata;
    expect((meta.author, meta.title), ('NASA', 'texte NASA'));
  });

  test('validation des URL', () async {
    final registry = ResolverRegistry([fb, const DirectUrlProvider()]);
    await expectLater(
      registry.resolve('pas une url'),
      failsWith(ResolveFailure.invalidUrl),
    );
    await expectLater(
      registry.resolve('http://www.facebook.com/reel/12345678'),
      failsWith(ResolveFailure.invalidUrl),
    );
    await expectLater(
      registry.resolve('https://facebook.com.evil.example/reel/12345678'),
      failsWith(ResolveFailure.unsupportedUrl),
    );
    expect(
      fb.supports(Uri.parse('https://m.facebook.com/reel/12345678/?a=b')),
      isTrue,
    );
  });

  test('MP4 complet accepté, tronqué refusé', () async {
    final dir = await Directory.systemTemp.createTemp('mp4');
    addTearDown(() => dir.delete(recursive: true));
    List<int> box(String type, int payload) => [
      ...(ByteData(4)..setUint32(0, 8 + payload)).buffer.asUint8List(),
      ...type.codeUnits,
      ...List.filled(payload, 0),
    ];
    final bytes = [...box('ftyp', 8), ...box('moov', 20), ...box('mdat', 50)];
    final f = File('${dir.path}/a.mp4');
    await f.writeAsBytes(bytes);
    expect(await verifyMp4(f), ['ftyp', 'moov', 'mdat']);
    await f.writeAsBytes(bytes.sublist(0, bytes.length - 1));
    await expectLater(verifyMp4(f), throwsFormatException);
  });
}
