# Forma.training

A climbing dynamometer and training app. You pull, it measures force over time, and the app turns that curve into feedback you can act on in the same session.

Hardware, firmware, app and design by me. Shipped to the App Store and Google Play. The company has since stopped operating; the last release had ~200 users and ~30 daily actives.

## Stack

- **App** — Flutter / Dart
- **Backend** — Supabase (Postgres, auth, storage)
- **Sync** — PowerSync, offline-first
- **Hardware** — load cell, custom PCB, embedded C++, BLE
- **Delivery** — Shorebird for over-the-air updates

## What's here

- `lib/` — Flutter app: screens, state, BLE service, force-data processing
- `supabase/migrations/` — database schema, versioned
- `sql/`, `database/` — query and schema work
- `android/`, `ios/`, `web/`, `macos/`, `windows/`, `linux/` — build targets
- `docs/` — architecture and design notes
- `CLAUDE.md`, `.claude/` — agent configuration and project context
- `BUG_AUDIT.md` — systematic bug sweep
- `PHASE3_DEPENDENCY_ANALYSIS.md` — dependency review before a major refactor
- `max_pull_visualizer.py` — Python tooling for inspecting force curves

## Why offline-first

Climbers are at crags. Crags have no signal. The app has to record a full session — force curves at high sample rate, sets, rest intervals — with no network, and reconcile it hours later without the user thinking about sync at all. PowerSync over Supabase handles that; the local database is the source of truth during a session.

## Force data

Raw load-cell output is high-frequency and mostly redundant. It's compressed on-device before transmission and storage, keeping the features that matter for training feedback — peak force, rate of force development, the shape of the decay — and discarding the rest.

## How this was built

I designed the UX, the software architecture and the compression algorithm. Claude and Cursor did a large share of the firmware, UI and backend implementation against that architecture.

`CLAUDE.md` and `.claude/` are committed deliberately. Keeping project context in the repo meant agent sessions started with the constraints already loaded instead of me re-explaining the domain every time. `BUG_AUDIT.md` and `PHASE3_DEPENDENCY_ANALYSIS.md` came out of the same workflow.

Idea to working prototype: 14 days. Prototype to both app stores: 3 months. Solo.

## Status

Archived. Kept public as a reference for how it was built.

## Contact

Khang Nguyen — khang.eqkai@gmail.com
