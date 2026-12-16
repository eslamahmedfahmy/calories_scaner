import 'package:cal_scanner/core/security/api_key_store.dart';
import 'package:cal_scanner/core/security/secret_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ApiKeyStore store;

  setUp(() {
    store = ApiKeyStore(InMemorySecretStorage());
  });

  test('starts with no key', () async {
    expect(await store.read(), '');
    expect(await store.hasKey(), isFalse);
  });

  test('saves a key trimmed, and reads it back', () async {
    await store.save('  gsk_abc123  ');

    expect(await store.read(), 'gsk_abc123');
    expect(await store.hasKey(), isTrue);
  });

  test('removing the key leaves nothing behind', () async {
    await store.save('gsk_abc123');
    await store.clear();

    expect(await store.hasKey(), isFalse);
  });

  test('saving an empty value removes the key', () async {
    await store.save('gsk_abc123');
    await store.save('   ');

    expect(await store.hasKey(), isFalse);
  });

  test('a masked key keeps the ends and hides the middle', () {
    expect(ApiKeyStore.mask('gsk_1234567890abcdef'), 'gsk_…cdef');
    expect(ApiKeyStore.mask('short'), '•••••');
  });
}
