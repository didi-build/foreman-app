# Architecture overview — Foreman App

## Purpose

Foreman's own app: the planning chat, the plans and items views, and the system topology, in one installable phone-first app.

## Boundaries

- **In scope:** the app, for the web and Android, and its look.
- **Out of scope:** the chat's server side, its model calls and sign-in. They live in the `foreman` repository (Foreman's ADR 0115 decision 5).

## Interfaces

- **Inbound:** one person, in the browser or in the Android app.
- **Outbound:** `ForemanClient` (`app/lib/workspace/client.dart`), the only way the pages reach Foreman. `LiveClient` answers it from Foreman's service (`/api/app`, Foreman's ADR 0126), and the sample client, in memory, everywhere the app has no real data. The installed Android app also reads this repository's newest GitHub release, to offer its next version.

## Environments

| Environment | Purpose            | Notes                                                                                                                   |
| ----------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| local       | Developer machines | `.env` from `.env.example`; `npx wrangler dev` runs the Worker with a local D1 database (`.dev.vars` for local secrets) |
| CI          | Pull request check | CI's `preview-check` job builds and runs the site and the Worker on CI's own machine; no hosted preview                 |
| staging     | Pre-production     | `<slug>-staging` Worker at `https://<slug>.didi.build`, deployed by Foreman from CI's build, with its D1 database `DB`  |
| production  | Live               | Fill in when you have one                                                                                               |

## Data flow

`WorkspaceFeed` follows the workspace (projects, work, conversations, settings, costs and log) through `ForemanClient` while the app is on screen. A page in `app/lib/screens/` draws it with components from `app/lib/design/`. Didi's action goes back through a `ForemanClient` command, and its result arrives as the next update. The rules about work, costs and suggestions are plain Dart functions in `app/lib/workspace/`. The folders and their borders are in [ADR 0009](../decisions/0009-flutter-app.md).
