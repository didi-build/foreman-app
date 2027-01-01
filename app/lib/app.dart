import 'dart:async';

import 'package:flutter/services.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/platform/phone/phone_storage.dart';
import 'package:foreman_app/platform/updates/app_updates.dart';
import 'package:foreman_app/platform/updates/update_controller.dart';
import 'package:foreman_app/screens/appearance.dart';
import 'package:foreman_app/screens/chat_screen.dart';
import 'package:foreman_app/screens/client_scope.dart';
import 'package:foreman_app/screens/drafts.dart';
import 'package:foreman_app/screens/drawing_picture.dart';
import 'package:foreman_app/screens/insights_page.dart';
import 'package:foreman_app/screens/log_page.dart';
import 'package:foreman_app/screens/missing_page.dart';
import 'package:foreman_app/screens/opening_page.dart';
import 'package:foreman_app/screens/passkeys_screen.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/project_archiving.dart';
import 'package:foreman_app/screens/repositories_screen.dart';
import 'package:foreman_app/screens/settings_screen.dart';
import 'package:foreman_app/screens/sign_in_page.dart';
import 'package:foreman_app/screens/team_page.dart';
import 'package:foreman_app/screens/update_notice.dart';
import 'package:foreman_app/screens/works_screen.dart';
import 'package:foreman_app/screens/workspace_feed.dart';
import 'package:foreman_app/workspace/archiver.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ForemanApp extends StatefulWidget {
  const ForemanApp({
    required this.client,
    required this.storage,
    required this.openPage,
    required this.closedFrame,
    this.account,
    this.archiver,
    this.updates,
    this.notice,
    this.startsAt,
    super.key,
  });

  final ForemanClient client;
  final PhoneStorage storage;

  /// Opens a page outside the app.
  final Future<void> Function(Uri page) openPage;

  /// Shows a page that a model wrote.
  final ClosedFrame closedFrame;

  /// Null when there is nothing to sign in to, as on sample data.
  final Account? account;

  /// Null on sample data, whose projects have no repositories.
  final Archiver? archiver;

  /// Null where the app does not install its own new versions, such as on the web.
  final AppUpdates? updates;

  /// A quiet line at the top of the main chat.
  final String? notice;

  /// The first screen, when it is not the one the phone or the browser asks for.
  final String? startsAt;

  @override
  State<ForemanApp> createState() => _ForemanAppState();
}

class _ForemanAppState extends State<ForemanApp> {
  /// On a wide screen the app keeps the width of a large phone.
  static const double _widest = 480;

