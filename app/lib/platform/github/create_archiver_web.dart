import 'package:foreman_app/platform/github/github_archiver.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:http/http.dart' as http;

/// A browser only looks: a page comes from a server each time, so it is no place for the key.
Archiver createArchiver(PhoneStorage storage) =>
    GitHubArchiver(http: http.Client(), key: null, storage: storage);
