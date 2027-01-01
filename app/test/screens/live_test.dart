// Seam: the whole app on the live client (widget), with a stand-in for Foreman's service at the
// HTTP client. It answers with the service's own example, so the two repositories agree.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/client.dart';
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
    double textScale = 1,
    Future<void> Function(Uri)? openPage,
  }) async {
    final live = service.connect(way);
    await openApp(
      tester,
      at: at,
      client: live,
      account: live,
      brightness: brightness,
      textScale: textScale,
      openPage: openPage,
    );
  }

  Future<void> wait(WidgetTester tester, [int rounds = 1]) async {
    for (var round = 0; round < rounds; round++) {
      await tester.pump(LiveClient.pause);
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

  /// The example with an empty main chat, which opens on what needs Didi, and with its design
  /// request changed by [change].
  Map<String, dynamic> asking([
    Map<String, dynamic> Function(Map<String, dynamic>)? change,
  ]) => {
    ...serviceExample,
    'conversations': _conversations(),
    'works': [
      for (final work
          in (serviceExample['works'] as List).cast<Map<String, dynamic>>())
        {
          ...work,
          'needs': [
            for (final need
                in (work['needs'] as List).cast<Map<String, dynamic>>())
              if (need['id'] == 'r1' && change != null)
                change({...need})
              else
                need,
          ],
        },
    ],
  };

  Map<String, dynamic> withRequest(
    Map<String, dynamic> need,
    Map<String, Object?> over,
  ) => {
    ...need,
    'request': {...need['request'] as Map, ...over},
  };

  Map<String, dynamic> withCard(
    Map<String, dynamic> need,
    Map<String, Object?> over,
  ) => withRequest(need, {
    'card': {...(need['request'] as Map)['card'] as Map, ...over},
  });

  testWidgets('opens an empty chat on what needs Didi, without what Didi has '
      'just answered', (tester) async {
    service.workspace = asking();
    final opened = <Uri>[];
    await open(tester, openPage: (page) async => opened.add(page));
    expect(find.textContaining('2 waiting for you'), findsOneWidget);
    expect(find.text('Which design should the team build?'), findsOneWidget);
    expect(find.text('Answer in Windmill'), findsNothing);
    await tap(tester, 'Open on GitHub');
    expect(opened.single.host, 'github.com');
  });

  testWidgets('sends Didi to Windmill for a request the app cannot take', (
    tester,
  ) async {
    final opened = <Uri>[];
    for (final change in <Map<String, dynamic> Function(Map<String, dynamic>)>[
      (need) => withCard(need, {'choices': <Object>[]}),
      // A service that is older than the app.
      (need) => need..remove('request'),
    ]) {
      opened.clear();
      service.workspace = asking(change);
      await open(tester, openPage: (page) async => opened.add(page));
      expect(control(RegExp('^cards')), findsNothing);
      await tap(tester, 'Answer in Windmill');
      expect(opened, [Uri.parse('https://windmill.example.com/answer')]);
    }
  });

  testWidgets('sends the answer Didi gives on the card, and shows that '
      'Foreman has it', (tester) async {
    service.workspace = asking();
    await open(tester);
    // The first tap only opens the answer.
    await tap(tester, RegExp('^rows'));
    expect(_sentTo(service, 'requests/answer'), isEmpty);
    await tap(tester, 'rows');
    expect(_sentTo(service, 'requests/answer'), [
      {
        'requestId': 'r1',
        'choice': 'approve',
        'options': ['rows'],
        'words': 'rows.',
      },
    ]);
    expect(find.text('Answer sent'), findsOneWidget);

    service.workspace = asking((need) => withRequest(need, {'answered': true}));
    await wait(tester);
    expect(find.textContaining('1 waiting for you'), findsOneWidget);
    await open(tester, at: '/work');
    expect(find.textContaining('Foreman has your answer'), findsWidgets);
  });

  testWidgets(
    'asks what to change before it sends that, and keeps what Didi wrote when '
    'it does not go through',
    (tester) async {
      service
        ..workspace = asking()
        ..answer = (request) async => request.method == 'POST'
            ? http.Response('{"error":"already answered"}', 409)
            : service.holdsUntilChanged(request);
      await open(tester);
      await tap(tester, RegExp('^Ask for changes'));
      await tap(tester, 'Ask for changes');
      expect(_sentTo(service, 'requests/answer'), isEmpty);
      await tester.enterText(
        find.widgetWithText(TextField, 'What should change?'),
        'Too busy',
      );
      await tester.pump();
      await tap(tester, 'Ask for changes');
      expect(_sentTo(service, 'requests/answer').single, {
        'requestId': 'r1',
        'choice': 'changes_requested',
        'options': <String>[],
        'words': 'Too busy',
      });
      expect(find.textContaining('answered or replaced'), findsOneWidget);
      expect(find.text('Too busy'), findsOneWidget);
    },
  );

  testWidgets('tells Foreman what Didi closes, reopens and archives', (
    tester,
  ) async {
    final live = service.connect(way);
    await live.closePlan('w', CloseMark.alreadyDone, reason: 'By hand');
    await live.reopenPlan('w');
    await live.archiveProject('p1', archived: true);
    await live.archiveProject('p1', archived: false);
    expect(_sentTo(service, 'closures'), [
      {'workId': 'w', 'mark': 'already_done', 'reason': 'By hand'},
      {'workId': 'w', 'mark': 'reopened'},
      {'projectId': 'p1', 'mark': 'archived'},
      {'projectId': 'p1', 'mark': 'reopened'},
    ]);
  });

  testWidgets('shows what Foreman says is closed or archived', (tester) async {
    service.workspace = {
      ...serviceExample,
      'projects': [
        for (final project
            in (serviceExample['projects'] as List)
                .cast<Map<String, dynamic>>())
          {
            ...project,
            if (project['id'] == 'p2') 'archivedAt': '2026-12-20T15:00:00.000Z',
          },
      ],
      'works': [
        for (final work
            in (serviceExample['works'] as List).cast<Map<String, dynamic>>())
          if (work['projectId'] != 'p2')
            {
              ...work,
              if (work['id'] == 'search') ...{
                'canClose': false,
                'closed': {
                  'mark': 'wont_do',
                  'reason': 'Too big',
                  'at': '2026-12-21T15:00:00.000Z',
                },
              },
            },
      ],
    };
    await open(tester, at: '/work');
    expect(find.text('Clock'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tap(tester, 'Closed 1');
    expect(find.text("Won't do, Dec 21"), findsOneWidget);
    expect(find.text('Too big'), findsOneWidget);
    await open(tester, at: '/settings/project/p2');
    expect(find.text('Since Dec 20'), findsOneWidget);
  });

  testWidgets('offers neither with a service that is older than the app', (
    tester,
  ) async {
    service.workspace = {
      ...serviceExample,
      for (final list in ['projects', 'works'])
        list: [
          for (final item
              in (serviceExample[list] as List).cast<Map<String, dynamic>>())
            {...item}
              ..remove('archivedAt')
              ..remove('closed')
              ..remove('canClose'),
        ],
    };
    await open(tester, at: '/thread/thread-1');
    expect(find.text('Close this plan'), findsNothing);
    await open(tester, at: '/settings/project/p1');
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Archive this project'), findsNothing);
  });

  testWidgets('shows a thread as the team left it, with its plan', (
    tester,
  ) async {
    await open(tester, at: '/thread/thread-1');
    expect(find.text('Good idea. I am asking the Developer.'), findsOneWidget);
    expect(find.textContaining('a reason'), findsOneWidget);
    expect(find.text('Write too'), findsOneWidget);
    expect(find.text('Notes open without a network'), findsOneWidget);
    expect(find.text('Keep a copy of the notes on the phone.'), findsOneWidget);
    expect(find.textContaining(r'cost $0.12'), findsOneWidget);
    await tap(tester, 'Read only');
    expect(_sentTo(service, 'messages'), [
      {'chatId': 'thread-1', 'id': _isUuid, 'text': 'Read only'},
    ]);
  });

  testWidgets('work that was planned outside the chat has no message box', (
    tester,
  ) async {
    await open(tester, at: '/thread/search');
    expect(find.text('Search in the notes'), findsWidgets);
    expect(find.byType(TextField), findsNothing);
    expect(control('What needs me?'), findsNothing);
  });

  testWidgets('shows a message at once, and once, while Foreman takes it', (
    tester,
  ) async {
    await open(tester);
    final taken = Completer<http.Response>();
    service.answer = (request) => request.method == 'POST'
        ? taken.future
        : service.holdsUntilChanged(request);
    await send(tester, 'Can it sync too?');
    expect(find.text('Can it sync too?'), findsOneWidget);

    final id = _sentTo(service, 'messages').single['id'] as String;
    service.workspace = {
      ...serviceExample,
      'conversations': _conversations(
        main: [
          {'kind': 'didi', 'id': id, 'text': 'Can it sync too?'},
        ],
        typing: 'product',
      ),
    };
    taken.complete(http.Response('', 204));
    // A persona who types never holds still, so this cannot wait for that.
    for (var frame = 0; frame < 3; frame++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Can it sync too?'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Product is typing')), findsOneWidget);
  });

  testWidgets('gives a message back that did not go through, and sends it '
      'again under the same id', (tester) async {
    await open(tester);
    var works = false;
    service.answer = (request) => request.method == 'POST'
        ? Future.value(http.Response('', works ? 204 : 502))
        : service.holdsUntilChanged(request);
    await send(tester, 'Hello');
    expect(find.textContaining('did not go through'), findsOneWidget);
    expect(messageBox(tester), 'Hello');
    works = true;
    await tap(tester, 'Send');
    final sent = _sentTo(service, 'messages');
    expect(sent, hasLength(2));
    expect(sent.first['id'], sent.last['id']);
  });

  testWidgets('says why there is no answer, and asks again', (tester) async {
    service.workspace = {
      ...serviceExample,
      'conversations': _conversations(
        main: [
          {'kind': 'didi', 'id': 'm1', 'text': 'Hello'},
          {'kind': 'failed', 'id': 'm2', 'failure': 'no_model'},
        ],
      ),
    };
    await open(tester);
    expect(find.textContaining('no working model key'), findsOneWidget);
    await tap(tester, 'Try again');
    expect(_sentTo(service, 'messages/try-again'), [
      {'chatId': mainChat, 'id': _isUuid},
    ]);
  });

  testWidgets('brings earlier messages, and keeps them when new ones come', (
    tester,
  ) async {
    Map<String, dynamic> message(int number) => {
      'kind': 'didi',
      'id': 'm$number',
      'text': 'Message $number.',
    };
    Map<String, dynamic> newest(int from, int to) => {
      ...serviceExample,
      'conversations': _conversations(
        main: [for (var number = from; number <= to; number++) message(number)],
        hasOlder: true,
      ),
    };
    service
      ..workspace = newest(3, 4)
      ..answer = (request) => request.url.path.endsWith('/messages')
          ? Future.value(
              http.Response(
                jsonEncode({
                  'messages': [message(1), message(2)],
                  'hasOlder': false,
                }),
                200,
              ),
            )
          : service.holdsUntilChanged(request);
    await open(tester);
    expect(find.text('Message 2.'), findsNothing);
    await tap(tester, 'Show earlier messages');
    expect(
      service.requests
          .lastWhere((request) => request.url.path.endsWith('/messages'))
          .url
          .queryParameters,
      {'chatId': mainChat, 'before': 'm3'},
    );
    service.workspace = newest(4, 5);
    await wait(tester);
    for (var number = 1; number <= 5; number++) {
      expect(find.text('Message $number.'), findsOneWidget);
    }
    expect(find.text('Show earlier messages'), findsNothing);
  });

  testWidgets('shows the real costs, reports, log and settings', (
    tester,
  ) async {
    await open(tester, at: '/insights');
    expect(
      find.textContaining(r'You spent $69.88 in 30 days'),
      findsOneWidget,
      reason: 'with the bills',
    );
    await tap(tester, RegExp('^Foreman\n'));
    expect(find.text(r'$1.47'), findsOneWidget, reason: 'the models');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(
      find.text('It is too early to say how the team does.'),
      findsOneWidget,
    );
    // Two wait now. This morning's report counted one.
    await tap(tester, RegExp('^Product\n2 things wait for you'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('2 days'), findsOneWidget);

    await open(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.textContaining('own bill up to Dec 21.'), findsOneWidget);
    await tap(tester, 'Notes');
    expect(find.text(r'$0.42'), findsWidgets, reason: 'only this project');

    await open(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^DigitalOcean\n'));
    expect(find.text(r'$42.50'), findsOneWidget, reason: "DigitalOcean's bill");

    await open(tester, at: '/insights');
    await scrollTo(tester, control(RegExp('^Platform\n')));
    await tap(tester, RegExp('^Platform\n'));
    expect(find.text('1.9 of 4 GB'), findsOneWidget);
    expect(find.text('github-receiver'), findsOneWidget);

    await open(tester, at: '/settings/log');
    expect(find.text('Developer run stopped: over its budget'), findsOneWidget);

    await open(tester, at: '/settings');
    expect(find.text('3 tries'), findsOneWidget);
  });

  testWidgets(
    'shows only the daily report in Insights from a service that sends no use and no team',
    (tester) async {
      service.workspace = {...service.workspace}
        ..remove('usage')
        ..remove('team');
      await open(tester, at: '/insights');
      for (final other in ['Foreman', 'Quality', 'Platform']) {
        expect(control(RegExp('^$other\n')), findsNothing);
      }
      expect(control(RegExp('^Product\n')), findsOneWidget);
    },
  );

  testWidgets('has no project filters when a service sends no use by project', (
    tester,
  ) async {
    final usage = {...service.workspace['usage']! as Map<String, dynamic>}
      ..remove('byProject');
    service.workspace = {...service.workspace, 'usage': usage};
    await open(tester, at: '/insights');
    await tap(tester, RegExp('^Foreman\n'));
    await tap(tester, RegExp(r'^Models\n'));
    expect(find.text('Spending'), findsOneWidget);
    expect(control('Notes'), findsNothing);
  });

  testWidgets(
    'shows only the servers when a service sends no bill or use of them',
    (tester) async {
      final usage = {...service.workspace['usage']! as Map<String, dynamic>}
        ..remove('hostingBill')
        ..remove('serverUse');
      service.workspace = {...service.workspace, 'usage': usage};
      await open(tester, at: '/insights');
      expect(find.textContaining('You spent about'), findsOneWidget);
      await scrollTo(tester, control(RegExp('^Platform\n')));
      expect(find.textContaining('Foreman.'), findsWidgets);
      await tap(tester, RegExp('^Platform\n'));
      expect(find.text('github-receiver'), findsOneWidget);
      expect(find.text('Memory'), findsNothing);
      expect(find.text('Idle time'), findsNothing);
    },
  );

  testWidgets('has no card about servers when none are sent', (tester) async {
    final usage = {...service.workspace['usage']! as Map<String, dynamic>}
      ..remove('servers');
    service.workspace = {...service.workspace, 'usage': usage};
    await open(tester, at: '/insights');
    expect(control(RegExp('^Foreman\n')), findsOneWidget);
    expect(control(RegExp('^Platform\n')), findsNothing);
  });

  testWidgets('counts only the models when a service sends no bills', (
    tester,
  ) async {
    final usage = {...service.workspace['usage']! as Map<String, dynamic>}
      ..remove('bills');
    service.workspace = {...service.workspace, 'usage': usage};
    await open(tester, at: '/insights');
    expect(find.text(r'You spent $1.47 in 30 days on models.'), findsOneWidget);
    await tap(tester, RegExp('^Foreman\n'));
    expect(find.text('Hosting is not counted yet.'), findsOneWidget);
  });

  testWidgets('signs out, and shows nothing that was still on its way', (
    tester,
  ) async {
    await open(tester, at: '/settings');
    final late = Completer<http.Response>();
    service.answer = (request) => request.method == 'POST'
        ? Future.value(http.Response('', 204))
        : late.future;
    await tester.pump(LiveClient.pause);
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

  testWidgets('keeps one question open, and shows a change at once', (
    tester,
  ) async {
    await open(tester, at: '/work');
    await wait(tester, 5);
    expect(service.questions, hasLength(2));
    expect(service.questions.last.url.queryParameters, {'wait': '1'});
    expect(service.questions.last.headers['if-none-match'], '"1"');
    expect(find.text('Weekly summary'), findsOneWidget);
    service.workspace = {...serviceExample, 'works': <Object>[]};
    await wait(tester);
    expect(find.text('No plans yet'), findsOneWidget);
  });

  testWidgets('does not hurry a service that does not hold the question', (
    tester,
  ) async {
    await open(tester);
    service
      ..answer = ((_) async => http.Response('', 304))
      ..workspace = serviceExample;
    await wait(tester, 4);
    expect(service.questions.length, lessThan(8));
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
    final asked = service.requests.length;
    service.workspace = {...serviceExample, 'works': <Object>[]};
    await tester.pump(LiveClient.pause * 5);
    expect(service.requests, hasLength(asked));
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(service.requests.length, greaterThan(asked));
  });

  testWidgets('says when Foreman does not answer, keeps what it had, and '
      'recovers', (tester) async {
    await open(tester, at: '/work');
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
    await open(tester, at: '/work');
    expect(find.text('Export a note'), findsOneWidget);
  });

  testWidgets('starts the build of the plan Didi sees, and says when it is '
      'not the newest', (tester) async {
    final work = (serviceExample['works'] as List).first as Map;
    final plan = {
      'version': 3,
      'hash': 'hash-3',
      'plan': 'Keep notes on the phone.',
      'productDirection': 'Notes are taken on the road.',
    };
    service.workspace = {
      ...serviceExample,
      'works': [
        {
          ...work,
          'stage': 'ready',
          'plan': plan,
          'needs': [
            {...(work['needs'] as List).first as Map, 'kind': 'approval'},
          ],
        },
      ],
    };
    var isNewest = false;
    final asked = <Object?>[];
    service.answer = (request) async {
      if (request.url.path != '/api/app/works/build') {
        return service.holdsUntilChanged(request);
      }
      asked.add(jsonDecode(request.body));
      return http.Response('', isNewest ? 204 : 409);
    };
    await open(tester, at: '/work');
    await tap(tester, RegExp(', needs you'));
    await tap(tester, 'Build it');
    expect(find.textContaining('The plan has changed'), findsOneWidget);

    isNewest = true;
    await tap(tester, 'Build it');
    expect(find.textContaining('The plan has changed'), findsNothing);
    expect(asked, [
      for (var tap = 0; tap < 2; tap++)
        {'workId': work['id'], 'version': 3, 'hash': 'hash-3'},
    ]);
  });

  testWidgets('starts a plan anyway when the work it waited for was stopped', (
    tester,
  ) async {
    Map<String, dynamic> offline({required bool ended}) => {
      ...serviceExample,
      'works': [
        for (final work
            in (serviceExample['works'] as List).cast<Map<String, dynamic>>())
          if ((work['waitsOn'] as List).isNotEmpty)
            {
              ...work,
              'stage': 'building',
              'needs': const <Object>[],
              'waitsOn': [
                {
                  'workId': 'search',
                  'title': 'Search in the notes',
                  'ended': ended,
                },
              ],
            },
      ],
    };
    service.workspace = offline(ended: false);
    await open(tester, at: '/work');
    expect(
      find.textContaining('Waits for Search in the notes'),
      findsOneWidget,
    );
    expect(find.text('Start it anyway'), findsNothing);

    service.workspace = offline(ended: true);
    await open(tester, at: '/work');
    await tap(tester, RegExp(', needs you.*Search in the notes'));
    expect(find.text('Search in the notes (stopped)'), findsOneWidget);
    await tap(tester, 'Start it anyway');
    final sent = service.requests.singleWhere(
      (request) => request.url.path == '/api/app/works/start-anyway',
    );
    final waiting = (serviceExample['works'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((work) => (work['waitsOn'] as List).isNotEmpty);
    expect(jsonDecode(sent.body), {'workId': waiting['id']});
  });

  testWidgets('changes the real settings, and shows what Foreman then says', (
    tester,
  ) async {
    final asked = <Object?>[];
    service.answer = (request) async {
      if (request.url.path != '/api/app/settings') {
        return service.holdsUntilChanged(request);
      }
      asked.add(jsonDecode(request.body));
      return http.Response('', 204);
    };
    await open(tester, at: '/settings');
    await tap(tester, RegExp('^Pause everything'));
    expect(asked, [
      {'name': 'paused', 'value': true},
    ]);

    final project = (serviceExample['projects'] as List).first as Map;
    service.workspace = {
      ...serviceExample,
      'projects': [
        {...project, 'paused': true},
      ],
    };
    await open(tester, at: '/settings/project/${project['id']}');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tap(tester, RegExp('^Pause this project'));
    expect(asked.last, {
      'name': 'paused',
      'value': false,
      'projectId': project['id'],
    });
  });

  test('gives a job another model by the name Foreman has for it', () async {
    final asked = <Object?>[];
    var status = 204;
    service.answer = (request) async {
      if (request.url.path != '/api/app/models') {
        return service.holdsUntilChanged(request);
      }
      asked.add(jsonDecode(request.body));
      return http.Response('', status);
    };
    final client = service.connect(HandSignIn());
    await client.useModel(TestedJob.plans, 'maker/model-2');
    expect(asked, [
      {'job': 'triage', 'model': 'maker/model-2'},
    ]);
    status = 409;
    await expectLater(
      client.useModel(TestedJob.plans, 'maker/model-3'),
      throwsA(isA<Problem>()),
    );
  });

  group('a new project', () {
    /// The main chat with Product's card, changed by [over].
    void proposes([Map<String, Object?> over = const {}]) =>
        service.workspace = {
          ...serviceExample,
          'conversations': _conversations(
            main: [
              {
                'kind': 'didi',
                'id': 'd1',
                'text':
                    'I want an app where my garden club shares notes and '
                    'photos of their plants',
              },
              {
                'kind': 'persona',
                'id': 'n1',
                'persona': 'product',
                'text':
                    'That needs a project of its own. Here is what I would '
                    'set up. Is the name right?',
                'card': {..._gardenNotes, ...over},
              },
            ],
          ),
          'works': <Object>[],
        };

    testWidgets('is made from one tap on its card', (tester) async {
      proposes();
      await open(tester);
      expect(find.text('garden-notes.didi.build'), findsOneWidget);
      await expectTappable(tester);
      await tap(tester, 'Create project');
      expect(_sentTo(service, 'projects/create'), [
        {'messageId': 'n1'},
      ]);
      proposes(_making);
      await wait(tester);
      expect(find.text('Create project'), findsNothing);
      expect(find.bySemanticsLabel('Code repository: done'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Web address: not there yet'),
        findsOneWidget,
      );
    });

    testWidgets('changes by talking about it', (tester) async {
      proposes();
      await open(tester);
      await tap(tester, 'Change');
      expect(tester.testTextInput.isVisible, isTrue);
      expect(_sentTo(service, 'projects/create'), isEmpty);
      proposes({'state': 'replaced'});
      await wait(tester);
      expect(find.text('Project updated below'), findsOneWidget);
      expect(find.text('Create project'), findsNothing);
    });

    testWidgets('says so when its card was replaced before the tap', (
      tester,
    ) async {
      proposes();
      await open(tester);
      service.answer = (request) async => request.method == 'POST'
          ? http.Response('', 409)
          : await service.holdsUntilChanged(request);
      await tap(tester, 'Create project');
      expect(find.textContaining('This project has changed.'), findsOneWidget);
      expect(find.text('Create project'), findsOneWidget);
    });

    testWidgets('goes on after a stop, unless its name is taken', (
      tester,
    ) async {
      proposes(_stopped);
      await open(tester);
      await tap(tester, 'Try again');
      expect(_sentTo(service, 'projects/create'), hasLength(1));
      proposes({
        ..._stopped,
        'problem': {
          'text': 'This name is already taken. Tell Product another one.',
          'canTryAgain': false,
        },
      });
      await wait(tester);
      expect(find.textContaining('already taken'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    for (final brightness in Brightness.values) {
      testWidgets('looks right in ${brightness.name}', (tester) async {
        for (final (name, over) in [
          ('new-project', const <String, Object?>{}),
          ('new-project-making', _making),
          ('new-project-stopped', _stopped),
          ('new-project-made', _made),
        ]) {
          proposes(over);
          await open(tester, brightness: brightness);
          await expectScreen(tester, '$name-${brightness.name}');
        }
      });
    }

    testWidgets('looks right with large text', (tester) async {
      proposes();
      await open(tester, textScale: 2);
      await expectScreen(tester, 'new-project-large-text');
    });
  });

  group('a drawing', () {
    /// The thread with the Designer's drawing, changed by [over].
    void draws([Map<String, Object?> over = const {}]) => service.workspace = {
      ...serviceExample,
      'conversations': {
        ..._conversations(),
        'thread-1': {
          'messages': [
            {
              'kind': 'persona',
              'id': 'p1',
              'persona': 'designer',
              'text': 'Shape it with the choices under the picture.',
              'card': {..._healthView, ...over},
            },
          ],
          'hasOlder': false,
          'typing': null,
        },
      },
    };

    Future<http.Response> sendsPicture(http.Request request) async =>
        request.method == 'GET' && request.url.path.endsWith('/drawings')
        ? FakeService.sends({'frame': 'The page'})
        : await service.holdsUntilChanged(request);

    setUp(() => service.answer = sendsPicture);

    Map<String, String> shown(WidgetTester tester) =>
        tester.widget<StillFrame>(find.byType(StillFrame)).shown;

    testWidgets('changes with every choice, and sends them with one tap', (
      tester,
    ) async {
      draws();
      await open(tester, at: '/thread/thread-1');
      expect(shown(tester), {'theme': 'light', 'part-1': '1', 'part-2': '2'});
      await expectTappable(tester);
      await tap(tester, 'Ring');
      await tap(tester, 'Plain list');
      expect(shown(tester), {'theme': 'light', 'part-1': '3', 'part-2': '1'});
      expect(
        find.bySemanticsLabel('Picture of Health view: Ring, Plain list'),
        findsOneWidget,
      );
      expect(_sentTo(service, 'drawings/pick'), isEmpty);
      final asked = service.requests.where(
        (request) => request.url.path.endsWith('/drawings'),
      );
      expect(asked.single.url.queryParameters, {
        'chatId': 'thread-1',
        'messageId': 'p1',
      });

      await tap(tester, 'Use this design');
      expect(_sentTo(service, 'drawings/pick'), [
        {
          'chatId': 'thread-1',
          'id': _isUuid,
          'messageId': 'p1',
          'choices': [2, 0],
        },
      ]);
    });

    testWidgets('opens with what Didi sent, and takes another choice', (
      tester,
    ) async {
      draws({
        'picked': [1, 0],
      });
      await open(tester, at: '/thread/thread-1');
      expect(shown(tester)['part-1'], '2');
      expect(find.text('The team has this design'), findsOneWidget);
      await tap(tester, 'Sentence');
      expect(find.text('The team has this design'), findsNothing);
      await tap(tester, 'Use this one now');
      expect(_sentTo(service, 'drawings/pick').single['choices'], [0, 0]);
    });

    testWidgets('makes way for a newer one', (tester) async {
      draws({'replaced': true});
      await open(tester, at: '/thread/thread-1');
      expect(find.text('Drawing updated below'), findsOneWidget);
      expect(find.byType(StillFrame), findsNothing);
    });

    testWidgets('can be asked for again when its picture did not load', (
      tester,
    ) async {
      draws();
      service.answer = (request) async => request.url.path.endsWith('/drawings')
          ? http.Response('', 502)
          : await service.holdsUntilChanged(request);
      await open(tester, at: '/thread/thread-1');
      expect(find.text('The picture did not load.'), findsOneWidget);
      service.answer = sendsPicture;
      await tap(tester, 'Try again');
      expect(find.byType(StillFrame), findsOneWidget);

      tester.widget<StillFrame>(find.byType(StillFrame)).onBroken();
      await tester.pumpAndSettle();
      await tap(tester, 'Try again');
      expect(find.byType(StillFrame), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('looks right in ${brightness.name}', (tester) async {
        draws();
        await open(tester, brightness: brightness, at: '/thread/thread-1');
        await expectScreen(tester, 'drawing-${brightness.name}');
        draws({
          'picked': [0, 1],
        });
        await open(tester, brightness: brightness, at: '/thread/thread-1');
        await expectScreen(tester, 'drawing-sent-${brightness.name}');
      });
    }

    testWidgets('looks right with large text', (tester) async {
      draws();
      await open(tester, textScale: 2, at: '/thread/thread-1');
      await expectScreen(tester, 'drawing-large-text');
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('looks right in ${brightness.name}', (tester) async {
      await open(tester, brightness: brightness, at: '/thread/thread-1');
      await expectScreen(tester, 'live-thread-${brightness.name}');
      service.answer = (_) async => FakeService.refuses();
      await open(tester, brightness: brightness);
      await expectScreen(tester, 'sign-in-${brightness.name}');
    });

    testWidgets('a request looks right in ${brightness.name}', (tester) async {
      service.workspace = asking((need) => withRequest(need, _stuck));
      await open(tester, brightness: brightness, at: '/work');
      await tap(tester, RegExp('^Weekly summary, needs you'));
      await expectScreen(tester, 'request-${brightness.name}');
      await tester.ensureVisible(control('What the team wrote'));
      await tester.pumpAndSettle();
      await tap(tester, 'What the team wrote');
      await tester.ensureVisible(control(RegExp('^Stop this work')));
      await tester.pumpAndSettle();
      await tap(tester, RegExp('^Stop this work'));
      await expectTappable(tester);
      await expectScreen(tester, 'request-open-${brightness.name}');
    });
  }
}

/// Work that the team could not finish, with what it would do.
const _stuck = {
  'card': {
    'from': 'team',
    'question': 'Stop this work, or try again?',
    'why': 'The developer tried three times and it failed each time.',
    'suggestion':
        'Stop it. The link is only in a made-up project we test with, so '
        'nobody will miss it.',
    'readTitle': 'What the team wrote',
    'choices': [
      {
        'label': 'Stop this work',
        'effect': "Nobody works on it anymore. This can't be undone.",
        'choice': 'stop',
        'options': <String>[],
        'hint': 'Say why, if you like',
        'defaultWords': 'Stop this work.',
      },
      {
        'label': 'Try again',
        'effect': 'The team starts another try and follows your advice.',
        'choice': 'approve',
        'options': <String>[],
        'hint': 'What should they do differently?',
        'defaultWords': null,
      },
    ],
  },
  'about': [
    {'title': 'What happened', 'text': 'The linked file is not there.'},
  ],
  'link': null,
};

/// A proposed project, as Foreman's service sends it (its test/app-chat.test.ts).
const _gardenNotes = {
  'kind': 'newProject',
  'name': 'Garden Notes',
  'purpose': 'Shared notes and photos for a garden club.',
  'address': 'garden-notes.didi.build',
  'holdsPersonalData': true,
  'storesFiles': true,
  'state': 'open',
  'steps': <Object>[],
  'problem': null,
};

/// A drawing, as Foreman's service sends it (its src/core/drawings.ts).
const _healthView = {
  'kind': 'drawing',
  'title': 'Health view',
  'height': 380,
  'parts': [
    {
      'name': 'What is loudest',
      'choices': ['Sentence', 'Coral tile', 'Ring'],
      'first': 0,
    },
    {
      'name': 'The other projects',
      'choices': ['Plain list', 'Small tiles'],
      'first': 1,
    },
  ],
  'picked': null,
  'replaced': false,
};

const _making = <String, Object?>{
  'state': 'making',
  'steps': [
    {'title': 'Database and photo storage', 'done': true},
    {'title': 'Code repository', 'done': true},
    {'title': 'Web address', 'done': false},
    {'title': 'First version of the site', 'done': false},
  ],
};

final _made = <String, Object?>{
  'state': 'made',
  'steps': [
    for (final step in _making['steps']! as List<Map<String, Object>>)
      {...step, 'done': true},
  ],
};

final _stopped = <String, Object?>{
  ..._making,
  'state': 'stopped',
  'problem': {
    'text':
        'This did not finish. What is made is kept, and trying again does '
        'the rest.',
    'canTryAgain': true,
  },
};

final _isUuid = matches(
  RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  ),
);

/// The bodies of the commands sent to [path].
List<Map<String, dynamic>> _sentTo(FakeService service, String path) => [
  for (final request in service.requests)
    if (request.method == 'POST' && request.url.path == '/api/app/$path')
      jsonDecode(request.body) as Map<String, dynamic>,
];

/// The example's conversations with another main chat.
Map<String, dynamic> _conversations({
  List<Map<String, dynamic>> main = const [],
  bool hasOlder = false,
  String? typing,
}) => {
  ...serviceExample['conversations'] as Map<String, dynamic>,
  'main': {'messages': main, 'hasOlder': hasOlder, 'typing': typing},
};

/// What Android does with the link the browser opens.
Future<void> _comeBack(WidgetTester tester, String query) async {
  await tester.binding.handlePushRoute('build.didi.foreman:/signed-in$query');
  await tester.pumpAndSettle();
}
