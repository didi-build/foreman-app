import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:foreman_app/screens/update_notice.dart';
import 'package:foreman_app/screens/welcome_page.dart';
import 'package:material_ui/material_ui.dart';

class ForemanApp extends StatefulWidget {
  const ForemanApp({this.updates, super.key});

  /// Null where the app does not install its own new versions, such as on the web.
  final AppUpdates? updates;

  @override
  State<ForemanApp> createState() => _ForemanAppState();
}

class _ForemanAppState extends State<ForemanApp> {
  late final _updates = UpdateController(widget.updates);

  @override
  void dispose() {
    _updates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Foreman',
      debugShowCheckedModeBanner: false,
      theme: foremanTheme(ForemanColors.light),
      darkTheme: foremanTheme(ForemanColors.dark),
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              UpdateNotice(_updates),
              const Expanded(child: WelcomePage()),
            ],
          ),
        ),
      ),
    );
  }
}
