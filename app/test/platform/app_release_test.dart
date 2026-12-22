// Seam: the description of a release that the release job writes and the app reads (unit). The
// example is also what test/android-release-manifest.test.ts expects of the job's script.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/updates/app_release.dart';

void main() {
  final example = File('test/fixtures/android-release.json').readAsStringSync();

  String changed(Map<String, Object?> changes) =>
      jsonEncode({...jsonDecode(example) as Map<String, Object?>, ...changes});

  test('reads what the release job writes', () {
    final release = AppRelease.parse(example);
    expect(release.build, 12);
    expect(release.version, '0.1.12');
    expect(
      release.apk.toString(),
      'https://github.com/didi-build/foreman-app/releases/download/v0.1.12/foreman.apk',
    );
    expect(release.bytes, 4);
    expect(release.sha256, startsWith('9f86d081'));
    expect(release.signer, 'c' * 64);
  });

  for (final (name, text) in [
    ('text that is not JSON', 'Not Found'),
    ('another schema', changed({'schema': 2})),
    ('a missing field', changed({'signer': null})),
    ('a build that is not a number', changed({'build': '12'})),
    ('a hash that is not SHA-256', changed({'sha256': 'abc'})),
    (
      'an app from somewhere else',
      changed({'apk': 'https://example.com/foreman.apk'}),
    ),
  ]) {
    test('refuses $name', () {
      expect(() => AppRelease.parse(text), throwsFormatException);
    });
  }
}
