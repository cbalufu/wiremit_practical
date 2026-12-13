import 'package:flutter_test/flutter_test.dart';
import 'package:wire/main.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Wiremit'), findsOneWidget);
  });
}
