// A trial, not the app: proves that a Flutter app can have a home screen widget, a full-screen
// notification and a pop-out chat over other apps on Android.
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

const page = Color(0xFFFFFDFB);
const ink = Color(0xFF231C22);
const muted = Color(0xFF6B6169);
const line = Color(0xFFE9E2DF);
const foremanBubble = Color(0xFFFFEDC2);
const foremanInk = Color(0xFF7A5200);

final notifications = FlutterLocalNotificationsPlugin();
const popOut = MethodChannel('trial/pop-out');

AndroidFlutterLocalNotificationsPlugin get androidNotifications => notifications
    .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin
    >()!;

final navigator = GlobalKey<NavigatorState>();

void showQuestion() => navigator.currentState?.push(
  MaterialPageRoute<void>(builder: (_) => const FullScreenQuestion()),
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
    onDidReceiveNotificationResponse: (_) => showQuestion(),
  );
  final launch = await notifications.getNotificationAppLaunchDetails();
  runApp(const TrialApp(home: ProofsPage()));
  if (launch?.didNotificationLaunchApp ?? false) {
    WidgetsBinding.instance.addPostFrameCallback((_) => showQuestion());
  }
}

/// The window OverlayService.kt draws over other apps.
@pragma('vm:entry-point')
void popOutMain() => runApp(const TrialApp(home: MiniChat(inOverlay: true)));

/// The chat inside Android's own bubble (ChatBubble.kt).
@pragma('vm:entry-point')
void bubbleMain() => runApp(const TrialApp(home: MiniChat()));

class TrialApp extends StatelessWidget {
  const TrialApp({required this.home, super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: navigator,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: foremanInk, surface: page),
      scaffoldBackgroundColor: page,
    ),
    home: home,
  );
}

class ProofsPage extends StatefulWidget {
  const ProofsPage({super.key});

  @override
  State<ProofsPage> createState() => _ProofsPageState();
}

class _ProofsPageState extends State<ProofsPage> {
  int waiting = 1;
  String status = 'Nothing tried yet.';

  /// Runs one proof and shows what happened, including why it failed.
  Future<void> attempt(Future<String> Function() proof) async {
    String outcome;
    try {
      outcome = await proof();
    } on PlatformException catch (error) {
      outcome = 'It failed: ${error.message ?? error.code}';
    }
    if (mounted) setState(() => status = outcome);
  }

  Future<String> updateWidget() async {
    waiting++;
    await HomeWidget.saveWidgetData<int>('count', waiting);
    await HomeWidget.saveWidgetData<String>('line', 'things need you');
    await HomeWidget.updateWidget(
      qualifiedAndroidName: 'build.didi.foreman_flutter_trial.NeedsMeWidget',
    );
    final placed = await HomeWidget.getInstalledWidgets();
    if (placed.isNotEmpty) return 'The widget now says $waiting.';
    await HomeWidget.requestPinWidget(
      qualifiedAndroidName: 'build.didi.foreman_flutter_trial.NeedsMeWidget',
    );
    return 'Android asks to place the widget. Then tap again to change it.';
  }

