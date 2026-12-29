import 'dart:async';

import 'package:foreman_app/design/face_strip.dart';
import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/member_card.dart';
import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/plan_path.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/team_guide.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// Who is on the team, and how a plan gets built (Foreman's ADR 0137). For reading only.
class TeamPage extends StatefulWidget {
  const TeamPage(this.workspace, {required this.client, super.key});

  final Workspace workspace;
  final ForemanClient client;

  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  TeamGuide? _guide;
  bool _failed = false;
  Persona? _chosen;

  @override
  void initState() {
    super.initState();
    unawaited(_read());
  }

  Future<void> _read() async {
    TeamGuide? guide;
    try {
      guide = await widget.client.readTeamGuide();
    } on Object {
      // No signal, or a Foreman that does not send this yet.
    }
    if (!mounted) return;
    setState(() {
      _guide = guide;
      _failed = guide == null;
    });
  }

  void _tryAgain() {
    setState(() => _failed = false);
    unawaited(_read());
  }

  void _choose(Persona? persona) => setState(() => _chosen = persona);

  @override
  Widget build(BuildContext context) => PageFrame.section(
    title: 'Team',
    workspace: widget.workspace,
    body: ListView(
      padding: pagePadding.copyWith(left: Space.s2, right: Space.s2),
      children: switch (_guide) {
        null when _failed => [
          const QuietNote('The team did not load.'),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _tryAgain,
              child: const Text('Try again'),
            ),
          ),
        ],
        null => const [QuietNote('Getting the team.')],
        final guide => _parts(guide),
      },
    ),
  );

  List<Widget> _parts(TeamGuide guide) {
    final chosen = guide.members
        .where((member) => member.persona == _chosen)
        .firstOrNull;
    return [
      FaceStrip(
        [for (final member in guide.members) member.persona],
        chosen: _chosen,
        onChoose: _choose,
      ),
      const SizedBox(height: Space.s2),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.s2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Fold(
              isOpen: chosen != null,
              child: chosen == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: Space.s3),
                      child: MemberCard(
                        chosen,
                        key: ValueKey(chosen.persona),
                        onClose: () => _choose(null),
                      ),
                    ),
            ),
            PlanPath(guide.path),
            const SizedBox(height: Space.s3),
            _WhenStuck(guide.stuck),
          ],
        ),
      ),
    ];
  }
}

class _WhenStuck extends StatelessWidget {
  const _WhenStuck(this.stuck);

  final ({List<Persona> personas, String title, String text}) stuck;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    spacing: Space.s2,
    children: [
      Row(
        spacing: Space.s3,
        children: [
          PersonaStack(stuck.personas, edge: context.colors.card),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(stuck.title, style: context.text.labelLarge),
            ),
          ),
        ],
      ),
      Text(stuck.text, style: context.text.labelMedium),
    ],
  );
}
