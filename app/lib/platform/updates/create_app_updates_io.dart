import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:foreman_app/platform/updates/android_updates.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:http/http.dart' as http;

/// Only in the released app: a build on a developer's machine is not one of the releases.
AppUpdates? createAppUpdates() => Platform.isAndroid && kReleaseMode
    ? AndroidUpdates(http: http.Client())
    : null;