  late final _updates = UpdateController(widget.updates);
  late final _feed = WorkspaceFeed(widget.client);
  late final _archiving = ProjectArchiving(widget.client, widget.archiver);
  late final _drafts = Drafts(widget.storage);
  late final _appearance = Appearance(widget.storage);
  late final _router = GoRouter(
    initialLocation: widget.startsAt,
    routes: [
      GoRoute(
        path: Paths.chat,
        builder: (_, _) => _chat(mainChat),
        routes: [
          GoRoute(
            path: 'thread/:workId',
            builder: (_, state) => _chat(state.pathParameters['workId']!),
          ),
          GoRoute(
            path: 'work',
            builder: (_, state) => _withWorkspace(
              (workspace) => WorksScreen(
                workspace: workspace,
                projectId: state.uri.queryParameters[Paths.project],
                client: widget.client,
                openPage: widget.openPage,
              ),
            ),
          ),
          // The pages it replaced, for an address that Didi kept.
          for (final old in ['needs-me', 'plans', 'dashboard'])
            GoRoute(
              path: old,
              redirect: (_, state) =>
                  Paths.work(state.uri.queryParameters[Paths.project]),
            ),
          GoRoute(
            path: 'insights',
            builder: (_, _) => _withWorkspace(InsightsPage.new),
          ),
          GoRoute(
            path: 'team',
            builder: (_, _) => _withWorkspace(
              (workspace) => TeamPage(workspace, client: widget.client),
            ),
          ),
          GoRoute(
            path: 'settings',
            builder: (_, _) => _withWorkspace(
              (workspace) => SettingsScreen(
                workspace: workspace,
                client: widget.client,
                archiving: _archiving,
                account: widget.account,
                appearance: _appearance,
              ),
            ),
            routes: [
              GoRoute(
                path: 'log',
                builder: (_, _) =>
                    _withWorkspace((workspace) => LogPage(workspace.log)),
              ),
              GoRoute(
                path: 'passkeys',
                builder: (_, _) => _withWorkspace(
                  (_) => switch (widget.account?.passkeys) {
                    null => const MissingPage(),
                    final passkeys => PasskeysScreen(passkeys),
                  },
                ),
              ),
              GoRoute(
                path: 'repositories',
                builder: (_, _) => _withWorkspace(
                  (_) => switch (widget.archiver) {
                    final archiver? when archiver.canHoldKey =>
                      RepositoriesScreen(archiver, openPage: widget.openPage),
                    _ => const MissingPage(),
                  },
                ),
              ),
              GoRoute(
                path: 'project/:projectId',
                builder: (_, state) =>
                    _projectSettings(state.pathParameters['projectId']!),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Paths.signedIn,
        redirect: (_, state) {
          final code = state.uri.queryParameters['code'];
          unawaited(widget.account?.finishSignIn(code));
          return Paths.chat;
        },
      ),
    ],
    errorBuilder: (_, _) => const MissingPage(),
  );

  @override
  void dispose() {
    _router.dispose();
    _feed.dispose();
    _appearance.dispose();
    _updates.dispose();
    super.dispose();
  }

  Widget _chat(String conversationId) => _withWorkspace(
    (workspace) => ChatScreen(
      key: ValueKey(conversationId),
      workspace: workspace,
      conversationId: conversationId,
      client: widget.client,
      drafts: _drafts,
      openPage: widget.openPage,
      notice: widget.notice,
    ),
  );

  Widget _projectSettings(String projectId) => _withWorkspace((workspace) {
    final project = workspace.projects
        .followedBy(workspace.archived)
        .where((project) => project.id == projectId)
        .firstOrNull;
    return project == null
        ? const MissingPage()
        : ProjectSettingsScreen(
            workspace: workspace,
            project: project,
            client: widget.client,
            archiving: _archiving,
          );
  });

  /// Builds a screen again whenever the workspace changes.
  Widget _withWorkspace(Widget Function(Workspace) build) => ListenableBuilder(
    listenable: _feed,
    builder: (_, _) => switch (_feed.workspace) {
      null when _feed.isSignedOut => SignInPage(
        widget.account!,
        hasFailed: _feed.trouble == Trouble.signInFailed,
      ),
      null => OpeningPage(isUnreachable: _feed.trouble == Trouble.unreachable),
      final workspace => ClientScope(
        client: widget.client,
        openPage: widget.openPage,
        closedFrame: widget.closedFrame,
        child: build(workspace),
      ),
    },
  );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _appearance,
      builder: (_, appearance, _) => MaterialApp.router(
        title: 'Foreman',
        debugShowCheckedModeBanner: false,
        themeMode: appearance,
        theme: foremanTheme(ForemanColors.light),
        darkTheme: foremanTheme(ForemanColors.dark),
        routerConfig: _router,
        builder: (context, page) => _Frame(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _widest),
                child: Column(
                  children: [
                    _UnreachableLine(_feed),
                    // Its own container: a page hides what was drawn before it from screen
                    // readers, which would hide the line above.
                    Expanded(
                      child: Semantics(
                        container: true,
                        explicitChildNodes: true,
                        child: UpdateWatch(controller: _updates, child: page!),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Says over the page that what it shows may be old.
class _UnreachableLine extends StatelessWidget {
  const _UnreachableLine(this.feed);

  final WorkspaceFeed feed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: feed,
    builder: (context, _) {
      final showsOldData =
          feed.trouble == Trouble.unreachable && feed.workspace != null;
      if (!showsOldData) return const SizedBox.shrink();
      return Semantics(
        liveRegion: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: Space.s4,
            vertical: Space.s2,
          ),
          color: context.colors.soft,
          child: Text(
            'Foreman does not answer. This is what it last said.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ),
      );
    },
  );
}

/// The page's colour to the edges of the screen, with the phone's own icons readable on it.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icons = context.colors.brightness == Brightness.light
        ? SystemUiOverlayStyle.dark
        : SystemUiOverlayStyle.light;
    return AnnotatedRegion(
      value: icons.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        // Without this Android draws a grey band behind its three buttons.
        systemNavigationBarContrastEnforced: false,
      ),
      child: Material(color: context.colors.page, child: child),
    );
  }
}
