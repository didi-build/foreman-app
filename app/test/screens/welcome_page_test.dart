// Seam: the first screen as Didi sees it (widget and image).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/app.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_updates.dart';
import '../support/screen_images.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('looks right in ${brightness.name}', (tester) async {
      usePhone(tester, brightness: brightness);
      await tester.pumpWidget(
        ForemanApp(updates: FakeUpdates()..offer = release()),
      );
      await tester.pumpAndSettle();
      await expectScreen(tester, 'welcome-${brightness.name}');
    });
  }

  testWidgets('fits at double text size', (tester) async {
    usePhone(tester, textScale: 2);
    await tester.pumpWidget(
      ForemanApp(updates: FakeUpdates()..offer = release()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Quality'), findsOneWidget);
  });
}
