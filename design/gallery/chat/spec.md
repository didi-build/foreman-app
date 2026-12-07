# Chat and planning v1

**Status:** approved by Didi (plain-notes option, 2026-12-07). The catalog of nine components the Council's chat and the plan card are built from. Every screen a person meets renders these in light or dark, on a 375 px phone first.

The approved option page is `options/plain-notes/index.html`; the gallery renders the component, not the page. Screens compose these components from a server-rendered input; a screen never draws markup a model wrote.

## Tokens the components use

Light, then dark. Every component reads these through CSS variables on its host element, so a future retheme changes one file, not nine.

| Token           | Light     | Dark      | Role                                                                 |
| --------------- | --------- | --------- | -------------------------------------------------------------------- |
| `--surface`     | `#FAFAF7` | `#16171A` | The page background, a warm off-white.                               |
| `--surface-2`   | `#FFFFFF` | `#1F2125` | Plan card, question card, message bubbles.                           |
| `--surface-3`   | `#E1EAE3` | `#1A221D` | Draft Didi bubble: green, but muted.                                 |
| `--text`        | `#18181B` | `#ECECEE` | Body text and headings.                                              |
| `--text-muted`  | `#6B6B70` | `#9A9AA0` | Timestamps, plan body, secondary text.                               |
| `--accent`      | `#2F6B4F` | `#7FBF9C` | One strong accent: recommended choice, milestone tick, "Didi" label. |
| `--accent-soft` | `#E6F1EA` | `#1D2A23` | Didi bubble background, recommended choice background, kept chip.    |
| `--border`      | `#E6E4DD` | `#2C2E33` | Hairlines between notes, plan card edge, summary rule.               |

Body text 16 px, line height 1.5. Headings 22 px and 18 px, line height 1.2 to 1.3. One type stack: `system-ui, -apple-system, "Segoe UI", Roboto, sans-serif`. Touch targets at least 44 px high.

## The nine components

| Component        | Variants                               | New / gallery | States                                                                     | Tokens                                      |
| ---------------- | -------------------------------------- | ------------- | -------------------------------------------------------------------------- | ------------------------------------------- |
| `message-bubble` | `council`, `didi`, `didi-draft`        | New           | default, focus, very-long content, empty                                   | surface, surface-2, surface-3, text, accent |
| `question`       | `with-recommendation` (2 to 4 choices) | New           | default, focus, selected, disabled, loading, empty                         | surface, surface-2, text, accent, border    |
| `plan-card`      | `compact`, `full`                      | New           | default, focus, hover, loading, empty, very-long content, kept-marked part | surface-2, text, text-muted, accent, border |
| `looked-at-tags` | `list`, `tag`                          | New           | default, focus, very-long content, empty                                   | surface, text-muted, border                 |
| `milestone-line` | `completed`, `running`                 | New           | default, focus, hover, disabled, offline                                   | text, text-muted, accent                    |
| `stuck-line`     | `needs-didi`                           | New           | default, focus, hover, disabled, offline                                   | text, text-muted, accent                    |
| `running-cost`   | `line`                                 | New           | default, loading, error, offline                                           | text-muted                                  |
| `summary-marker` | `line`                                 | New           | default, focus, empty                                                      | text-muted, border                          |
| `project-picker` | `compact`                              | New           | default, focus, hover, loading, empty, very-long content, offline          | text, text-muted, accent                    |

Every component is built under `components/<name>/`. Each component has a `data-component="<name>"` and a `data-variant="<variant>"`, exactly as the approved option page names them.

## Component specs

### MessageBubble (`message-bubble`)

A line of chat. The Council's ordinary lines read flat on the page; Didi's own lines carry a card and a "Didi" label.

- **Anatomy**
  - `council`: one or more `<p>` paragraphs, no card, no border, no "Council" label. Optional inline children such as "Looked at" tags.
  - `didi`: a card with the accent-soft background, a small "Didi" label in the accent colour, then the same paragraphs.
  - `didi-draft`: the `didi` card with the muted surface-3 background and muted text, and a small "Draft, waiting to send" line directly below the card, attached to it.
- **Variants**
  | Variant      | Use                                                                      |
  | ------------ | ------------------------------------------------------------------------ |
  | `council`    | The Council's ordinary chat, including its prompts and "Looked at" tags. |
  | `didi`       | Didi's own lines, sent.                                                  |
  | `didi-draft` | Didi's unsent reply, while it waits to send.                             |
