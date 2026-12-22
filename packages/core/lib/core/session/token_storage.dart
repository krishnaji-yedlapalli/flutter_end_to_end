import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage(this.storage, {required this.namespace});
  final FlutterSecureStorage storage;
  final String namespace;
  String get _access => '$namespace.access_token';
  String get _refresh => '$namespace.refresh_token';

  Future<String?> readAccessToken() => storage.read(key: _access);
  Future<String?> readRefreshToken() => storage.read(key: _refresh);
  Future<void> writeAccessToken(String token) => storage.write(key: _access, value: token);
  Future<void> writeRefreshToken(String token) => storage.write(key: _refresh, value: token);
  Future<void> deleteAccessToken() => storage.delete(key: _access);
  Future<void> deleteRefreshToken() => storage.delete(key: _refresh);
  Future<void> deleteAll() async {
    await deleteAccessToken();
    await deleteRefreshToken();
  }
}
