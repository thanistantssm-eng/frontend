import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const _tokenKey = 'whileaway_session_token';
  static const _pinKey = 'whileaway_app_pin';
  static const _lockKey = 'whileaway_lock_enabled';
  static const _lockDelayKey = 'whileaway_lock_delay_seconds';
  static const _bootstrapCacheKey = 'whileaway_safe_bootstrap_cache';

  const SecureStore();

  FlutterSecureStorage get _storage => const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );

  Future<String?> readToken() => _storage.read(key: _tokenKey);
  Future<void> writeToken(String token) => _storage.write(key: _tokenKey, value: token);
  Future<void> clearToken() => _storage.delete(key: _tokenKey);

  Future<String?> readPin() => _storage.read(key: _pinKey);
  Future<void> writePin(String pin) => _storage.write(key: _pinKey, value: pin);
  Future<void> clearPin() => _storage.delete(key: _pinKey);

  Future<bool> isLockEnabled() async => (await _storage.read(key: _lockKey)) == 'true';
  Future<void> setLockEnabled(bool value) =>
      _storage.write(key: _lockKey, value: value ? 'true' : 'false');

  Future<int> readLockDelaySeconds() async =>
      int.tryParse(await _storage.read(key: _lockDelayKey) ?? '') ?? 0;
  Future<void> writeLockDelaySeconds(int seconds) =>
      _storage.write(key: _lockDelayKey, value: '$seconds');

  Future<String?> readBootstrapCache() => _storage.read(key: _bootstrapCacheKey);
  Future<void> writeBootstrapCache(String json) =>
      _storage.write(key: _bootstrapCacheKey, value: json);
  Future<void> clearBootstrapCache() => _storage.delete(key: _bootstrapCacheKey);
}
