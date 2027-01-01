import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:foreman_app/app.dart';
import 'package:foreman_app/platform/drawing/drawing_frame.dart';
import 'package:foreman_app/platform/github/create_archiver.dart';
import 'package:foreman_app/platform/phone/open_page.dart';
import 'package:foreman_app/platform/phone/saved_storage.dart';
import 'package:foreman_app/platform/sign_in/connect_live.dart';
import 'package:foreman_app/platform/updates/create_app_updates.dart';
import 'package:foreman_app/workspace/sample/sample_client.dart';
import 'package:material_ui/material_ui.dart';

/// Shown in the main chat while the app runs on sample data.
const _sampleNotice =
    'Sample version: the replies and the builds are scripted, and nothing is sent to Foreman.';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // In a browser, addresses such as /work instead of /#/work.
  usePathUrlStrategy();
  // On the web Flutter builds the tree screen readers use only when asked to.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  final live = await connectLive();
  final storage = await openPhoneStorage();
  runApp(
    ForemanApp(
      client: live ?? SampleClient(),
      account: live,
      // Never on sample data: its projects are named after real ones.
      archiver: live == null ? null : createArchiver(storage),
      storage: storage,
      openPage: openPage,
      closedFrame: (page, shown, onBroken) =>
          DrawingFrame(page: page, shown: shown, onBroken: onBroken),
      updates: createAppUpdates(),
      notice: live == null ? _sampleNotice : null,
    ),
  );
}
