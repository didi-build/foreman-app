# 0008. Build chat v1 directly, in small slices on sample data

- **Status:** proposed (Didi accepts it by merging)
- **Date:** 2026-12-22
- **Related:** Foreman's ADR 0115, ADR 0116 and ADR 0120, and its D-498

## Context

Chat v1 was planned to go through Foreman's own pipeline. Its design item used four Designer runs and produced no screens. On 2026-12-22 Didi asked to build the chat directly with Claude for the meantime, and to use Foreman on itself once the full system runs.

## Decision

1. Chat v1 is built in ordinary pull requests that Didi reviews and merges, not as Foreman items.
2. There is one design, not two options. Didi tries each slice on a phone and asks for changes. The Locked lines of `design/BRIEF.md` hold until Didi picks something else.
3. The screens read the chat only through `ChatClient` (`src/chat/client.ts`). A sample client with scripted replies stands behind it until Foreman's server side is live (Foreman's D-498). Every change to a chat reaches the screens through `follow`.
4. The app replaces the landing page at `/`. Catalog components are in `components/`. The screens are in `src/chat/ui/`, and `screens/chat/` shows them to the gallery with sample content.
5. The first slice is the main path: start a chat, answer questions, edit the plan, submit it, follow it. Next come offline drafts and the installable app, then the real server side with sign-in.
6. The look is rounded, colourful blocks. Didi did not like the first version, which followed the plain-notes pick of 2026-12-07, and chose this one from four on 2026-12-22. The brief carries the new Locked lines. The typeface, Gabarito, is a bundled package (`@fontsource-variable/gabarito`, SIL Open Font License, `LICENSES/gabarito-OFL.txt`), because a web font from another host would not open offline.

## Reasons

- Didi sees something that works after each slice, instead of after a long run.
- One design that can be tried says more than two pictures, and can still change cheaply.
- One client keeps the sample data out of the screens, so the real service replaces one file.

## Consequences

- Foreman's design item for the chat is overtaken. If it runs again, it makes a second design of the same screens.
- The two-option rule still holds for work that goes through Foreman.
- Until sign-in exists, the app must hold only sample data.
