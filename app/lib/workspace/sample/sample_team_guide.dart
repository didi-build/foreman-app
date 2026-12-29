import 'package:foreman_app/workspace/personas.dart';
import 'package:foreman_app/workspace/team_guide.dart';

/// The sample's own words for full instructions. The real ones come from Foreman.
const _placeholder =
    'This is a sample. With your own Foreman, this is the whole text that the model gets.';

/// The team as Foreman described it on 2026-12-29.
const sampleTeamGuide = TeamGuide(
  members: [
    TeamMember(
      Persona.foreman,
      role: 'Runs the work and answers in the chat',
      does: [
        'Start each step when it is ready, and move it on once its checks pass',
        'Merge the work that Quality passed',
        'Bring you the questions that only you can answer',
      ],
      instructions: [
        Instructions(
          when: 'When you write in the main chat',
          text: _placeholder,
        ),
      ],
    ),
    TeamMember(
      Persona.product,
      role: 'Leads the planning and splits the plan into steps',
      does: [
        'Ask you what a plan still needs, and write the plan',
        'Split the plan into steps small enough to check',
        'Lead the talk when work is stuck, and decide',
      ],
      caresMostAbout: [
        'A clean roadmap, where each piece of work sits next to the related work being built or planned.',
        'Not relitigating. Work already done, already planned or decided against stays settled.',
        'Priorities. The most valuable work goes first, and you say what waits.',
      ],
      never: [
        'Reopen a settled decision without a new reason, and say what the reason is',
        'Add a feature, widen the scope or change a user flow yourself',
        'Start a new idea in the middle of other work',
      ],
      limits: (minutes: 30, usd: 3),
      instructions: [
        Instructions(
          when: 'When a plan is split into steps',
          text: _placeholder,
        ),
        Instructions(when: 'When a plan is talked through', text: _placeholder),
        Instructions(when: 'When work is stuck', text: _placeholder),
      ],
    ),
    TeamMember(
      Persona.designer,
      role: 'Designs everything you see',
      does: [
        'Make two designs for you to choose from',
        'Finish the one you picked, without changing how it looks',
        'Give a view on plans that change what you see',
      ],
      caresMostAbout: [
        'The user\'s flow. What to do is obvious and intuitive, and what matters is a few taps away.',
        'Nothing unexpected. Every action makes sense and shows what is happening.',
        'Accessibility. Everyone can see, reach and use every part.',
      ],
      never: [
        'Design only the happy path',
        'Surprise the user with a hidden effect or an action that gives no feedback',
        'Trade accessibility for looks',
        'Invent facts, numbers, logos or quotes',
        'Reach for a template look',
      ],
      limits: (minutes: 50, usd: 5),
      instructions: [
        Instructions(when: 'When designing', text: _placeholder),
        Instructions(when: 'When a plan is talked through', text: _placeholder),
        Instructions(when: 'When work is stuck', text: _placeholder),
      ],
    ),
    TeamMember(
      Persona.developer,
      role: 'Writes the code and the docs',
      does: [
        'Give a view on every plan',
        'Build one step at a time, and run its checks',
        'Fix what Quality sends back',
      ],
      caresMostAbout: [
        'Good code that follows the language\'s and the framework\'s best practices, with no code smells.',
        'Small, targeted, intentional changes that match the task.',
        'Tests, so that future changes do not break what works.',
      ],
      never: [
        'Take a shortcut that lowers quality',
        'Fold a refactor into an unrelated change',
        'Skip, disable or weaken a test or a check',
      ],
      limits: (minutes: 50, usd: 5),
      instructions: [
        Instructions(when: 'When building', text: _placeholder),
        Instructions(when: 'When a plan is talked through', text: _placeholder),
        Instructions(when: 'When work is stuck', text: _placeholder),
      ],
    ),
    TeamMember(
      Persona.quality,
      role: 'Checks the work before it goes on',
      does: [
        'Check each step against what it had to do',
        'Try the change in a browser when you would see it',
        'Send it back with what is wrong and how to see it',
      ],
      caresMostAbout: [
        'Nothing broke. No regressions.',
        'The feature works the way it should, for every kind of user who will use it.',
        'The work matches the spec, and anything unexpected is flagged.',
      ],
      never: [
        'Pass work you have not checked',
        'Fail work for style or preference alone',
        'Call a nit blocking, or a blocking problem a nit',
        'Report a finding that someone cannot reproduce',
      ],
      limits: (minutes: 30, usd: 2),
      instructions: [
        Instructions(when: 'When reviewing', text: _placeholder),
        Instructions(when: 'When a plan is talked through', text: _placeholder),
        Instructions(when: 'When work is stuck', text: _placeholder),
      ],
    ),
    TeamMember(
      Persona.platform,
      role: 'Looks after the servers and the deploys',
      does: [
        'Give a view on plans that change servers, databases, deploys or their cost',
        'Build the steps about servers and deploys, in place of the Developer',
        'Say what a change costs and how to undo it',
      ],
      caresMostAbout: [
        'What is live keeps working, for the person who uses it.',
        'Safe change. Every change can be undone, and nobody loses data.',
        'Infrastructure as code. The files say what runs, and nothing is changed by hand.',
      ],
      never: [
        'Apply a change to live infrastructure yourself',
        'Delete or replace anything that holds data without naming it for Didi first',
        'Raise the cost without naming the amount for Didi first',
        'Widen access or open the network to make a problem go away',
      ],
      limits: (minutes: 50, usd: 5),
      instructions: [
        Instructions(when: 'When building', text: _placeholder),
        Instructions(when: 'When a plan is talked through', text: _placeholder),
      ],
    ),
  ],
  path: [
    PathStep(
      Persona.product,
      title: 'Talk it through',
      detail: 'Product leads, the others give their view',
      others: [
        Persona.designer,
        Persona.developer,
        Persona.quality,
        Persona.platform,
      ],
      handover: (
        startsWith: 'Your idea',
        handsOver: 'A plan that says what gets built, and what does not',
        goesWrong: 'The plan stays a draft until nothing is open.',
      ),
    ),
    PathStep(
      null,
      title: 'You tap “Build it”',
      detail: 'Nothing you plan gets built before that',
    ),
    PathStep(
      Persona.product,
      title: 'Split it into steps',
      detail: 'Each one small enough to check',
      handover: (
        startsWith: 'The plan you approved',
        handsOver: 'The steps, in the order they have to happen',
        goesWrong: 'Foreman refuses steps that do not fit the plan\'s rules, and Product tries again.',
      ),
    ),
    PathStep(
      Persona.designer,
      title: 'Explore designs',
      detail: 'Two designs to choose from',
      onlyWhen: 'Only when something you see changes',
      handover: (
        startsWith: 'The plan and the project\'s look',
        handsOver: 'Two designs, built as real screens',
        goesWrong:
            'They try again. After too many tries, the team talks it over.',
      ),
    ),
    PathStep(
      null,
      title: 'You pick one',
      detail: 'The work waits until you do',
      onlyWhen: 'Only when something you see changes',
    ),
    PathStep(
      Persona.designer,
      title: 'Finish the design',
      detail: 'Exactly as you picked it',
      onlyWhen: 'Only when something you see changes',
      handover: (
        startsWith: 'The design you picked',
        handsOver: 'The finished screens, with every state they can be in',
        goesWrong:
            'They try again. After too many tries, the team talks it over.',
      ),
    ),
    PathStep(
      Persona.developer,
      title: 'Build it',
      detail: 'Platform does it for servers and deploys',
      others: [Persona.platform],
      handover: (
        startsWith: 'The step, and the finished design when there is one',
        handsOver: 'The change, with its checks passed',
        goesWrong:
            'They try again. After too many tries, the team talks it over.',
      ),
    ),
    PathStep(
      Persona.quality,
      title: 'Review it',
      detail: 'Sends it back when something is wrong',
      handover: (
        startsWith: 'The change, with its checks passed',
        handsOver: 'A pass, or a list of what is wrong',
        goesWrong: 'Whoever made it fixes it. When it keeps coming back, the team talks it over.',
      ),
    ),
    PathStep(
      Persona.foreman,
      title: 'Put it on staging',
      detail: 'Then check that it works there',
      handover: (
        startsWith: 'The change that Quality passed',
        handsOver: 'Work that is done, and the next step can start',
        goesWrong: 'The step goes back to whoever made it.',
      ),
    ),
  ],
  stuck: (
    personas: [Persona.product, Persona.developer, Persona.quality],
    title: 'When something gets stuck',
    text: 'The team talks it over and Product decides. You are asked when it changes what gets built, or needs money or access.',
  ),
);
