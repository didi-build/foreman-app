import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:foreman_app/app.dart';
import 'package:foreman_app/platform/updates/create_app_updates.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // On the web Flutter builds the tree screen readers use only when asked to.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(ForemanApp(updates: createAppUpdates()));
}
