import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The phone every screen is designed for (design/BRIEF.md section 5).
const phone = Size(375, 812);

/// Sets the test window to a phone with the given settings, and still characters.
void usePhone(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
  double keyboard = 0,
}) {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = phone * 2
    ..viewInsets = FakeViewPadding(bottom: keyboard * 2);
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
}

/// Compares the whole screen with `test/images/<name>.png`. Make the images again with
/// `flutter test --update-goldens`, and look at every one that changed.
Future<void> expectScreen(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('../images/$name.png'),
);

/// Everything that takes a tap has a label and is at least 44 pixels each way.
Future<void> expectTappable(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(
    tester,
    meetsGuideline(
      const MinimumTapTargetGuideline(size: Size.square(44), link: ''),
    ),
  );
}
