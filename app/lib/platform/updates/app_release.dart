import 'dart:convert';

import 'package:flutter/foundation.dart';

/// One released version of the Android app, as the release job describes it in `android.json`
/// (scripts/android-release-manifest.mjs writes it).
@immutable
class AppRelease {
  const AppRelease({
    required this.build,
    required this.version,
    required this.apk,
    required this.bytes,
    required this.sha256,
    required this.signer,
  });

  /// Reads `android.json`. Throws a [FormatException] for anything else, and for an app that is
  /// not one of this project's own releases.
  factory AppRelease.parse(String text) {
    final json = jsonDecode(text);
    if (json
        case {
          'schema': 1,
          'build': final int build,
          'version': final String version,
          'apk': final String apk,
          'bytes': final int bytes,
          'sha256': final String sha256,
          'signer': final String signer,
        }
        when build > 0 &&
            bytes > 0 &&
            _hash.hasMatch(sha256) &&
            _hash.hasMatch(signer)) {
      if (!apk.startsWith(_releases)) {
        throw const FormatException(
          'The app is not at this project\'s releases',
        );
      }
      return AppRelease(
        build: build,
        version: version,
        apk: Uri.parse(apk),
        bytes: bytes,
        sha256: sha256,
        signer: signer,
      );
    }
    throw const FormatException('Not a release of the app');
  }

  static const _releases =
      'https://github.com/didi-build/foreman-app/releases/download/';
  static final _hash = RegExp(r'^[0-9a-f]{64}$');

  /// Where the newest release's description always is.
  static final latest = Uri.parse(
    'https://github.com/didi-build/foreman-app/releases/latest/download/android.json',
  );

  /// Goes up with every release; Android installs only a higher one over the app.
  final int build;
  final String version;
  final Uri apk;
  final int bytes;
  final String sha256;

  /// The SHA-256 of the certificate the app is signed with. Android refuses to install a version
  /// with another signer over the app.
  final String signer;
}
