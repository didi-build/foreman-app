import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:foreman_app/app.dart';
import 'package:foreman_app/platform/phone/open_page.dart';
import 'package:foreman_app/platform/phone/saved_storage.dart';
import 'package:foreman_app/platform/updates/create_app_updates.dart';
import 'package:foreman_app/workspace/sample/sample_client.dart';
import 'package:material_ui/material_ui.dart';

/// Shown in the main chat while the app runs on sample data.
const _sampleNotice =
    'Sample version: the replies and the builds are scripted, and nothing is sent to Foreman.';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // On the web Flutter builds the tree screen readers use only when asked to.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(
    ForemanApp(
      client: SampleClient(),
      storage: await openPhoneStorage(),
      openPage: openPage,
      updates: createAppUpdates(),
      notice: _sampleNotice,
    ),
  );
}
