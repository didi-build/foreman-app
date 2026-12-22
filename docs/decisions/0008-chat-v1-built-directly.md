# 0008. Build the app directly, in small slices on sample data

- **Status:** proposed (Didi accepts it by merging)
- **Date:** 2026-12-22
- **Related:** Foreman's ADR 0125 (the app is a chat first), ADR 0115, ADR 0120 and D-498

## Context

The app's chat was planned to go through Foreman's own pipeline. Its design item used four Designer runs and produced no screens. On 2026-12-22 Didi asked to build it directly with Claude for the meantime, and to use Foreman on itself once the full system runs. Didi then agreed on a prototype of the whole app, and accepted its shape in Foreman's ADR 0125.

## Decision

1. The app is built in ordinary pull requests that Didi reviews and merges, not as Foreman items.
2. There is one design, not two options. Didi tries each slice on a phone and asks for changes. The Locked lines of `design/BRIEF.md` hold until Didi picks something else.
3. This slice is step 2 of ADR 0125's order of work: every screen of version 1, on sample data. Those are the main chat, the threads, the dashboard, Insights with costs and the daily report, the settings and the developer log. Scans, model tests and metrics get their screens with their data.
4. The pages reach Foreman only through `ForemanClient` (`src/workspace/client.ts`). A sample client with scripted personas and builds stands behind it until Foreman's service is live. Every change reaches the pages through `follow`, Didi's own messages included.
5. "Build it" names the version of the plan Didi saw. The client refuses it when the plan has changed since, as ADR 0125 asks of the service.
6. Catalog components are in `components/`. The pages are in `src/ui/`, and `screens/` shows them to the gallery with sample content.
7. The typeface is Nunito, a bundled package (`@fontsource-variable/nunito`, SIL Open Font License, `LICENSES/nunito-OFL.txt`), because a web font from another host would not open offline.

## Reasons

- Didi sees something that works after each slice, instead of after a long run.
- One design that can be tried says more than two pictures, and can still change cheaply.
- One client keeps the sample data out of the pages, so the real service replaces one file.

## Consequences

- Foreman's design item for the chat is overtaken. If it runs again, it makes a second design of the same screens.
- The two-option rule still holds for work that goes through Foreman.
- Until sign-in exists, the app must hold only sample data.
- Editing a part of the plan by hand (Foreman's D-406) is not in this slice. "Change" moves to the message box instead. It comes with live planning.
