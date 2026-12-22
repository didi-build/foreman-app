# Design brief

Didi answered the open choices in an interview on 2026-12-05. The rest comes from Foreman's
decisions on this app (ADR 0115 and ADR 0116 in the foreman repository). A line marked Open is
the Designer's to propose in a design item's options; once Didi picks an option, that choice is
written here as Locked.

## 1. Product and users

- One person: Didi, who runs Foreman. Nobody else signs in.
- On a phone first, often on the move and sometimes with no signal. The app installs to the home
  screen and opens with no network.
- Didi comes to do three things: shape a plan with the Council and submit it, see what needs them,
  and follow the work through to Done.
- Sections, in the order they are built: Chat first, then Needs you and Board, then Map (the
  running system).

## 2. Personality

Warm, friendly and clear, a little playful, never corporate (Didi's pick, 2026-12-22). An app
checked many times a day: colour and shape give it cheer, the words stay plain, and each screen has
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

- Colours: Locked, from Didi's pick on 2026-12-22 (rounded, colourful blocks), which replaces the
  plain-notes pick of 2026-12-07. The values live in `components/tokens.css`. Each tile colour has
  one job, so colour still says what a thing is:

  | Name            | Value   | Used for                                             |
  | --------------- | ------- | ---------------------------------------------------- |
  | tile-didi       | #FF8FB1 | Didi's messages, and whatever needs Didi             |
  | tile-good       | #B8E986 | the recommended choice, and milestones that are done |
  | tile-choice     | #8FD6FF | other choices                                        |
  | tile-choice-alt | #FFC93C | a third choice, and something stuck                  |
  | tile-plan       | #4A35D9 | the plan card, with white text                       |
  | ink             | #231942 | text on every tile but the plan card                 |

  The project tiles on the first screen use blue, green and yellow in turn, with no meaning.
  Tiles look the same in light and dark. Only these change:

  | Name       | Light   | Dark    | Used for                            |
  | ---------- | ------- | ------- | ----------------------------------- |
  | page       | #FFE9C7 | #171029 | the page background                 |
  | card       | #FFFFFF | #2B2147 | plain cards, tags and the reply box |
  | text       | #231942 | #FFF3DF | body text and headings              |
  | text-muted | #5D5478 | #B9AED6 | secondary text                      |
  | action     | #231942 | #FFE9C7 | the main button                     |

- Typeface: Locked, from the same pick: Gabarito, shipped inside the app so it opens with no
  network, with the system fonts behind it. Body text is 18 pixels.
- Spacing: one scale on a base of 4 pixels, in `components/tokens.css`.
- Shapes: Locked, from the same pick: large round corners, solid colour, no outlines and no
  shadows.
- Light and dark: Locked. Both, following the phone's setting. Every option shows both.

## 5. Layout and platform

- Locked: phone first, designed at 375 pixels wide, and the safe areas of a phone with a notch
  and a home bar respected.
- Locked: bottom tabs within thumb reach: Chat, Needs you, Board, and Map. A section that is not
  built yet has no tab.
- Open: how wider screens use the space.

## 6. Motion

Locked: minimal, only to show change. Short fades and slides when something appears, moves or
updates, such as the plan card filling in or a new milestone line. Nothing decorative. Reduced
motion is always respected.

## 7. Voice and words

- Locked: plain, short sentences in sentence case ("Submit plan"). No em dashes.
- One word per thing, using Foreman's own terms: plan, item, run, project, the Council, Triage,
  Needs you, approval, pull request, staging, Done.
- Costs in US dollars, such as $0.42.
- Sample content is Foreman's own kind of work: plans and items for projects such as form-trial
  and launchpad, their runs and costs. Placeholders are marked as placeholders.

## 8. Components and patterns

- Each component is a catalog component: the assistant composes chat screens from components and
  their inputs, so each one must stand alone and stay readable with any valid input, including
  long text and empty values. A screen never draws markup a model wrote.
- Patterns already decided for the chat:
  - The Council asks one question at a time, with 2 to 4 choices to tap, its recommendation
    marked, and "Answer in my own words".
  - The plan card is pinned at the top and fills in as Didi answers (title, plan, product
    direction, whether it needs Didi). A tap opens it full screen, and each part can be edited.
    In the card, Plan and Direction put the label on its own line above the value; Needs Didi
    stays on one line.
  - The Council's ordinary messages sit flat on the page, with no card, no bubble and no
    "Council" label. An open question is a large heading with its choices as tiles below it; once
    answered, it reads as plain text. Didi's own messages are pink bubbles on the right, named
    "Didi" for screen readers only.
  - A choice's "recommended" label sits inside the choice's tile, above the choice text, so the
    text keeps the full width. The recommended tile is green and larger.
  - A reply Didi has not sent yet is Didi's bubble in a muted draft state, with "Draft, waiting to
    send" in small text directly below it.
  - "Looked at" tags show what the Council read.
  - After submitting, one line per milestone, and a line when something is stuck or needs Didi.
  - A marker shows where an old part of a long chat was summarized.
  - Each chat shows its running cost.
  - The Council's notes are labelled "Council's notes, not approved by Didi".
- Network states are part of the design: offline, a submission waiting to send, and the chat
  catching up.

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

- Answering approvals in the app: they stay on Windmill's pages for v1.
- Sign-in screens, until the plan that adds sign-in.
- The Map, until its plan.
