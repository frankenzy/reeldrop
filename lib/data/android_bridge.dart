import 'package:flutter/services.dart';

/// Fonctions Android : partage entrant et galerie (dossier Movies/ReelDrop).
class AndroidBridge {
  static const _channel = MethodChannel('reeldrop/android');

  /// Texte reçu au lancement, puis à chaque nouveau partage.
  Future<void> listenSharedText(void Function(String) onText) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'sharedText') onText(call.arguments as String);
    });
    final initial = await _channel.invokeMethod<String>('takeSharedText');
    if (initial != null) onText(initial);
  }

  Future<String> saveVideo(String path, String name) async => (await _channel
      .invokeMethod<String>('saveVideo', {'path': path, 'name': name}))!;

  Future<Uint8List?> thumbnail(String uri) =>
      _channel.invokeMethod<Uint8List>('thumbnail', uri);

  Future<void> delete(String uri) => _channel.invokeMethod('delete', uri);

  Future<void> share(String uri) => _channel.invokeMethod('share', uri);

  /// Cookies du compte connecté dans la page Facebook, au format en-tête HTTP.
  Future<String?> facebookCookies() => _channel.invokeMethod('facebookCookies');
}
