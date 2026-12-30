import 'package:foreman_app/design/fold.dart';
import 'package:foreman_app/design/health_tiles.dart';
import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/surface_card.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/workspace/health.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// What needs a look in the repositories, on top of the plans: what is broken is one large tile,
/// and the rest is small and quiet. Nothing at all until Foreman has looked.
class ProjectHealth extends StatefulWidget {
  const ProjectHealth(
    this.projects, {
    required this.projectId,
    required this.onProject,
    required this.openPage,
    required this.onFix,
    super.key,
  });

  final List<Project> projects;

  /// Null for every project.
  final String? projectId;
  final ValueChanged<String> onProject;
  final ValueChanged<Uri> openPage;
  final ValueChanged<HealthProblem> onFix;

  @override
  State<ProjectHealth> createState() => _ProjectHealthState();
}

class _ProjectHealthState extends State<ProjectHealth> {
  HealthPart? _open;

  @override
  Widget build(BuildContext context) {
    final ProjectHealth(:projects, :projectId, :onFix) = widget;
    final seen = [
      for (final project in projects)
        if (project.health != null &&
            (projectId == null || project.id == projectId))
          project,
    ];
    if (seen.isEmpty) return const SizedBox.shrink();

    final worst = _worstOf(seen);
    final others = worst == null ? 0 : problemsOf(worst.project).length - 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (worst != null) ...[
            AlarmTile(
              eyebrow: projectId == null ? worst.project.name : 'To fix',
              title: worst.title,
              // In one project the small tiles say what else there is.
              more: projectId == null && others > 0
                  ? 'And $others more in this project'
                  : null,
              action: 'Fix it',
              onTap: () => onFix(worst),
            ),
            const SizedBox(height: Space.s2),
          ],
          if (projectId == null)
            TileRows([
              for (final project in seen)
                if (project.id != worst?.project.id) _projectTile(project),
            ])
          else
            ..._parts(seen.single, worst),
        ],
      ),
    );
  }

  Widget _projectTile(Project project) {
    final status = statusOf(project)!;
    return QuietTile(
      name: project.name,
      status: status.text,
      weight: _weightOf(status),
      onTap: () => widget.onProject(project.id),
    );
  }

  List<Widget> _parts(Project project, HealthProblem? worst) => [
    TileRows([
      for (final part in HealthPart.values)
        _partTile(part, statusOfPart(project.health!, part, shown: worst)),
    ]),
    Fold(
      isOpen: _open != null,
      child: Padding(
        padding: const EdgeInsets.only(top: Space.s2),
        child: switch (_open) {
          null => const SizedBox.shrink(),
          HealthPart.updates => _Updates(project, openPage: widget.openPage),
          final part => _Scan(project, part, openPage: widget.openPage),
        },
      ),
    ),
  ];

  Widget _partTile(HealthPart part, HealthStatus status) => QuietTile(
    name: part.title,
    status: status.text,
    weight: _weightOf(status),
    expanded: _open == part,
    onTap: () => setState(() => _open = _open == part ? null : part),
  );
}

/// The first project's when two are as bad.
HealthProblem? _worstOf(List<Project> projects) {
  // The order in which a project's own problems are sorted.
  const order = [
    null,
    HealthPart.security,
    HealthPart.codeScan,
    HealthPart.updates,
  ];
  HealthProblem? worst;
  for (final project in projects) {
    final problem = problemsOf(project).firstOrNull;
    if (problem == null) continue;
    if (worst == null ||
        order.indexOf(problem.part) < order.indexOf(worst.part)) {
      worst = problem;
    }
  }
  return worst;
}

TileWeight _weightOf(HealthStatus status) => switch (status) {
  HealthStatus(isBroken: true) => TileWeight.broken,
  HealthStatus(needsLook: true) => TileWeight.needsLook,
  _ => TileWeight.quiet,
};

class _Updates extends StatelessWidget {
  const _Updates(this.project, {required this.openPage});

  final Project project;
  final ValueChanged<Uri> openPage;

  @override
  Widget build(BuildContext context) {
    final pulls = project.health!.pullRequests;
    if (pulls.isEmpty) {
      return const SurfaceCard(children: [Text('No update waits.')]);
    }
    return SurfaceCard(
      children: [
        for (final pull in pulls)
          _GitHubRow(
            title: plainTitle(pull),
            detail: checksOf(pull),
            isBroken: pull.passes == false,
            onTap: switch (pageOf(project, pull)) {
              null => null,
              final page => () => openPage(page),
            },
          ),
      ],
    );
  }
}

/// Security, or the code scan.
class _Scan extends StatelessWidget {
  const _Scan(this.project, this.part, {required this.openPage});

  final Project project;
  final HealthPart part;
  final ValueChanged<Uri> openPage;

  @override
  Widget build(BuildContext context) {
    final problem = problemsOf(project)
        .where((problem) => problem.part == part)
        .firstOrNull;
    final health = project.health!;
    final isSecurity = part == HealthPart.security;
    final isOff =
        (isSecurity ? health.securityHoles : health.codeFindings) == null;
    return SurfaceCard(
      children: [
        if (problem != null)
          _GitHubRow(
            title: problem.title,
            detail: 'See it on GitHub',
            isBroken: true,
            onTap: () => openPage(problem.page),
          )
        else
          Text(switch ((isSecurity, isOff)) {
            (true, true) =>
              'GitHub does not look for known security holes here yet.',
            (true, false) =>
              'No serious known security hole in what this project ships.',
            (false, true) => 'No code scan runs here yet.',
            (false, false) => 'The code scan found nothing serious.',
          }),
      ],
    );
  }
}

/// One thing, with its page on GitHub behind it.
class _GitHubRow extends StatelessWidget {
  const _GitHubRow({
    required this.title,
    required this.detail,
    required this.isBroken,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool isBroken;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: touchTarget),
      child: Row(
        spacing: Space.s2,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.labelMedium),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(
                    color: isBroken ? colors.problem : colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            LineIcon(LineIcons.forward, color: colors.textMuted, size: 18),
        ],
      ),
    );
    return switch (onTap) {
      null => row,
      final onTap => Tappable(onTap: onTap, hint: 'Opens GitHub', child: row),
    };
  }
}
