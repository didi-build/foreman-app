# Design specs

This folder holds design specs for Launchpad-derived repos. Specs are organized by area and feature, not by ticket.

**Note:** Design/ HTML pages are served directly by Foreman for screenshots and do not appear under the gallery preview route.

## Layout

```
design/<area>/<feature>/
  spec.md      purpose, variants, copy, and decisions
```

- To change a feature later, edit its existing `spec.md` in place. Git history is the record; do not add per-ticket copies.
- No ticket numbers in folder or file names.
- Spec PRs touch only files under `design/`. See [docs/component-gallery.md](../docs/component-gallery.md) for who may edit specs versus gallery components.

## The design brief

[BRIEF.md](BRIEF.md) in this folder tells the Designer who the app is for, how it should feel and which visual choices are fixed. The Designer reads it first on every design item. A choice marked Open is the Designer's to propose; once Didi picks an option, it is written there as Locked.

## Features

| Area    | Feature        | Spec                                                             |
| ------- | -------------- | ---------------------------------------------------------------- |
| gallery | Example button | [gallery/example-button/spec.md](gallery/example-button/spec.md) |
