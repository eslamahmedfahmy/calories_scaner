import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where a user-supplied secret lives.
///
/// The default implementation uses the platform's own secure storage: the
/// Android keystore, the iOS and macOS keychain, and the browser's encrypted
/// storage on the web build. It is an interface so tests, and any build that
/// has no secure storage, can swap in [InMemorySecretStorage].
abstract class SecretStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureSecretStorage implements SecretStorage {
  final FlutterSecureStorage _storage;

  const SecureSecretStorage([this._storage = const FlutterSecureStorage()]);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// Keeps secrets for the life of the process only. Used by tests, and as the
/// fallback when a platform has no secure storage.
class InMemorySecretStorage implements SecretStorage {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
