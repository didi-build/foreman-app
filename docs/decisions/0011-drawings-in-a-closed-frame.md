# 0011. Show drawings in a closed frame

- **Status:** accepted with the merge of its pull request, under Didi's standing permission of 2026-12-28
- **Date:** 2027-01-01
- **Related:** Foreman's ADR 0142 (D-678 to D-681), which holds the reasons for drawings; [ADR 0009](./0009-flutter-app.md)

## Context

Didi picks designs on one large picture that changes with every choice. A model writes that picture as HTML and CSS, so the app cannot draw it with its own components and must not trust it.

## Decision

1. In a browser the picture is an `iframe` with `sandbox="allow-scripts"` and no address. On Android it is the phone's web view, in a small view of our own (`DrawingFrames.kt`), loaded without an address. The Flutter side of both is in `app/lib/platform/drawing/`.
2. The frame takes no touch and has no way to answer. The app tells it the theme and the number of each choice, and nothing else.
3. Foreman's service puts a policy in front of the page that stops every script but our own and every request. The Android web view also has no network and no files, and refuses to go anywhere.
4. The choices and the button are the app's own, so a picture can never send anything.
5. When the page breaks, the app goes on, and the card says that the picture did not load, with "Try again".
6. Screens get the frame from `ForemanApp`, because tests have no web view.

## Reasons

- **Our own Android view, not `webview_flutter`.** That package, 4.14.1, does not catch a page whose process ends, and Android then ends the whole app. This happened in an emulator. A page that a model wrote must not be able to do that. Ours also turns the network off, which the package does not offer. It is about 80 lines.

## Consequences

- We look after those 80 lines of Kotlin ourselves.
- A screen reader gets the picture's title and the choices that are on, not what is drawn.
- The picture needs a connection the first time it shows.

## Tests

| Seam                                    | Test                                                                                    |
| --------------------------------------- | --------------------------------------------------------------------------------------- |
| What the frame is told and what is sent | Widget tests of the whole app with the frame and the service replaced, and image tests  |
| The frame in a browser                  | By hand in Chromium with the built app: choices, scrolling over the picture, and a pick |
| The web view on Android                 | The release build, then on Didi's phone                                                 |
