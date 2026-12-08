import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Cookies de session Facebook de l'utilisateur, chiffrés par Android et
/// conservés uniquement sur cet appareil. Jamais inclus dans l'APK partagé.
class FacebookSession {
  const FacebookSession([this._store = const FlutterSecureStorage()]);

  static const _key = 'facebook_cookies';
  final FlutterSecureStorage _store;

  Future<String?> cookieHeader() => _store.read(key: _key);
  Future<bool> get exists async => await cookieHeader() != null;
  Future<void> save(String header) => _store.write(key: _key, value: header);
  Future<void> clear() => _store.delete(key: _key);
}
