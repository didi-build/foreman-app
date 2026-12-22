// Seam: the whole app on the live client (widget), with a stand-in for Foreman's service at the
// HTTP client. It answers with the service's own example, so the two repositories agree.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/live/live_client.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart' hide Step;

import '../support/fake_service.dart';
import '../support/open_app.dart';
import '../support/screen_images.dart';

void main() {
  late FakeService service;
  late HandSignIn way;

  setUp(() {
    service = FakeService();
    way = HandSignIn();
  });

  Future<void> open(
    WidgetTester tester, {
    String? at,
    Brightness brightness = Brightness.light,
    Future<void> Function(Uri)? openPage,
  }) async {
    final live = service.connect(way);
    await openApp(
      tester,
      at: at,
      client: live,
      account: live,
      brightness: brightness,
      openPage: openPage,
    );
  }

  Future<void> wait(WidgetTester tester, [int rounds = 1]) async {
    for (var round = 0; round < rounds; round++) {
      await tester.pump(LiveClient.askEvery);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('asks Didi to sign in, and asks the service nothing more', (
    tester,
  ) async {
    service.answer = (_) async => FakeService.refuses();
    await open(tester);
    await tap(tester, 'Sign in with Google');
    expect(way.starts, 1);
    await wait(tester, 3);
    expect(service.requests, hasLength(1));
  });

  testWidgets('does not even ask when this phone has no session', (
    tester,
  ) async {
    way.isSignedIn = false;
    await open(tester);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(service.requests, isEmpty);
  });

  testWidgets('shows the work once the browser brings a code back', (
    tester,
  ) async {
    way.isSignedIn = false;
    await open(tester);
    await _comeBack(tester, '?code=abc');
    expect(control('Main chat'), findsOneWidget);
    expect(service.requests.single.headers['authorization'], 'Bearer token');
  });

  testWidgets('stays signed out when Didi backs out or the code is too old', (
    tester,
  ) async {
    way
      ..isSignedIn = false
      ..failsToFinish = true;
    await open(tester);
    await _comeBack(tester, '');
    expect(find.text('Sign in to see your projects.'), findsOneWidget);
    await _comeBack(tester, '?code=old');
    expect(find.textContaining('did not finish'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
  });

  testWidgets('opens on what needs Didi, and on where to answer it', (
    tester,
  ) async {
    final opened = <Uri>[];
    await open(tester, openPage: (page) async => opened.add(page));
    expect(find.text('2 things need you.'), findsOneWidget);
    expect(find.text('Which design do you want?'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Answer in Windmill').hitTestable().last);
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://windmill.example.com/answer')]);
  });

  testWidgets('answers the three questions from the real work', (tester) async {
    await open(tester, at: '/thread/search');
    for (final (question, answer) in [
      ('What is running?', 'One build is moving along.'),
      ('What needs me?', '2 things need you.'),
      ('What did it cost?', 'Here is what each project used.'),
    ]) {
      await tester.ensureVisible(control(question));
      await tap(tester, question);
      expect(find.text(answer), findsOneWidget);
    }
    expect(control(RegExp(r'^Notes\n\$0\.64')), findsOneWidget);
  });

  testWidgets('shows the real costs, reports, log and settings', (
    tester,
  ) async {
    await open(tester, at: '/insights');
    expect(control(RegExp(r'^Costs\n\$0\.67')), findsOneWidget);
    expect(find.text('2 moved forward'), findsOneWidget);

    await open(tester, at: '/settings/log');
    expect(find.text('Developer run stopped: over its budget'), findsOneWidget);

    await open(tester, at: '/settings');
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
    expect(find.text('3 tries'), findsOneWidget);
  });

  testWidgets('signs out, and shows nothing that was still on its way', (
    tester,
  ) async {
    await open(tester, at: '/settings');
    final late = Completer<http.Response>();
    service.answer = (request) => request.method == 'POST'
        ? Future.value(http.Response('', 204))
        : late.future;
    await tester.pump(LiveClient.askEvery);
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.pumpAndSettle();
    await tap(tester, 'Sign out');
    expect(service.requests.last.url.path, '/api/app/sign-out');
    expect(find.text('Sign in with Google'), findsOneWidget);
    late.complete(FakeService.sends(serviceExample));
    await tester.pumpAndSettle();
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(way.isSignedIn, isFalse);
  });

  testWidgets('says so when signing out does not reach Foreman', (
    tester,
  ) async {
    await open(tester, at: '/settings');
    service.answer = (_) async => http.Response('', 502);
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.pumpAndSettle();
    await tap(tester, 'Sign out');
    expect(find.textContaining('Try again'), findsOneWidget);
    expect(way.isSignedIn, isTrue);
  });

  testWidgets('asks every few seconds, and shows what changed', (tester) async {
    await open(tester, at: '/dashboard');
    service.answer = (_) async => http.Response('', 304);
    await wait(tester);
    expect(service.requests.last.headers['if-none-match'], '"one"');
    expect(find.text('Weekly summary'), findsOneWidget);
    service.answer = (_) async =>
        FakeService.sends({...serviceExample, 'works': <Object>[]});
    await wait(tester);
    expect(find.text('Nothing needs you'), findsOneWidget);
  });

  testWidgets('stops asking while the app is not on screen', (tester) async {
    await open(tester);
    final binding = tester.binding;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(LiveClient.askEvery * 5);
    expect(service.requests, hasLength(1));
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(service.requests, hasLength(2));
  });

  testWidgets('says when Foreman does not answer, keeps what it had, and '
      'recovers', (tester) async {
    await open(tester, at: '/dashboard');
    service.answer = (_) async => throw http.ClientException('offline');
    await wait(tester);
    expect(find.textContaining('does not answer'), findsOneWidget);
    expect(find.text('Weekly summary'), findsOneWidget);
    service.answer = (_) async => FakeService.sends(serviceExample);
    await wait(tester);
    expect(find.textContaining('does not answer'), findsNothing);
  });

  testWidgets('says when Foreman does not answer at all, or not in a way the '
      'app knows', (tester) async {
    for (final answer in [
      http.Response('', 502),
      http.Response('<html>', 200),
      http.Response('{"today": 3}', 200),
    ]) {
      service.answer = (_) async => answer;
      await open(tester);
      expect(find.text('Foreman does not answer'), findsOneWidget);
    }
  });

  testWidgets('copes with a name it does not know and a list that is missing', (
    tester,
  ) async {
    final work = (serviceExample['works'] as List).last as Map;
    service.answer = (_) async => FakeService.sends({
      for (final key in ['today', 'projects', 'settings', 'answerPage'])
        key: serviceExample[key],
      'works': [
        {
          ...work,
          'stage': 'dreaming',
          'team': ['gardener'],
        },
      ],
    });
    await open(tester, at: '/dashboard');
    await tap(tester, 'List');
    expect(find.text('Export a note'), findsOneWidget);
  });

  testWidgets('a command it cannot give yet does not pass for done', (
    tester,
  ) async {
    final live = service.connect(way);
    final stop = live.follow((_) {});
    await tester.pumpAndSettle();
    await expectLater(live.sendMessage(mainChat, 'Hello'), throwsException);
    await expectLater(live.buildPlan('search', 0), throwsException);
    stop();
  });

  for (final brightness in Brightness.values) {
    testWidgets('looks right in ${brightness.name}', (tester) async {
      await open(tester, brightness: brightness);
      await expectScreen(tester, 'live-chat-${brightness.name}');
      service.answer = (_) async => FakeService.refuses();
      await open(tester, brightness: brightness);
      await expectScreen(tester, 'sign-in-${brightness.name}');
    });
  }
}

/// What Android does with the link the browser opens.
Future<void> _comeBack(WidgetTester tester, String query) async {
  await tester.binding.handlePushRoute('build.didi.foreman:/signed-in$query');
  await tester.pumpAndSettle();
}
