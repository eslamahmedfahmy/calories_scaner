import 'secret_storage.dart';

/// The user's own Groq API key.
///
/// The app ships with no key. A key compiled in with
/// `--dart-define=GROQ_API_KEY=...` still works as a fallback for the author's
/// own builds, but anyone else adds their own key in Settings. The key is only
/// ever sent to Groq, in the request that needs it.
class ApiKeyStore {
  static const String storageKey = 'groq_api_key';

  final SecretStorage _storage;

  const ApiKeyStore(this._storage);

  Future<String> read() async =>
      (await _storage.read(storageKey))?.trim() ?? '';

  Future<bool> hasKey() async => (await read()).isNotEmpty;

  Future<void> save(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await clear();
      return;
    }
    await _storage.write(storageKey, trimmed);
  }

  Future<void> clear() => _storage.delete(storageKey);

  /// `gsk_…9z8y`: enough to recognise a key without showing it.
  static String mask(String key) {
    final trimmed = key.trim();
    if (trimmed.length <= 10) return '•' * trimmed.length;
    return '${trimmed.substring(0, 4)}…${trimmed.substring(trimmed.length - 4)}';
  }
}