  Future<String> scheduleFullScreen() async {
    if (await androidNotifications.requestNotificationsPermission() != true) {
      return 'Allow notifications first, then tap again.';
    }
    final allowed = await androidNotifications
        .requestFullScreenIntentPermission();
    if (allowed != true) {
      return 'Allow full-screen notifications in Settings, then tap again.';
    }
    await notifications.zonedSchedule(
      id: 10,
      title: 'The Designer needs you',
      body: 'Two designs are ready. Which one?',
      scheduledDate: tz.TZDateTime.now(tz.UTC).add(const Duration(seconds: 10)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'full-screen',
          'Full-screen',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
        ),
      ),
    );
    return 'Lock the phone now. It comes in 10 seconds.';
  }

  Future<String> openOverlay() async {
    if (await popOut.invokeMethod<bool>('mayDraw') != true) {
      await popOut.invokeMethod<void>('askToDraw');
      return 'Allow "Display over other apps", come back and tap again.';
    }
    await popOut.invokeMethod<void>('openOverlay');
    return 'Go to another app: the chat stays on top. Drag its header.';
  }

  Future<String> openBubble() async {
    if (await androidNotifications.requestNotificationsPermission() != true) {
      return 'Allow notifications first, then tap again.';
    }
    await popOut.invokeMethod<void>('openBubble');
    return 'If you only see a notification, tap the small bubble icon on it.';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Can Flutter do it?',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Four small proofs. Nothing here is the real app.',
            style: TextStyle(color: muted, fontSize: 16),
          ),
          const SizedBox(height: 18),
          Semantics(
            liveRegion: true,
            child: ChatBubble(text: status, fromForeman: true),
          ),
          const SizedBox(height: 18),
          Proof(
            title: '1. Home screen widget',
            action: 'Add it or change it',
            onTap: () => attempt(updateWidget),
          ),
          Proof(
            title: '2. Full-screen notification',
            action: 'Send in 10 seconds',
            onTap: () => attempt(scheduleFullScreen),
          ),
          Proof(
            title: '3. Pop-out chat over other apps',
            action: 'Open the window',
            onTap: () => attempt(openOverlay),
          ),
          Proof(
            title: "4. Pop-out chat as Android's own bubble",
            action: 'Open the bubble',
            onTap: () => attempt(openBubble),
          ),
        ],
      ),
    ),
  );
}

class Proof extends StatelessWidget {
  const Proof({
    required this.title,
    required this.action,
    required this.onTap,
    super.key,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ink,
            minimumSize: const Size.fromHeight(46),
          ),
          onPressed: onTap,
          child: Text(action),
        ),
      ],
    ),
  );
}

class ChatBubble extends StatelessWidget {
  const ChatBubble({required this.text, required this.fromForeman, super.key});

  final String text;
  final bool fromForeman;

  @override
  Widget build(BuildContext context) => Align(
    alignment: fromForeman ? Alignment.centerLeft : Alignment.centerRight,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: fromForeman ? foremanBubble : ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 16, color: fromForeman ? ink : Colors.white),
      ),
    ),
  );
}

class FullScreenQuestion extends StatelessWidget {
  const FullScreenQuestion({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: foremanBubble,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const Text(
              'The Designer needs you',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Two designs are ready. Which one?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: ink),
            ),
            const Spacer(),
            for (final option in ['One step at a time', 'Three in a row'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(option),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// A tiny chat that repeats what you type, to prove that typing works in both pop-outs.
class MiniChat extends StatefulWidget {
  const MiniChat({this.inOverlay = false, super.key});

  final bool inOverlay;

  @override
  State<MiniChat> createState() => _MiniChatState();
}

class _MiniChatState extends State<MiniChat> {
  static const window = MethodChannel('trial/window');
  final input = TextEditingController();
  final messages = [
    const ChatBubble(text: 'Hi. Type something here.', fromForeman: true),
  ];

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    input.clear();
    setState(
      () => messages.addAll([
        ChatBubble(text: text, fromForeman: false),
        ChatBubble(text: 'I got "$text".', fromForeman: true),
      ]),
    );
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: widget.inOverlay ? Colors.transparent : page,
    body: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: page,
        border: widget.inOverlay ? Border.all(color: line) : null,
        borderRadius: BorderRadius.circular(widget.inOverlay ? 22 : 0),
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (widget.inOverlay)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanUpdate: (drag) => window.invokeMethod<void>('move', {
                  'dx': drag.delta.dx,
                  'dy': drag.delta.dy,
                }),
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Foreman',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => window.invokeMethod<void>('close'),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [...messages],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: TextField(
                controller: input,
                onSubmitted: (_) => send(),
                decoration: InputDecoration(
                  hintText: 'Message Foreman',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Send',
                    onPressed: send,
                    icon: const Icon(Icons.arrow_upward),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
