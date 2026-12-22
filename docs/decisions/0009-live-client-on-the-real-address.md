# 0009. Show real work on the app's real address, and sample data everywhere else

- **Status:** proposed (Didi accepts it by merging)
- **Date:** 2026-12-22
- **Related:** ADR 0008; Foreman's ADR 0126 (the app's service, D-580 to D-584) and ADR 0125

## Context

Foreman's service gives the app a Google sign-in and one read of the real projects, work, requests and settings. It stores no conversations yet, and takes no change. The same build of the app also runs in previews, on staging and in the gallery, where nobody is signed in and no real data may show.

## Decision

1. The app uses the live client (`src/workspace/live/`) only when its address is `foreman.didi.build`. On every other address it uses the sample client, with its notice.
2. The live client reads `/api/app/workspace` every five seconds while the app is on screen, and stops while it is not. It keeps the answer in memory only. Nothing is written to the phone, and signing out drops it.
3. A workspace can be `readOnly`. The pages then show real settings with the controls off, no message box, and "Not here yet" for Insights and the developer log. They never fill a gap with sample data.
4. The conversations are made in the browser: each thread is its work's card, and the main chat says what needs Didi. "What needs me?" and "What is running?" are answered from the work itself, with no model.
5. Requests are answered on Windmill's form, which the card links to.

## Reasons

- Choosing by address needs no build setting, so CI's one build is right in every place, and a preview cannot ask for real data by mistake.
- One `readOnly` switch keeps the pages the same for both clients, and goes away part by part as the service learns to take changes.

## Consequences

- The live client cannot be tried on staging. Its tests use a stand-in for the service at `fetch`.
- The shape of the service's answer is written twice, here and in Foreman's `src/core/app-workspace.ts`. A change there needs a change here.
