# 0009. Build the app in Flutter

- **Status:** accepted (Didi, 2026-12-22, with Foreman's ADR 0127)
- **Date:** 2026-12-22
- **Related:** Foreman's ADR 0127 (D-585 to D-590), which holds the reasons and the whole plan; [ADR 0008](./0008-chat-v1-built-directly.md)

## Context

Foreman's ADR 0127 moves this app from React to Flutter, for the web and Android from one codebase. Didi installs the Android app directly, with no app store, and asked that the app itself say when a newer version exists and install it.

This record holds what that means inside this repository.

## Decision

1. The Flutter app is in `app/` and is served at `/`. While it was built, step by step, it was at `/next/` beside the React app, which was removed once the new one did as much (2026-12-22).
2. `app/flutter-version.json` pins one Flutter version. `scripts/install-flutter.sh` installs it and `npm run check` refuses any other, because the image tests only match on one version.
3. The code has four folders under `app/lib/`:
   - `workspace/`: data, rules and the client. Plain Dart, no Flutter.
   - `design/`: the tokens and the components of `design/BRIEF.md`.
   - `screens/`: the pages. They reach Foreman only through the client.
   - `platform/`: what only a device can do, each behind a Dart interface. Its Kotlin is under `app/android/`.
4. Every merge to `main` that touches `app/` makes a GitHub release with `foreman.apk` and `android.json`, which describes it: the build number, the size, the SHA-256 of the file and of its signing certificate.
5. The installed app reads the newest `android.json` when it opens and when Didi comes back to it, at most every 15 minutes. It downloads only when Didi taps "Update", refuses a file whose hash differs, and hands it to Android's own installer. Android asks Didi to confirm each time.
6. Screens have addresses (`go_router`), the same on the phone and in the browser. The site answers every unknown path with the app, which then shows the page or says it does not exist.
7. What Didi wrote and did not send stays on the phone (`shared_preferences`), per conversation. Nothing secret goes there.
8. The app is signed with a temporary key until Didi makes the real one. The temporary key is in the repository on purpose. It is not a secret, and it proves nothing about who built an app.
9. The app shows real work only at `foreman.didi.build` and in a release signed with the real key. Everywhere else, previews included, it shows sample data and says so.
10. In a browser the session is a cookie the app cannot read. On Android it is a token of the phone's own, encrypted with a key from Android's key store, left out of backups, and removed on "Sign out". Signing in happens in the phone's browser and comes back through `build.didi.foreman:/signed-in` (Foreman's D-589). The app takes only the first answer to a sign-in Didi started in it.
11. While the app is on screen it keeps one question open, which Foreman answers when something changes (Foreman's D-594). Hidden, it asks nothing. What Foreman sent stays in memory and is never written to the phone.
12. A message shows at once and carries an id the app made, so one that is sent twice is stored once (Foreman's ADR 0128). One that does not go through comes back into the box.
13. A device can also sign in with a passkey, made in the first ten minutes after a Google sign-in (Foreman's D-393). The browser and Android each use their own passkeys; the app only carries Foreman's challenge and the answer. Settings lists the devices, and removing one signs it out.

## Reasons

- **GitHub's releases for updates:** the repository is public and the releases are free, so no server or account is needed, and the service does not have to run for the app to update.
- **`releases/latest/download/`, not GitHub's API:** the API allows 60 requests an hour from one address, which a phone shares with others.
- **Android's installer, not a silent install:** Didi sees each update, and it needs no extra permission beyond "install unknown apps".
- **A committed temporary key:** without one shared key, two builds could not install over each other, and testing would have to wait for a laptop.

## Consequences

- Anyone can sign an app with the temporary key. The app offers only what this repository releases, over HTTPS, so another app would have to be opened by hand. Until the real key is in use the app must hold no real data or session.
- Changing to the real key means removing the app and installing it once more. The app sees the new certificate and says so.
- `npm run check` needs Flutter installed.
- The component gallery and the screenshots workflow went with the React app, because they only drew React components. The image tests take their place here. Foreman's own design track (its ADR 0120) reads those screenshots, so Foreman's agents cannot take a design item on this repository until that track knows Flutter.

## Tests

| Seam                                     | Test                                                                                                                                   |
| ---------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| The description of a release             | One example file, read by the script's test and by the app's                                                                           |
| Finding, downloading, checking a version | Dart test with real files and hashes; GitHub and Android's side replaced                                                               |
| The update notice                        | Widget tests in the running app                                                                                                        |
| The chat                                 | Widget tests of the whole app: router, pages and client together, on the sample or on a client the test drives                         |
| Signing in and real work                 | Widget tests of the whole app on the live client, with Foreman's own example answer at the HTTP client                                 |
| The Android sign-in                      | Dart test with the service, the browser and the key store replaced                                                                     |
| Passkeys                                 | Widget tests of the whole app with the device's passkeys replaced; the browser's side by hand in Chrome with a simulated authenticator |
| The web app as built and served          | `scripts/web-app-smoke.mjs` in the `preview-check` job: a real browser opens it, sends a message and reloads                           |
| The look                                 | Image tests in light and dark, on the pinned version                                                                                   |
| Android's installer                      | By hand on a simulated phone and on Didi's: no test can press Android's own confirm button here                                        |
