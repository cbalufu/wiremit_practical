import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/tokens.dart';

/// Tests use a blocky stand-in font by default, which is wider than Poppins.
Future<void> loadPoppins() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('packages/wm_ui/Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final bytes = File('fonts/Poppins-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: WmTheme.light,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  ),
);
