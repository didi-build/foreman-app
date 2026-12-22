import 'package:url_launcher/url_launcher.dart';

/// Opens a page outside the app, in the browser. Throws when the phone cannot.
Future<void> openPage(Uri page) async {
  final opened = await launchUrl(page, mode: LaunchMode.externalApplication);
  if (!opened) throw Exception('No app opened $page');
}
