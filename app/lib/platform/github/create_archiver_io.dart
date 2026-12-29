import 'package:foreman_app/platform/github/android_signing_key.dart';
import 'package:foreman_app/platform/github/github_archiver.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:http/http.dart' as http;

Archiver createArchiver(PhoneStorage storage) => GitHubArchiver(
  http: http.Client(),
  key: const AndroidSigningKey(),
  storage: storage,
);
