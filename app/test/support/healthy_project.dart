import 'package:foreman_app/workspace/types.dart';

/// A project Foreman has looked at. Nothing is broken in it unless a test says so.
Project projectWith({
  String name = 'Notes',
  bool? mainPasses = true,
  int? securityHoles = 0,
  int? codeFindings = 0,
  List<PullRequest> pullRequests = const [],
}) => Project(
  id: name.toLowerCase(),
  name: name,
  repository: 'didi-build/${name.toLowerCase()}',
  hosting: 'Cloudflare',
  packageRegistries: const [],
  hasFileStorage: false,
  health: Health(
    mainPasses: mainPasses,
    pullRequests: pullRequests,
    securityHoles: securityHoles,
    codeFindings: codeFindings,
  ),
);

/// A project from a service that does not say, or that was just made.
const unseenProject = Project(
  id: 'new',
  name: 'New',
  repository: 'didi-build/new',
  hosting: 'Cloudflare',
  packageRegistries: [],
  hasFileStorage: false,
);

PullRequest pull(
  int number, {
  String title = 'build(deps): Bump the npm-minor group with 4 updates',
  bool isUpdate = true,
  bool? passes = true,
}) => PullRequest(
  number: number,
  title: title,
  isUpdate: isUpdate,
  passes: passes,
);
