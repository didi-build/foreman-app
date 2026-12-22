import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests draw with the app's own typeface, so the image tests show what Didi sees.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['Nunito', 'NunitoExt']) {
    final font = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/$family.ttf'));
    await font.load();
  }
  await testMain();
}
