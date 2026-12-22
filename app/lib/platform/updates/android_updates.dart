import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:foreman_app/platform/updates/app_release.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:http/http.dart' as http;

/// Finds new versions in the project's GitHub releases and hands them to Android to install.
class AndroidUpdates implements AppUpdates {
  AndroidUpdates({required this._http, this._device = const UpdateDevice()});

  static const _quiet = Duration(seconds: 20);

  final http.Client _http;
  final UpdateDevice _device;

  @override
  Future<AppRelease?> newer() async {
    final answer = await _http.get(AppRelease.latest).timeout(_quiet);
    if (answer.statusCode != HttpStatus.ok) return null;
    final release = AppRelease.parse(answer.body);
    return release.build > await _device.installedBuild() ? release : null;
  }

  @override
  Future<bool> installsOver(AppRelease release) async =>
      release.signer == await _device.signer();

  @override
  Future<void> install(
    AppRelease release, {
    required void Function(double) onProgress,
  }) async {
    final File file;
    try {
      file = File('${await _device.updatesFolder()}/foreman.apk');
      if (!await _isIntact(file, release)) {
        await _download(release, file, onProgress);
      }
    } on Exception {
      throw const UpdateFailure(UpdateFailureReason.download);
    }
    if (!await _isIntact(file, release)) {
      await file.delete();
      throw const UpdateFailure(UpdateFailureReason.damaged);
    }
    onProgress(1);
    try {
      await _device.openInstaller(file.path);
    } on PlatformException {
      throw const UpdateFailure(UpdateFailureReason.installer);
    }
  }

  @override
  Future<void> openInBrowser(AppRelease release) =>
      _device.openLink(release.apk);

  Future<void> _download(
    AppRelease release,
    File file,
    void Function(double) onProgress,
  ) async {
    final answer = await _http
        .send(http.Request('GET', release.apk))
        .timeout(_quiet);
    if (answer.statusCode != HttpStatus.ok) {
      throw HttpException('The download answered ${answer.statusCode}');
    }
    final sink = file.openWrite();
    var received = 0;
    try {
      await for (final chunk in answer.stream.timeout(_quiet)) {
        received += chunk.length;
        // Never fill the phone with more than was announced.
        if (received > release.bytes) break;
        sink.add(chunk);
        onProgress(received / release.bytes);
      }
    } finally {
      await sink.close();
    }
  }

  Future<bool> _isIntact(File file, AppRelease release) async {
    if (!await file.exists() || await file.length() != release.bytes) {
      return false;
    }
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString() == release.sha256;
  }
}

/// The Android side, in UpdateInstaller.kt.
class UpdateDevice {
  const UpdateDevice();

  static const channel = MethodChannel('build.didi.foreman/updates');

  Future<int> installedBuild() async =>
      (await channel.invokeMethod<int>('installedBuild'))!;

  Future<String> signer() async =>
      (await channel.invokeMethod<String>('signer'))!;

  Future<String> updatesFolder() async =>
      (await channel.invokeMethod<String>('updatesFolder'))!;

  Future<void> openInstaller(String path) =>
      channel.invokeMethod<void>('openInstaller', path);

  Future<void> openLink(Uri link) =>
      channel.invokeMethod<void>('openLink', link.toString());
}
