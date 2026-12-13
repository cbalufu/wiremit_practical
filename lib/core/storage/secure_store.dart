import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small values kept in the Keychain or Keystore between launches.
///
/// Everything is read once at startup, so a remembered choice such as a hidden
/// balance applies to the first frame instead of flashing the balance first.
class SecureStore {
  SecureStore._(this._storage, this._values);

  static Future<SecureStore> open() async {
    const storage = FlutterSecureStorage();
    try {
      return SecureStore._(storage, {...await storage.readAll()});
    } on PlatformException {
      // Unreadable storage costs the person their settings, not the app.
      return SecureStore._(storage, {});
    }
  }

  final FlutterSecureStorage _storage;
  final Map<String, String> _values;

  String? read(String key) => _values[key];

  Future<void> write(String key, String value) {
    _values[key] = value;
    return _storage.write(key: key, value: value);
  }
}

/// Opened in `main` before the first frame.
final secureStoreProvider = Provider<SecureStore>(
  (ref) => throw StateError('Override secureStoreProvider with an open store'),
);
