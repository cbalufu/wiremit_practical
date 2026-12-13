import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wire/app.dart';

void main() {
  testWidgets('the component gallery opens from the app', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WiremitApp()));
    await tester.tap(find.text('Component gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Components'), findsOneWidget);
  });
}
