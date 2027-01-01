# Design brief

Didi answered the open choices in an interview on 2026-12-05. The rest comes from Foreman's
decisions on this app (ADR 0115, ADR 0116 and ADR 0125 in the foreman repository). A line marked Open is
the Designer's to propose in a design item's options; once Didi picks an option, that choice is
written here as Locked.

## 1. Product and users

- One person: Didi, who runs Foreman. Nobody else signs in.
- On a phone first, often on the move and sometimes with no signal. The app installs to the home
  screen and opens with no network.
- Didi comes to do three things: talk an idea through with the team, see what needs them, and
  follow the work through to staging.
- Sections, in the menu: Chat, Work with its open threads, Insights, Team, each project, and
  Settings.

## 2. Personality

Warm, friendly and clear, a little playful, never corporate. An app
checked many times a day: the characters give it cheer, the words stay plain, and each screen has
one obvious next step.

## 3. References and anti-references

Learn from, never copy:

- Phone system apps, such as iOS Notes and Reminders: native-feeling, plain, familiar controls.
  The app should feel at home on the phone.
- Editorial reading apps: long text set well, with strong typography and white space. The chat
  is mostly plans and questions to read.

Avoid:

- The generic template look: rows of stat cards, purple gradients, stock icons, glass effects.
- Corporate enterprise screens: dense toolbars, many greys and borders, small type.

## 4. Visual system

- Colours: the page is calm, and the colour comes from the personas. The values live in
  `app/lib/design/tokens.dart`, each with a light and a dark value. **Locked:** on 2026-12-22
  Didi picked this look, "Character colours", from four on the agreed layout.

  | Persona   | Tint    | Name and progress, light | Name and progress, dark |
  | --------- | ------- | ------------------------ | ----------------------- |
  | Foreman   | #FFC233 | #7A5200                  | #FFC848                 |
  | Product   | #FF8A5C | #A34A06                  | #F7A75F                 |
  | Designer  | #F58BD0 | #B3195D                  | #FF8DBD                 |
  | Developer | #6AA2FF | #1D4FD8                  | #93B4FF                 |
  | Quality   | #4FCF86 | #13733A                  | #74D699                 |
  | Platform  | #35C4CF | #0B6870                  | #6FD6DE                 |

  A persona's bubbles are its tint mixed into the card colour, 30 percent in light and 20 in dark.
  A work card's edge and progress take the colour of whoever is on it now. Didi's own messages and
  the main buttons are near black in light and near white in dark.

- Charts have colours of their own, so no column looks like a persona: blue, then green,
  then orange, and grey for the rest (`chartColors` in `tokens.dart`). They were checked for colour blindness, and each
  is at least 3:1 on a card. The list under a chart names them.
- Characters: Locked. Each persona is a blob character with one accessory: Foreman's hard hat,
  Product's leaf, the Designer's beret, the Developer's headphones, Quality's glasses and
  Platform's tool belt (added 2026-12-29). A thread
  with more than one persona shows them stacked.
- Typeface: Locked. Nunito, part of the same look, shipped inside the app so it opens with no network, with
  the system fonts behind it. Body text is 16 pixels at the phone's default text size.
- Spacing: one scale on a base of 4 pixels, in `app/lib/design/tokens.dart`.
- Shapes: round corners, thin outlines on cards, soft shadows only under what floats.
- Light and dark: Locked. Both, following the phone's setting unless Didi picks one in Settings.

## 5. Layout and platform

- Locked: phone first, designed at 375 pixels wide, and the safe areas of a phone with a notch
  and a home bar respected.
- Locked: the app opens on the main chat. A menu button at the top left opens the sections and the
  projects, and there are no bottom tabs.
- Locked: what needs Didi is one bar over the top of the main chat, such as "2 need you", which opens
  in place. Didi picked it on 2026-12-29 over a row of thread pills. The suggestions float over the
  end of the chat as pills with nothing behind them, so the chat shows between them.
- Open: how wider screens use the space.

## 6. Motion

Locked: minimal, only to show change. Short fades and slides when something appears, moves or
updates, such as a new message or a card that opens. The characters breathe and blink, and move
faster while they work. Reduced motion is always respected and stops all of it.

## 7. Voice and words

- Locked: plain, short sentences in sentence case ("Build it"). No em dashes.
- One word per thing, using Foreman's own terms: plan, item, run, project, the Council, Triage,
  Needs you, approval, pull request, staging, Done.
- Costs in US dollars, such as $0.42.
- Sample content is Foreman's own kind of work: plans and items for projects such as form-trial
  and launchpad, their runs and costs. Placeholders are marked as placeholders.

