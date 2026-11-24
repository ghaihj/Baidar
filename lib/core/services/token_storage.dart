import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  final FlutterSecureStorage storage;
  TokenStorage(this.storage);

  static const keytok = 'auth_token';

  Future<void> saveUserId(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', id);
  }

  Future<int?> readUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<void> save(String token) => storage.write(key: keytok, value: token);
  Future<String?> read() => storage.read(key: keytok);
  Future<void> clear() => storage.delete(key: keytok);
  Future<void> clearToken() async {
    await storage.delete(key: keytok);
  }
}
