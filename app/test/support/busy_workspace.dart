import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/sample/sample_data.dart';
import 'package:foreman_app/workspace/types.dart';

const longTitle = 'Let the app answer every request that still opens Windmill';

/// A workspace where three projects need Didi, three are quiet, and a thread has more than one
/// persona waiting.
Workspace busyWorkspace() {
  const projects = ['Foreman', 'Foreman App', 'Form trial'];
  const quiet = ['Ankr', 'R2 test', 'rehearsal'];
  final works = [
    _work('answers', projects[1], longTitle, [
      Persona.designer,
      Persona.product,
    ]),
    _work('deploys', projects[0], 'Deploys approved by a merge', [
      Persona.product,
    ]),
    _work('models', projects[0], 'Run the models on DeepInfra', [
      Persona.product,
      Persona.developer,
    ]),
    _work('thanks', projects[2], 'Thank you page', [Persona.designer]),
    _work('graphs', projects[0], 'Insights graphs', const []),
  ];
  return createSampleWorkspace(DateTime.utc(2026, 12, 22, 15)).copyWith(
    projects: [
      for (final name in [...projects, ...quiet])
        Project(
          id: name,
          name: name,
          hosting: 'Cloudflare',
          packageRegistries: const [],
          hasFileStorage: false,
        ),
    ],
    works: works,
    conversations: {
      mainChat: const Conversation([]),
      for (final work in works) work.id: const Conversation([]),
    },
  );
}

Work _work(String id, String projectId, String title, List<Persona> waiting) =>
    Work(
      id: id,
      projectId: projectId,
      title: title,
      stage: WorkStage.building,
      planVersion: 1,
      team: const [Persona.product, Persona.developer],
      settled: const [],
      steps: const [],
      need: waiting.isEmpty
          ? null
          : OpenRequests([
              for (final persona in waiting)
                Request(id: '$id-${persona.name}', persona: persona, text: '?'),
            ], answerPage: 'https://example.com'),
    );
