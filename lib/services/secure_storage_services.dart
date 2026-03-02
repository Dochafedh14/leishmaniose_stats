import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A [LocalStorage] implementation backed by [FlutterSecureStorage].
/// Use this to keep the Supabase session stored securely on the device.
class SecureStorageServices extends LocalStorage {
  static const _sessionKey = 'supabase_session';
  static const _storage = FlutterSecureStorage();

  const SecureStorageServices();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async {
    final value = await _storage.read(key: _sessionKey);
    return value != null;
  }

  @override
  Future<String?> accessToken() async {
    return await _storage.read(key: _sessionKey);
  }

  @override
  Future<void> removePersistedSession() async {
    await _storage.delete(key: _sessionKey);
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    await _storage.write(key: _sessionKey, value: persistSessionString);
  }
}

/// Helper for persisting login credentials (email/password) separately.
class SharedPreferencesServices {
  static Future<void> saveLogin(String email, String password) async {
    const storage = FlutterSecureStorage();
    await storage.write(key: 'email', value: email);
    await storage.write(key: 'password', value: password);
  }

  static Future<void> removeLogin() async {
    const storage = FlutterSecureStorage();
    await storage.delete(key: 'email');
    await storage.delete(key: 'password');
  }

  static Future<Map<String, dynamic>> persistLoginCredentials() async {
    const storage = FlutterSecureStorage();
    final email = await storage.read(key: 'email');
    final password = await storage.read(key: 'password');
    return {'email': email, 'password': password};
  }
}
