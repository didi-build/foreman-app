// Seam: finding, downloading and checking a new version (integration: real files and hashes, with
// GitHub and Android's side replaced).
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/platform/updates/android_updates.dart';
import 'package:foreman_app/platform/updates/app_release.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final apk = utf8.encode('the new version of the app');
  final signer = 'c' * 64;
  late Directory folder;
  late List<String> opened;
  late int installedBuild;
  late bool installerOpens;
  late List<Uri> asked;
  late http.Response Function(Uri) answer;

  String description({List<int>? contents, int build = 12}) => jsonEncode({
    'schema': 1,
    'build': build,
    'version': '0.1.$build',
    'apk':
        'https://github.com/didi-build/foreman-app/releases/download/v0.1.$build/foreman.apk',
    'bytes': (contents ?? apk).length,
    'sha256': sha256.convert(contents ?? apk).toString(),
    'signer': signer,
  });

  AndroidUpdates updates() => AndroidUpdates(
    http: MockClient((request) async {
      asked.add(request.url);
      return answer(request.url);
    }),
  );

  setUp(() {
    folder = Directory.systemTemp.createTempSync('foreman-updates');
    opened = [];
    asked = [];
    installedBuild = 11;
    installerOpens = true;
    answer = (url) => url == AppRelease.latest
        ? http.Response(description(), 200)
        : http.Response.bytes(apk, 200);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(UpdateDevice.channel, (call) async {
          switch (call.method) {
            case 'installedBuild':
              return installedBuild;
            case 'signer':
              return signer;
            case 'updatesFolder':
              return folder.path;
            case 'openInstaller':
              if (!installerOpens) throw PlatformException(code: 'no_activity');
              opened.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(() => folder.deleteSync(recursive: true));

  group('looking for a new version', () {
    test('offers a higher build', () async {
      expect((await updates().newer())?.version, '0.1.12');
      expect(asked, [AppRelease.latest]);
    });

    test('offers nothing when this is the newest, or newer', () async {
      installedBuild = 12;
      expect(await updates().newer(), isNull);
      installedBuild = 13;
      expect(await updates().newer(), isNull);
    });

    test('offers nothing before the first release', () async {
      answer = (_) => http.Response('Not Found', 404);
      expect(await updates().newer(), isNull);
    });

    test('knows whether Android can install it over the app', () async {
      final release = AppRelease.parse(description());
      expect(await updates().installsOver(release), isTrue);
      final other = AppRelease.parse(
        description().replaceFirst(signer, 'd' * 64),
      );
      expect(await updates().installsOver(other), isFalse);
    });
  });

  group('installing it', () {
    Future<List<double>> install([AppRelease? release]) async {
      final progress = <double>[];
      await updates().install(
        release ?? AppRelease.parse(description()),
        onProgress: progress.add,
      );
      return progress;
    }

    Matcher failsWith(UpdateFailureReason reason) => throwsA(
      isA<UpdateFailure>().having(
        (failure) => failure.reason,
        'reason',
        reason,
      ),
    );

    test(
      'downloads the file, then opens Android\'s install screen with it',
      () async {
        expect((await install()).last, 1);
        expect(opened, ['${folder.path}/foreman.apk']);
        expect(File(opened.single).readAsBytesSync(), apk);
      },
    );

    test(
      'does not download it again when Didi closed the install screen',
      () async {
        await install();
        asked.clear();
        await install();
        expect(asked, isEmpty);
        expect(opened, hasLength(2));
      },
    );

    test('replaces an older version it downloaded before', () async {
      File('${folder.path}/foreman.apk').writeAsStringSync('an older version');
      await install();
      expect(File(opened.single).readAsBytesSync(), apk);
    });

    test(
      'never opens a file that is not the released one, and removes it',
      () async {
        answer = (_) => http.Response.bytes(apk.reversed.toList(), 200);
        await expectLater(install(), failsWith(UpdateFailureReason.damaged));
        expect(opened, isEmpty);
        expect(folder.listSync(), isEmpty);
      },
    );

    test('stops a download that is larger than announced', () async {
      answer = (_) => http.Response.bytes([...apk, ...apk], 200);
      await expectLater(install(), failsWith(UpdateFailureReason.damaged));
      expect(opened, isEmpty);
    });

    test('says the download failed when the server refuses it', () async {
      answer = (_) => http.Response('', 503);
      await expectLater(install(), failsWith(UpdateFailureReason.download));
    });

    test('says so when Android cannot open its install screen', () async {
      installerOpens = false;
      await expectLater(install(), failsWith(UpdateFailureReason.installer));
    });
  });
}
