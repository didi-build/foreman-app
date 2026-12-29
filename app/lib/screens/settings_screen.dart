import 'package:foreman_app/design/persona_avatar.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/settings_group.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/appearance.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/screens/project_archiving.dart';
import 'package:foreman_app/screens/runs_commands.dart';
import 'package:foreman_app/screens/undo_pill.dart';
import 'package:foreman_app/workspace/client.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/live/account.dart';
import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _appearances = [
  (value: ThemeMode.system, label: 'Same as phone'),
  (value: ThemeMode.light, label: 'Light'),
  (value: ThemeMode.dark, label: 'Dark'),
];
const _stuckTimes = [
  (value: 30, label: '30 minutes'),
  (value: 60, label: '1 hour'),
  (value: 120, label: '2 hours'),
];

String _minutesLabel(num minutes) => '$minutes minutes';
String _triesLabel(num tries) => '$tries tries';
String _spendLabel(num usd) => '\$$usd';

/// The choices, with what is set now among them even when it is not one of them.
List<({T value, String label})> _withCurrent<T extends num>(
  List<({T value, String label})> options,
  T? current,
  String Function(num) labelOf,
) => [
  ...options,
  if (current != null && !options.any((option) => option.value == current))
    (value: current, label: labelOf(current)),
];

const _team = {
  Persona.product: 'Shapes the idea and leads the talk',
  Persona.designer: 'Draws the screens and how it feels',
  Persona.developer: 'Builds it and keeps the code clean',
  Persona.quality: 'Tests it and tries to break it',
  Persona.platform: 'Looks after the servers and the deploys',
};