- **Props**
  | Prop              | Type                                      | Default                    | Notes                                                                          |
  | ----------------- | ----------------------------------------- | -------------------------- | ------------------------------------------------------------------------------ |
  | `variant`         | `"council"` \| `"didi"` \| `"didi-draft"` | (required)                 | Selects layout and chrome.                                                     |
  | `paragraphs`      | `string[]`                                | (required)                 | One string per `<p>`. Empty array renders nothing.                             |
  | `draftMarkerText` | `string`                                  | `"Draft, waiting to send"` | The small line under the `didi-draft` card. Ignored on other variants.         |
  | `children`        | `ReactNode`                               | `undefined`                | Optional inline content (e.g. "Looked at" tags) appended after the paragraphs. |
- **States**
  - default: as above.
  - very-long content: the card wraps, paragraphs reflow, no overflow on 375 px wide.
  - empty: no paragraphs renders nothing for `council` and `didi`; `didi-draft` still shows its draft marker if a draft exists.
- **Accessibility**
  - `council` is a plain article. `didi` and `didi-draft` are articles with the visible "Didi" label, so screen readers read the speaker.
  - Colour is never the only signal: the `didi` card uses background, label and shape to read as Didi's.

### Question (`question`)

One prompt with 2 to 4 choices, the recommended one marked, and an "Answer in my own words" link.

- **Anatomy**
  - A small "Question N of M" label.
  - The prompt.
  - An ordered list of 2 to 4 choice buttons. The recommended choice has the accent border and accent-soft fill; its "Recommended" label sits inside the choice's box, along its top edge above the choice text, so the choice text gets the full width.
  - A small "Answer in my own words" link below the choices.
- **Variants**
  | Variant               | Use                                                   |
  | --------------------- | ----------------------------------------------------- |
  | `with-recommendation` | The Council's usual question, with one choice marked. |
- **Props**
  | Prop          | Type                                                     | Default     | Notes                                                                               |
  | ------------- | -------------------------------------------------------- | ----------- | ----------------------------------------------------------------------------------- |
  | `index`       | `number`                                                 | (required)  | The question's position in the run (e.g. 3).                                        |
  | `total`       | `number`                                                 | (required)  | The total number of questions (e.g. 5).                                             |
  | `prompt`      | `string`                                                 | (required)  | The question text.                                                                  |
  | `choices`     | `{ id: string; label: string; recommended?: boolean }[]` | (required)  | 2 to 4 choices. Exactly one is recommended when `recommended` is set on any choice. |
  | `onChoose`    | `(id: string) => void`                                   | `undefined` | Tap handler for a choice.                                                           |
  | `onAnswerOwn` | `() => void`                                             | `undefined` | Tap handler for the "Answer in my own words" link.                                  |
- **States**
  - default: as above.
  - focus: a visible focus ring on the focused choice or the "Answer in my own words" link.
  - selected: the chosen choice stays accent-filled while the screen reflects the pick.
  - disabled: while the Council is waiting, the choices and link are not interactive.
  - loading: a small accent-tinted pulse on the prompt while the next question is being prepared.
  - empty: 0 choices is not a valid state; the gallery shows it as a warning.
- **Accessibility**
  - The list is a real `<ol>` of buttons, so the choice order is announced.
  - The recommended choice is announced as "recommended" through `aria-label`, not by colour alone.
  - Each choice has a visible focus ring.

### PlanCard (`plan-card`)

The plan Didi is shaping with the Council. Pinned at the top of the chat as a compact card; tap to open full screen.

