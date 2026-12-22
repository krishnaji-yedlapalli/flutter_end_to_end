import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage(this.storage, {required this.namespace});
  final FlutterSecureStorage storage;
  final String namespace;
  String get _access => '$namespace.access_token';
  String get _refresh => '$namespace.refresh_token';

  Future<String?> readAccessToken() => _readWithLegacy(_access, 'access_token');
  Future<String?> readRefreshToken() => _readWithLegacy(_refresh, 'refresh_token');
  Future<void> writeAccessToken(String token) => storage.write(key: _access, value: token);
  Future<void> writeRefreshToken(String token) => storage.write(key: _refresh, value: token);
  Future<void> deleteAccessToken() => storage.delete(key: _access);
  Future<void> deleteRefreshToken() => storage.delete(key: _refresh);

  Future<String?> _readWithLegacy(String key, String legacyKey) async {
    final current = await storage.read(key: key);
    if (current != null || namespace != 'main') return current;
    final legacy = await storage.read(key: legacyKey);
    if (legacy == null) return null;
    await storage.write(key: key, value: legacy);
    await storage.delete(key: legacyKey);
    return legacy;
  }
  Future<void> deleteAll() async {
    await deleteAccessToken();
    await deleteRefreshToken();
  }
}
