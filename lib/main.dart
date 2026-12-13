import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/storage/secure_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SecureStore.open();
  runApp(
    ProviderScope(
      overrides: [secureStoreProvider.overrideWithValue(store)],
      child: const WiremitApp(),
    ),
  );
}