## 8. Components and patterns

- Each component is a catalog component: the assistant composes chat screens from components and
  their inputs, so each one must stand alone and stay readable with any valid input, including
  long text and empty values. A screen never draws markup a model wrote, except a drawing's picture,
  in its closed frame ([ADR 0011](../docs/decisions/0011-drawings-in-a-closed-frame.md)).
- Locked patterns, from the prototype Didi agreed to on 2026-12-22:
  - The main chat is never blocked by one task. An idea opens its own thread, and each thread has
    its own queue.
  - A persona who joins a thread says why in one line. They ask one question at a time, with
    choices to tap, the recommended one filled in. Didi can always write an answer instead.
  - One card shows a piece of work everywhere. It opens in place, never on a new screen: what was
    settled, the steps, their tasks and the personas' notes.
  - A request says who asks, one question, why it waits for Didi and what the team suggests. Each
    answer says what it does. One tap opens it and the button inside sends it, so a stray tap
    decides nothing. The team's long text folds away. A request the app cannot take yet has "Answer
    in Windmill" instead. Didi approved this on 2026-12-28.
  - What the personas decide as a group comes from "the team", with their four faces as one icon.
    Didi never reads "the Council".
  - A new project starts in the main chat, which Didi approved from a picture on 2026-12-30. Its card
    says the name, what it is for, the address, whether it holds personal data and stores photos or
    files, and what can't be undone, above "Create project". "Change" goes to the message box, since
    a card changes by talking. After the tap the same card ticks off what is there. A stop says so
    in one sentence, with "Try again" when that helps. An older card says "Project updated below".
  - A drawing is one large picture of a screen, as wide as the chat, which Didi asked for on
    2027-01-01. Under it are the choices for each of its parts, side by side, and every tap changes
    the picture at once. The choices are the app's own buttons. Only "Use this design" sends them,
    so trying things out decides nothing. Then the card says "The team has this design" until Didi
    chooses something else. An older drawing says "Drawing updated below".
  - A thread shows only the newest card of its plan. An older one says "Plan updated below".
  - Suggestions start with the likeliest next steps. "What needs me?", "What is running?" and
    "What did it cost?" are always there.
  - A number on the menu, its Work tile and each project says how many things wait for Didi.
  - A newer version of the app is a slim pill that floats over the header, so nothing moves when
    it appears. It keeps clear of the header's button and stays under an open menu. One tap
    downloads and installs it, the pill fills as it downloads, and its cross hides it.
  - Every page has the header of the chat: the menu on the left, no line under it and no settings
    on the right, as Didi asked on 2026-12-28. A page that another page opens, such as a thread or
    one project's settings, has the way back in place of the menu.
  - The menu is tiles, as Didi picked on 2026-12-28. An arrow on the Work tile opens the open
    threads in place, as Didi asked on 2026-12-29; the rest of the tile leads to the Work page, and
    the Chat tile only to the chat. Insights and Team share the row under it. A project that needs
    Didi is a short tile, with who waits, and the quiet projects fold under them. When no project
    needs Didi there is no "Projects" heading, only the folded row, as Didi asked on 2026-12-29. A
    thread shows every persona who waits, and a title that is too long slides to its end and back
    once and can be swiped. Settings stays at the bottom. With large text, each tile takes a whole
    row.
  - The threads in the menu are sorted by whose turn it is: "Waiting for you" with a dot, "The team
    is on it" with a progress ring, "Blocked" with a barred circle and what it waits for, and "Not
    moving now" with a pause and the reason.
  - A plan that waits for other work says "Blocked" and lists it under "Waits for". The work it
    waits for lists the plan under "Holds up". A line joins them, and a tap on either opens it right
    there. A blocked plan starts by itself, or at once with "Start it anyway".
    When the work it waits for was stopped, it needs Didi, and the menu's dot says so.
  - Work is one page, which Didi picked on 2026-12-29 in place of Needs me and Plans, because the two
    overlapped. It sorts every plan into Needs you, Proposed, Active, Done and Closed. Each plan is
    there once, and the last two start folded.
  - On top of Work is the projects' health (foreman ADR 0140), which Didi picked on 2026-12-30 after
    earlier drawings were too much to take in. The worst thing that is broken is the only large and
    coloured tile, coral with dark text in light and dark, and "Fix it" asks for it in the main chat
    in Didi's name. Everything else is a small grey tile: bold when something waits, coral when it is
    broken too, muted when it is fine or off. In all projects there is one per project; in one
    project they are Updates, Security and Code scan, and each opens in place. With nothing broken
    only the small ones show. Three in a row, two or one with large text.
  - An item opens in place, never on a new screen, as Didi asked on 2026-12-29. That holds on the Work
    page, in the menu and in the bar over the chat. What Didi has to answer comes first and the
    details after it, except for a plan, which Didi reads before "Build it". "Talk about it" is the
    way to its thread.
  - An open plan can be closed from its card, as "Won't do" or "Already done", which Didi approved
    on 2026-12-28. The choice opens in place, and only "Close it" does it. A closed plan folds
    under Closed in Work with "Reopen", and in a chat its card stays where it is.
  - A project is archived from its own settings, with no second question, since nothing is lost. It
    waits at the end of Settings with "Restore".
  - Its repository on GitHub goes along, from the phone and with a fingerprint (ADR 0010). Under an
    archived project, a second row says when its repository is still open.
  - What closes or archives says so for a few seconds in a pill over the end of the page, with
    "Undo".
  - Team is its own section, for reading only (foreman ADR 0137). Didi picked "The path" from three
    drawings on 2026-12-29. Its tile in the menu shows the characters in place of an icon.
  - On Team, everyone's face is at the top. A tap opens that member in place, in their colour: what
    they do, care about and never do and their limits in plain words, then the full instructions,
    folded, word for word as the model gets them.
  - Under the faces is how a plan gets built: a path from character to character. Didi's own steps
    have a "You" mark, steps that a plan may skip sit on a soft band that says when they happen,
    and a step opens in place to what it starts with, what it hands over and what happens when it
    goes wrong. All of it comes from Foreman, so a new persona or step shows by itself.
  - Insights is its own section. Each part says what it does not cover.
  - Insights is told by the team, which Didi picked from four looks on 2026-12-29. Each card is in a
    persona's colour, with their character, one sentence in their words and a small graph. The
    sentence is made from the numbers, and says so when it is too early or nothing was measured.
  - Everything in Insights opens in place, never on a page of its own: the details take the place of
    the small graph. What has several graphs shows them as a carousel: a swipe or an arrow shows the
    next. Didi asked for this on 2026-12-28.
  - Foreman tells what everything costs. Opened, it is all costs by day and by part.
  - "Models" opens graphs of spending, requests and tokens. The projects are filters above them, and
    none switched on means everything. A touch on a column shows its amount. A model keeps its
    colour when a filter changes.
  - "DigitalOcean" opens its own bill for the month. Its cost in the overview is the real bill with
    tax (foreman D-649).
  - Quality tells how the team does, which answers one question, "Is the team set up well?", and
    says what its numbers cannot tell. The reason for the answer shows before the card opens.
  - The team tells which model is best for which job, from the weekly model test. Didi picked this
    from three drawings on 2026-12-29. Closed, it shows the three jobs with most to say, each with
    the model in use and its score. It names another model only when that one did clearly better, or
    as well for half the price or less. Opened, one of the seven jobs is picked above the graphs,
    which are its right answers, the price of a right answer, and the weeks. That price is what Didi
    asked the test to answer on 2026-12-31: all that a model cost, divided by its right answers. In a
    job, a model keeps its colour in all three graphs, and Claude is grey. A model tested in an
    earlier week keeps its last score, with that week named. It says when there are too few answers
    to compare. A model that the job could also use opens in place, with what a right answer cost
    and a button that gives it the job. The change can be taken back.
  - Platform tells how the servers do: the memory in use and the idle time of each over 7 days (a tap
    picks other hours), with each server's highest memory in those days as a share and its time.
    Below it is a carousel of the servers: the price, the size and what runs on each.
  - Product tells how much waits for Didi, which is the live number. Opened, the daily report is a
    line for each measure over the days, each on its own scale because their units differ. A touch on
    a day shows its details, and the newest day is chosen at first.
  - A setting whose alert is not built says so.
- Network states are part of the design: offline, a message waiting to send, and the chat catching
  up. They come with the real service.

## 9. Accessibility

- Contrast is measured in both themes: at least 4.5:1 for text, 3:1 for large text and for
  controls.
- Every control has a visible focus state and a label a screen reader can read, icons included.
- Touch targets of at least 44 pixels.
- Text grows with the phone's text size setting without breaking the layout.

## 10. Do's and don'ts

Do:

- One clear main action per screen.
- Show state plainly: what is waiting, what is stuck, what is done.

Don't:

- Use the looks listed under Avoid.
- Add decoration that does not help Didi read or act.

Out of scope for design for now:

- Answering in the app what is about money, access, deletion, addresses, messages to people, rules
  or production: these stay on Windmill's pages until the app asks for a passkey at the tap.
- Sign-in screens, until the plan that adds sign-in.
- The Map, until its plan.
