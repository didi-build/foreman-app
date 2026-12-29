import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/team_guide.dart';

// What Foreman's service sends at `team-guide` (its ADR 0137, src/core/team-guide.ts there).

typedef _Json = Map<String, dynamic>;

TeamGuide readTeamGuideAnswer(Map<String, dynamic> sent) {
  final texts = sent['texts'] as _Json;
  final stuck = sent['stuck'] as _Json;
  final members = {
    for (final member in (sent['members'] as List).cast<_Json>())
      member['id']: member,
  };
  return TeamGuide(
    // In the app's own order. A member that is newer than this app shows once the app is updated.
    members: [
      for (final persona in Persona.values)
        if (members[persona.name] case final member?)
          _member(persona, member, texts),
    ],
    path: [
      for (final step in (sent['path'] as List).cast<_Json>()) _step(step),
    ],
    stuck: (
      personas: _personas(stuck['who']),
      title: stuck['title'] as String,
      text: stuck['text'] as String,
    ),
  );
}

Persona? _known(Object? id) => Persona.values.asNameMap()[id];

List<Persona> _personas(Object? ids) => [
  for (final id in ids! as List) ?_known(id),
];

TeamMember _member(Persona persona, _Json member, _Json texts) => TeamMember(
  persona,
  role: member['role'] as String,
  does: (member['does'] as List).cast(),
  caresMostAbout: (member['caresMostAbout'] as List).cast(),
  never: (member['never'] as List).cast(),
  limits: switch (member['limits']) {
    {'minutes': final int minutes, 'usd': final num usd} => (
      minutes: minutes,
      usd: usd,
    ),
    _ => null,
  },
  instructions: [
    for (final one in (member['instructions'] as List).cast<_Json>())
      Instructions(
        when: one['when'] as String,
        text: texts[one['text']] as String,
      ),
  ],
);

PathStep _step(_Json step) => PathStep(
  step['who'] == 'you' ? null : _known(step['who']) ?? Persona.team,
  others: _personas(step['with']),
  title: step['title'] as String,
  detail: step['detail'] as String,
  onlyWhen: step['onlyWhen'] as String?,
  handover: switch (step['handover']) {
    final _Json handover => (
      startsWith: handover['startsWith'] as String,
      handsOver: handover['handsOver'] as String,
      goesWrong: handover['goesWrong'] as String,
    ),
    _ => null,
  },
);
