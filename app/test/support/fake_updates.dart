import 'dart:async';

import 'package:foreman_app/platform/updates/app_release.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';

AppRelease release({int build = 7}) => AppRelease(
  build: build,
  version: '0.1.$build',
  apk: Uri.parse(
    'https://github.com/didi-build/foreman-app/releases/download/v0.1.$build/foreman.apk',
  ),
  bytes: 15700000,
  sha256: 'a' * 64,
  signer: 'b' * 64,
);

/// Updates a test decides: what is on offer, and how the install goes.
class FakeUpdates implements AppUpdates {
  AppRelease? offer;
  bool noSignal = false;
  bool sameSigner = true;
  int checks = 0;

  /// Why an install fails, when it does.
  UpdateFailureReason? failure;
  final installed = <int>[];
  final openedInBrowser = <int>[];

  /// Set by a test to hold the download open and to report its progress.
  Completer<void>? download;
  late void Function(double) progress;

  @override
  Future<AppRelease?> newer() async {
    checks++;
    if (noSignal) throw Exception('no signal');
    return offer;
  }

  @override
  Future<bool> installsOver(AppRelease release) async => sameSigner;

  @override
  Future<void> install(
    AppRelease release, {
    required void Function(double) onProgress,
  }) async {
    progress = onProgress;
    await download?.future;
    if (failure case final failure?) throw UpdateFailure(failure);
    installed.add(release.build);
  }

  @override
  Future<void> openInBrowser(AppRelease release) async =>
      openedInBrowser.add(release.build);
}