/// What holds for every project.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.workspace,
    required this.client,
    required this.appearance,
    required this.archiving,
    this.account,
    super.key,
  });

  final Workspace workspace;
  final ForemanClient client;
  final Appearance appearance;
  final ProjectArchiving archiving;

  /// Null when there is nothing to sign out of.
  final Account? account;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with RunsCommands {
  /// The archived projects whose repository is still open on GitHub.
  Set<String> _stillOpen = const {};

  @override
  void initState() {
    super.initState();
    _lookAtRepositories();
  }

  @override
  void didUpdateWidget(SettingsScreen old) {
    super.didUpdateWidget(old);
    final archived = {for (final Project(:id) in widget.workspace.archived) id};
    if (archived.length != old.workspace.archived.length ||
        !old.workspace.archived.every(
          (project) => archived.contains(project.id),
        )) {
      _lookAtRepositories();
    }
  }

  Future<void> _lookAtRepositories() async {
    final open = await widget.archiving.stillOpen(widget.workspace.archived);
    if (mounted) setState(() => _stillOpen = open);
  }

  Future<void> _archiveRepository(Project project) async {
    final ProjectArchiving(:isReady, :archiveRepository, :repositoryOf) =
        widget.archiving;
    if (await isReady) {
      await archiveRepository(repositoryOf(project)!);
      await _lookAtRepositories();
    } else if (mounted) {
      context.go(Paths.repositories);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Workspace(:settings, :projects, :archived, :today) = widget.workspace;

    /// What a changed row does.
    ValueChanged<T> changing<T>(SettingsChange Function(T) change) =>
        (value) => run(widget.client.changeSettings(change(value)));

    return PageFrame.section(
      title: 'Settings',
      workspace: widget.workspace,
      error: commandError,
      body: _Groups([
        SettingsGroup(
          title: 'Work',
          rows: [
            SwitchRow(
              'Pause everything',
              hint: 'Nothing new starts. What runs now finishes its step',
              on: settings.paused,
              onChanged: changing(
                (bool paused) => SettingsChange(paused: paused),
              ),
            ),
            SelectRow(
              'Tell me when a build is stuck',
              hint: 'This alert is not built yet',
              options: _withCurrent(
                _stuckTimes,
                settings.stuckAfterMinutes,
                _minutesLabel,
              ),
              value: settings.stuckAfterMinutes,
              onChanged: changing(
                (int minutes) => SettingsChange(stuckAfterMinutes: minutes),
              ),
            ),
            SelectRow(
              'Failed tries before the team steps in',
              options: _withCurrent(
                [
                  for (final tries in const [2, 3, 5])
                    (value: tries, label: _triesLabel(tries)),
                ],
                settings.failedTries,
                _triesLabel,
              ),
              value: settings.failedTries,
              onChanged: changing(
                (int tries) => SettingsChange(failedTries: tries),
              ),
            ),
            ValueRow(
              'Documentation sites the team may read',
              '${settings.docsSites} sites',
            ),
          ],
        ),
        SettingsGroup(
          title: 'Money',
          rows: [
            SelectRow(
              'Call me when a day passes',
              hint: 'Work keeps going. This call is not built yet',
              options: _withCurrent<num>(
                [
                  for (final usd in const [10, 25, 50])
                    (value: usd, label: _spendLabel(usd)),
                ],
                settings.dailySpendUsd,
                _spendLabel,
              ),
              value: settings.dailySpendUsd,
              onChanged: changing(
                (num usd) => SettingsChange(dailySpendUsd: usd),
              ),
            ),
          ],
        ),
        const SettingsGroup(
          title: 'Always yours',
          rows: [
            ValueRow(
              'Settling a plan',
              'You',
              hint: 'Nothing builds without your tap',
            ),
            ValueRow('Picking a design', 'You'),
            ValueRow('Releasing to real users', 'You'),
          ],
        ),
        SettingsGroup(
          title: 'The team',
          rows: [
            for (final MapEntry(key: persona, value: does) in _team.entries)
              _Member(persona, does),
          ],
        ),
        SettingsGroup(
          title: 'App',
          rows: [
            ValueListenableBuilder(
              valueListenable: widget.appearance,
              builder: (_, mode, _) => SelectRow(
                'Light or dark',
                options: _appearances,
                value: mode,
                onChanged: (mode) => widget.appearance.value = mode,
              ),
            ),
            if (widget.account?.passkeys != null)
              LinkRow(
                'Passkeys',
                hint: 'Sign in with your fingerprint or face',
                onOpen: () => context.go(Paths.passkeys),
              ),
            if (widget.archiving.canHoldKey)
              LinkRow(
                'Repositories on GitHub',
                hint: 'Archive them along with their project',
                onOpen: () => context.go(Paths.repositories),
              ),
            if (widget.account case final account?)
              LinkRow('Sign out', onOpen: () => run(account.signOut())),
          ],
        ),
        SettingsGroup(
          title: 'For developers',
          rows: [
            LinkRow(
              'Developer log',
              hint: 'What happened behind the scenes',
              onOpen: () => context.go(Paths.log),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Projects',
          rows: [
            for (final Project(:id, :name) in projects)
              LinkRow(
                name,
                onOpen: () => context.go(Paths.projectSettings(id)),
              ),
          ],
        ),
        if (archived.isNotEmpty)
          SettingsGroup(
            title: 'Archived',
            rows: [
              for (final project in archived) ...[
                ActionRow(
                  project.name,
                  hint: 'Archived ${dateLabel(project.archivedOn!, today)}',
                  action: 'Restore',
                  onAction: () => run(widget.archiving.restore(project)),
                ),
                if (_stillOpen.contains(project.id))
                  if (widget.archiving.canHoldKey)
                    ActionRow(
                      'Repository of ${project.name}',
                      hint: 'Still open on GitHub',
                      action: 'Archive',
                      onAction: () => run(_archiveRepository(project)),
                    )
                  else
                    ValueRow(
                      'Repository of ${project.name}',
                      '',
                      hint: 'Still open on GitHub. Your phone can archive it',
                    ),
              ],
            ],
          ),
      ]),
    );
  }
}

/// One project. In version 1 only its own pause can be set (Foreman's ADR 0125, choice 3).
class ProjectSettingsScreen extends StatefulWidget {
  const ProjectSettingsScreen({
    required this.workspace,
    required this.project,
    required this.client,
    required this.archiving,
    super.key,
  });

  final Workspace workspace;
  final Project project;
  final ForemanClient client;
  final ProjectArchiving archiving;

  @override
  State<ProjectSettingsScreen> createState() => _ProjectSettingsScreenState();
}

class _ProjectSettingsScreenState extends State<ProjectSettingsScreen>
    with RunsCommands {
  Future<void> _archive() async {
    final ProjectSettingsScreen(:archiving, :project) = widget;
    var repositoryToo = true;
    final taken = await run(() async {
      repositoryToo = await archiving.archive(project);
    }());
    if (!taken || !mounted) return;
    context.go(Paths.settings);
    showUndoPill(
      context,
      repositoryToo
          ? '${project.name} archived'
          : '${project.name} archived. Its repository is still open',
      undo: () => archiving.restore(project),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProjectSettingsScreen(:workspace, :project, :client) = widget;
    final settings = workspace.settings;
    final registries = project.packageRegistries.join(', ');
    return PageFrame.within(
      title: project.name,
      subtitle: 'Project settings',
      error: commandError,
      otherwise: Paths.settings,
      body: _Groups([
        SettingsGroup(
          title: 'Work',
          rows: [
            SwitchRow(
              'Pause this project',
              hint: settings.paused
                  ? 'Everything is paused already'
                  : 'Other projects keep going',
              on:
                  settings.paused ||
                  workspace.pausedProjectIds.contains(project.id),
              onChanged: settings.paused
                  ? null
                  : (paused) =>
                        run(client.pauseProject(project.id, paused: paused)),
            ),
          ],
        ),
        const QuietNote(
          'The rest follows the overall settings. Pause everything always wins.',
        ),
        SettingsGroup(
          title: 'Safety',
          rows: [
            const ValueRow(
              'Releasing to real users',
              'Always asks you',
              hint: 'This cannot be turned off',
            ),
            if (project.holdsPersonalData case final holds?)
              ValueRow('Holds personal data', holds ? 'Yes' : 'No'),
            ValueRow(
              'May download packages from',
              registries.isEmpty ? 'Nowhere' : registries,
            ),
          ],
        ),
        SettingsGroup(
          title: 'About',
          rows: [
            ValueRow('Runs on', project.hosting),
            ValueRow('File storage', project.hasFileStorage ? 'On' : 'Off'),
            ValueRow(
              'Cost this week',
              formatUsd(
                totalCost(
                  workspace.costs.where(
                    (entry) => entry.projectId == project.id,
                  ),
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'What the team remembers',
          rows: [
            if (project.memory case final memory?)
              _Memory(
                memory,
                onForget: () => run(client.forgetMemory(project.id)),
              )
            else
              const ValueRow(
                'Nothing yet',
                '',
                hint: 'Short notes from past chats show here',
              ),
          ],
        ),
        if (project.archivedOn case final archivedOn?)
          SettingsGroup(
            title: 'Archive',
            rows: [
              ActionRow(
                'This project is archived',
                hint: 'Since ${dateLabel(archivedOn, workspace.today)}',
                action: 'Restore',
                onAction: () => run(widget.archiving.restore(project)),
              ),
            ],
          )
        else if (project.canArchive)
          SettingsGroup(
            title: 'Archive',
            rows: [
              _Archive(
                _archive,
                hasRepository: widget.archiving.repositoryOf(project) != null,
              ),
            ],
          ),
      ]),
    );
  }
}

class _Groups extends StatelessWidget {
  const _Groups(this.groups);

  final List<Widget> groups;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: pagePadding.copyWith(bottom: undoPillRoom),
    itemCount: groups.length,
    separatorBuilder: (_, _) => const SizedBox(height: Space.s5),
    itemBuilder: (_, index) => groups[index],
  );
}

class _Member extends StatelessWidget {
  const _Member(this.persona, this.does);

  final Persona persona;
  final String does;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: Space.s3,
          children: [
            PersonaAvatar(persona, size: PersonaAvatarSize.large),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(persona.displayName, style: context.text.labelLarge),
                  Text(
                    does,
                    style: context.text.bodySmall!.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Memory extends StatelessWidget {
  const _Memory(this.memory, {required this.onForget});

  final String memory;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s3,
        children: [
          Text(memory),
          Text(
            'Written by the team, not approved by you.',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          OutlinedButton(onPressed: onForget, child: const Text('Forget this')),
        ],
      ),
    );
  }
}

class _Archive extends StatelessWidget {
  const _Archive(this.onArchive, {required this.hasRepository});

  final VoidCallback onArchive;

  /// Whether its repository on GitHub goes along.
  final bool hasRepository;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s3,
        children: [
          const Text(
            'Hides this project and its plans everywhere, and stops its work.',
          ),
          Text(
            '${hasRepository ? 'Your phone also archives its repository on GitHub, with your fingerprint. ' : ''}'
            'Nothing is deleted: its code, its site and its past costs stay. You can restore it '
            'any time.',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          OutlinedButton(
            onPressed: onArchive,
            child: const Text('Archive this project'),
          ),
        ],
      ),
    );
  }
}
