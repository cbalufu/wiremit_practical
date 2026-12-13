import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

import 'support.dart';

void main() {
  setUpAll(loadPoppins);

  testWidgets('a loading button ignores taps', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      WmButton(label: 'Submit', loading: true, onPressed: () => taps++),
    );
    await tester.tap(find.byType(WmButton));

    expect(taps, 0);
  });

  testWidgets('segments stack at 200% text instead of splitting words', (
    tester,
  ) async {
    Future<void> pumpAt(double scale) => pumpComponent(
      tester,
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: 320,
          child: WmSegmentedControl(
            options: const {0: 'Passport', 1: 'National ID', 2: 'Licence'},
            selected: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    double top(String label) => tester.getTopLeft(find.text(label)).dy;

    await pumpAt(1);
    expect(top('National ID'), top('Passport'));

    await pumpAt(2);
    expect(top('National ID'), greaterThan(top('Passport')));
  });
}
