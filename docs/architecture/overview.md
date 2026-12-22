# Architecture overview — Foreman App

## Purpose

Foreman's own app: the planning chat, the plans and items views, and the system topology, in one installable phone-first app.

## Boundaries

- **In scope:** the app's screens and its component catalog.
- **Out of scope:** the chat's server side, its model calls and sign-in. They live in the `foreman` repository (Foreman's ADR 0115 decision 5).

## Interfaces

- **Inbound:** one person, in the browser.
- **Outbound:** `ForemanClient` (`src/workspace/client.ts`), the only way the pages reach Foreman. Today the sample client answers it, in memory.

## Environments

| Environment | Purpose            | Notes                                                                                                                   |
| ----------- | ------------------ | ----------------------------------------------------------------------------------------------------------------------- |
| local       | Developer machines | `.env` from `.env.example`; `npx wrangler dev` runs the Worker with a local D1 database (`.dev.vars` for local secrets) |
| CI          | Pull request check | CI's `preview-check` job builds and runs the site and the Worker on CI's own machine; no hosted preview                 |
| staging     | Pre-production     | `<slug>-staging` Worker at `https://<slug>.didi.build`, deployed by Foreman from CI's build, with its D1 database `DB`  |
| production  | Live               | Fill in when you have one                                                                                               |

## Data flow

A route in `src/app/` follows the workspace (projects, work, conversations, settings, costs and log) through `ForemanClient` and gives it to a page in `src/ui/` as plain data. The page draws it with components from `components/`. Didi's action goes back through a `ForemanClient` command, and its result arrives as the next update. The rules about work, costs and suggestions are plain functions in `src/workspace/`.

The Flutter app in `app/`, which replaces these pages step by step, keeps the same flow with its own folders ([ADR 0009](../decisions/0009-flutter-app.md)). The installed Android app also reads this repository's newest GitHub release, to offer its next version.

## Open questions

- The routes under `/api` that the real client calls (Foreman's ADR 0115, open points).
