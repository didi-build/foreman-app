import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_flutter_trial/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the pop-out chat answers what you type', (tester) async {
    await tester.pumpWidget(const TrialApp(home: MiniChat()));
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(find.text('I got "hello".'), findsOneWidget);
  });
}
