import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecretService {
  const SecretService();
  static const _storage = FlutterSecureStorage();
  Future<void> save(String key, String value) => _storage.write(key: key, value: value);
  Future<String> read(String key) async => await _storage.read(key: key) ?? '';
  Future<void> clear() => _storage.deleteAll();
}
