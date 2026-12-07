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

- Colours: Locked (plain-notes option, 2026-12-07). Eight tokens, one accent:
  `--surface` `#FAFAF7` / `#16171A` (page background, a warm off-white),
  `--surface-2` `#FFFFFF` / `#1F2125` (cards, bubbles),
  `--surface-3` `#E1EAE3` / `#1A221D` (draft Didi bubble, green but muted),
  `--text` `#18181B` / `#ECECEE` (body text and headings),
  `--text-muted` `#6B6B70` / `#9A9AA0` (timestamps, plan body, secondary text),
  `--accent` `#2F6B4F` / `#7FBF9C` (recommended choice, milestone tick, "Didi" label),
  `--accent-soft` `#E6F1EA` / `#1D2A23` (Didi bubble background, recommended choice background, kept chip),
  `--border` `#E6E4DD` / `#2C2E33` (hairlines between notes, plan card edge, summary rule).
- Typefaces: Locked (plain-notes option, 2026-12-07). One type stack for everything:
  `system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`. Body 16 px line height 1.5; headings
  22 px and 18 px at line height 1.2 to 1.3.
- Spacing: Locked (plain-notes option, 2026-12-07). One scale on a 4 px base, with 2 px half-steps
  where smaller increments are needed: 2, 4, 6, 8, 10, 12, 14, 16 px.
- Corner radius and shadows: Locked (plain-notes option, 2026-12-07). No shadows, only hairlines
  and one accent border. Cards and bubbles 14 px, choice buttons 10 px, kept chip 4 px, tag pills
  fully rounded (999 px).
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
  - "Looked at" tags show what the Council read.
  - After submitting, one line per milestone, and a line when something is stuck or needs Didi.
  - A marker shows where an old part of a long chat was summarized.
  - Each chat shows its running cost.
  - The Council's notes are labelled "Council's notes, not approved by Didi".
- Patterns settled by the plain-notes option (2026-12-07):
  - Ordinary Council messages are flat on the page: no card, no bubble, no "Council" label. Only
    the question card, the plan card and Didi's own bubble carry chrome.
  - The plan card's Plan and Direction rows stack the label on its own line above the value, so
    the two columns don't feel tight. The Needs Didi row stays on one line.
  - Hand-edited parts of the plan that Didi kept are marked with a small "Didi kept" chip in the
    accent colour.
  - A question's recommended choice shows its "Recommended" label inside the choice's box, along
    the top edge above the choice text, so the choice text gets the full width.
  - Didi's unsent reply renders as a draft of the Didi bubble: same "Didi" label and green, but
    muted (greyed-out green background and muted text), with a small "Draft, waiting to send"
    line directly below the bubble and attached to it.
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