- **Anatomy**
  - Header: title on the left, "Draft plan" or "Submitted" label on the right.
  - Three rows: Plan, Direction, Needs Didi. The Plan and Direction rows put the label on its own line above the value (so the two columns don't feel tight). The Needs Didi row stays on one line. Hand-edited parts that Didi kept are marked with a small "Didi kept" chip in the accent colour.
  - "Open plan" link in compact mode; a "Submit plan" button and an "Edit" affordance in full mode.
- **Variants**
  | Variant   | Use                                                                     |
  | --------- | ----------------------------------------------------------------------- |
  | `compact` | Pinned at the top of the chat, summary only, with an "Open plan" link.  |
  | `full`    | Opened full screen, with all parts editable and a "Submit plan" button. |
- **Props**
  | Prop        | Type                       | Default     | Notes                                                                                         |
  | ----------- | -------------------------- | ----------- | --------------------------------------------------------------------------------------------- |
  | `variant`   | `"compact"` \| `"full"`    | (required)  | Layout and chrome.                                                                            |
  | `title`     | `string`                   | (required)  | The plan's short title.                                                                       |
  | `plan`      | `string`                   | (required)  | The plan body, one paragraph.                                                                 |
  | `direction` | `string`                   | (required)  | The product direction, one or two short lines.                                                |
  | `needsDidi` | `boolean`                  | (required)  | Whether the plan needs Didi to act.                                                           |
  | `keptParts` | `string[]`                 | `[]`        | The body parts Didi hand-edited and marked as kept. Each part shows a small "Didi kept" chip. |
  | `state`     | `"draft"` \| `"submitted"` | `"draft"`   | The label on the header right side.                                                           |
  | `onOpen`    | `() => void`               | `undefined` | Tap handler on the "Open plan" link or card.                                                  |
  | `onSubmit`  | `() => void`               | `undefined` | Tap handler on the "Submit plan" button in `full` mode.                                       |
- **States**
  - default, hover, focus.
  - loading: while a save is in flight, the "Submit plan" button shows a small accent pulse and is not interactive.
  - empty: every part has placeholder copy marked as placeholder.
  - very-long content: the card grows down; the full-screen variant scrolls.
- **Accessibility**
  - The card is a `<section aria-label="Plan">`.
  - Each row's label and value use a `<dl>` so screen readers announce "Plan: …".
  - Hand-edited parts are announced as "kept" through a visible chip and `aria-label`.

### LookedAtTags (`looked-at-tags`)

The small chips that list what the Council read to ask its next question.

- **Anatomy**
  - A leading "Looked at" label, then a wrap of `tag` chips. Each chip is a rounded rectangle in muted text, with a thin border.
- **Variants**
  | Variant | Use                                                              |
  | ------- | ---------------------------------------------------------------- |
  | `list`  | The full block: label + the row of chips, used inside a message. |
  | `tag`   | A single chip, used by the gallery to show one tag at a time.    |
- **Props**
  | Prop      | Type                | Default    | Notes                                       |
  | --------- | ------------------- | ---------- | ------------------------------------------- |
  | `variant` | `"list"` \| `"tag"` | (required) | Layout.                                     |
  | `tags`    | `string[]`          | `[]`       | The paths or names to show. Empty is valid. |
- **States**
  - default.
  - focus: a visible focus ring on a tag.
  - very-long content: tags wrap to a second line.
  - empty: the label still shows with no chips after it.
- **Accessibility**
  - The block is a `<ul>` of `<li>` chips, so each tag is its own list item.

### MilestoneLine (`milestone-line`)

One line per milestone after Didi submits the plan.

- **Anatomy**
  - A tick mark in the accent colour, the milestone text on the left, a small "when" on the right.
  - `completed`: solid tick, normal text.
  - `running`: muted tick and text while the milestone is in flight.
- **Variants**
  | Variant     | Use                            |
  | ----------- | ------------------------------ |
  | `completed` | A milestone that finished.     |
  | `running`   | A milestone that is in flight. |
- **Props**
  | Prop      | Type                         | Default    | Notes                                               |
  | --------- | ---------------------------- | ---------- | --------------------------------------------------- |
  | `variant` | `"completed"` \| `"running"` | (required) | Tick and text colour.                               |
  | `label`   | `string`                     | (required) | The milestone text.                                 |
  | `when`    | `string`                     | `""`       | The right-side timestamp ("2 min ago", "just now"). |
- **States**
  - default, hover, focus.
  - disabled: while the milestone is paused by a guard.
  - offline: a small muted note replaces the tick while the network is down.
- **Accessibility**
  - Each line is a `<li>` in the running-work list.

### StuckLine (`stuck-line`)

A line for a milestone that is stuck or needs Didi, with a link to the thing Didi must look at.

- **Anatomy**
  - A small dot in muted colour, the link text on the left, a small "needs Didi" on the right.
- **Variants**
  | Variant      | Use                                             |
  | ------------ | ----------------------------------------------- |
  | `needs-didi` | The milestone is blocked and needs Didi to act. |
- **Props**
  | Prop    | Type     | Default        | Notes                                     |
  | ------- | -------- | -------------- | ----------------------------------------- |
  | `href`  | `string` | (required)     | The link target (a pull request or item). |
  | `label` | `string` | (required)     | The link text.                            |
  | `when`  | `string` | `"needs Didi"` | The right-side text.                      |
- **States**
  - default, hover, focus.
  - disabled: when Didi has already addressed it.
  - offline: the link is dimmed and the line is not interactive.
- **Accessibility**
  - The line is a `<li>` with an `<a>` for the link.

### RunningCost (`running-cost`)

The running cost of the chat, in US dollars, on the right of the chat header.

- **Anatomy**
  - A small text node, muted, with tabular numerals.
- **Variants**
  | Variant | Use                                        |
  | ------- | ------------------------------------------ |
  | `line`  | The header's running cost, one short line. |
- **Props**
  | Prop      | Type     | Default       | Notes                          |
  | --------- | -------- | ------------- | ------------------------------ |
  | `usd`     | `number` | (required)    | The cost, in US dollars.       |
  | `caption` | `string` | `"this chat"` | The small text after the cost. |
- **States**
  - default.
  - loading: a muted placeholder while the cost is being read.
  - error: a short "Cost unavailable" note if the read fails.
  - offline: a short "Offline" note if the network is down.
- **Accessibility**
  - Renders as a `<span>` with `aria-label` of the form "$0.42 this chat".

### SummaryMarker (`summary-marker`)

A marker that separates a summarized part of the chat from the live part.

- **Anatomy**
  - A horizontal hairline on each side, with "Summarized N earlier messages" in the middle.
- **Variants**
  | Variant | Use                                                       |
  | ------- | --------------------------------------------------------- |
  | `line`  | The marker between the summarized part and the live part. |
- **Props**
  | Prop    | Type     | Default    | Notes                              |
  | ------- | -------- | ---------- | ---------------------------------- |
  | `count` | `number` | (required) | The number of summarized messages. |
- **States**
  - default.
  - focus: a visible focus ring when the marker is focusable.
  - empty: `count = 0` hides the marker.
- **Accessibility**
  - Renders as a `<div role="separator">` with `aria-label`.

### ProjectPicker (`project-picker`)

The project a chat is for, on the left of the chat header. Tap to switch.

- **Anatomy**
  - A small accent dot, the project name, and a small chevron.
- **Variants**
  | Variant   | Use                                    |
  | --------- | -------------------------------------- |
  | `compact` | The header's project picker, one line. |
- **Props**
  | Prop      | Type     | Default    | Notes                                   |
  | --------- | -------- | ---------- | --------------------------------------- |
  | `project` | `string` | (required) | The project's display name.             |
  | `href`    | `string` | `"#"`      | The link target (the project switcher). |
- **States**
  - default, hover, focus.
  - loading: a muted placeholder while the project list is loading.
  - empty: the picker is hidden until a project exists.
  - very-long content: the project name truncates with an ellipsis.
  - offline: the chevron is dimmed and the picker is not interactive.
- **Accessibility**
  - Renders as an `<a>` with a clear visible label and focus ring.

## Copy

The product's own words, in sentence case, short. The same word for the same action.

- "Submit plan", "Open plan", "Edit", "Answer in my own words".
- "Recommended" on the marked choice; never "Best", "Top", "Suggested".
- "Draft, waiting to send" on the draft line.
- "Summarized N earlier messages" on the summary marker; never "TL;DR".
- "needs Didi" on the stuck line; never "blocked on you" or "stuck".
- "$N.NN this chat" on the running cost; no currency symbol before the dollar.

Errors say what went wrong and what to do next, in sentence case.

## Accessibility

- Contrast at least 4.5:1 for body text, 3:1 for large text and for controls, in both themes.
- Every control has a visible focus state and a label a screen reader can read; icons have an `aria-label`.
- Touch targets are at least 44 px high.
- Text grows with the phone's text-size setting without breaking the layout.

## QA checklist

- [ ] Every component renders in light and dark.
- [ ] Every required variant is in the gallery.
- [ ] Each variant's data-component and data-variant names match this spec and the approved option.
- [ ] Body text contrast meets 4.5:1; controls and large text meet 3:1, in both themes.
- [ ] The plan card's Plan and Direction rows stack the label above the value; Needs Didi stays on one line.
- [ ] Council messages render flat on the page with no "Council" label, while the question card, the plan card and Didi's bubble keep their chrome.
- [ ] The recommended choice shows its label inside the box, above the choice text.
- [ ] The Didi draft renders muted, with "Draft, waiting to send" directly below the bubble.
- [ ] Touch targets are at least 44 px high; focus is visible on every control.
- [ ] `npm run build` and `npm run typecheck` pass.
