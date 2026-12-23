import 'package:app_core/core/session/token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('deleting one session keeps another session token', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const secure = FlutterSecureStorage();
    final main = TokenStorage(secure, namespace: 'main');
    final tracker = TokenStorage(secure, namespace: 'daily_tracker');
    await main.writeAccessToken('main-token');
    await tracker.writeAccessToken('tracker-token');
    await main.deleteAll();
    expect(await main.readAccessToken(), isNull);
    expect(await tracker.readAccessToken(), 'tracker-token');
  });
}
