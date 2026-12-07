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

Calm, precise, quiet. Not playful, not corporate. An app checked many times a day: nothing
shouts, and each screen asks for as little attention as it can.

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

- Colours: Locked, from Didi's pick on the chat's design item (the plain-notes option,
  2026-12-07). A small named set with one accent, green:

  | Name        | Light   | Dark    | Used for                                   |
  | ----------- | ------- | ------- | ------------------------------------------ |
  | surface     | #FAFAF7 | #16171A | the page background                        |
  | surface-2   | #FFFFFF | #1F2125 | cards, such as the plan card and questions |
  | surface-3   | #E1EAE3 | #1A221D | Didi's draft bubble: the green, muted      |
  | text        | #18181B | #ECECEE | body text and headings                     |
  | text-muted  | #6B6B70 | #9A9AA0 | secondary text and timestamps              |
  | accent      | #2F6B4F | #7FBF9C | the one accent: the recommended choice     |
  | accent-soft | #E6F1EA | #1D2A23 | Didi's message bubble                      |
  | border      | #E6E4DD | #2C2E33 | hairlines and card edges                   |

- Typefaces: Locked, from the same pick: the phone's system font stack for everything
  (`system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`), body text at 16 pixels with a line
  height of 1.5. The type scale above and below body text is Open. Locked: no web fonts.
- Spacing: Open. One scale, on a base of 4 or 8 pixels.
- Corner radius and shadows: Open. Keep them quiet.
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

- The gallery holds only Launchpad's example button. Every component is new.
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
    "Council" label. Only the structured parts have cards: the plan card, question cards and
    Didi's own messages, which are green bubbles labelled "Didi".
  - A choice's "recommended" label sits inside the choice's box, along its top edge above the
    choice text, so the text keeps the full width.
  - A reply Didi has not sent yet is Didi's bubble in a muted draft state (the green greyed out,
    the text muted), with "Draft, waiting to send" in small text directly below it.
  - Hand-edited parts of the plan that Didi kept are marked with a small "Didi kept" chip in the
    accent colour.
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
