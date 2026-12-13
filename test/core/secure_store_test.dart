import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a value survives a restart', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final first = await SecureStore.open();
    expect(first.read('theme'), isNull);

    await first.write('theme', 'dark');
    expect(first.read('theme'), 'dark');

    final afterRestart = await SecureStore.open();
    expect(afterRestart.read('theme'), 'dark');
  });
}
