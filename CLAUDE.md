# Progress Report

Players see it as **Progress Report** (`/progress`, `/preport`, and `/pr` when no other loaded addon claims it). Internal names: folder `ProgressReport`, global `ProgressReport` (the addon namespace), saved variables `ProgressReportDB`, slash key `PROGRESSREPORT`, binding header `PROGRESSREPORT`.

WoW **Forever** addon (interface 16001, modern APIs: Settings, `MenuUtil`, `C_AddOns`, `C_DateAndTime`). The addon lives in `ProgressReport/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest of the routine (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

## Repo specifics

- **Tests:** `node tools/harness.js tools/smoke.lua` runs the smoke scripts in a Lua VM (fengari) against `tools/wowstub.lua`. Setup once: `npm ci --prefix tools`. The harness loads only the `.lua` files the TOC lists (it skips `Bindings.xml`).
- **Install:** the wow-mod-dev `install.js` (the pipeline's tryout stage) copies to `_forever_\Interface\AddOns\ProgressReport` and fills `@project-version@`.
- **Packaging:** `package.ps1` builds `dist/ProgressReport-<version>.zip` from the `vX.Y.Z` tag on HEAD (`-Version` for a test build); `tools/verify-zip.ps1` checks it; `.pkgmeta` lets the CurseForge packager build the same zip from a pushed tag.
- **Checklist:** `TESTING.md` is the standing next-release checklist. A unit of work adds its group under 2.2 and updates the "Waiting since the last release" count.

## Rules for this addon

- Chat is sent only when the player clicks Share, a [Share] link, or types `/progress share`: one message per press, never on a timer or event. Milestone announcements are local `AddMessage` lines only the player sees.
- No `COMBAT_LOG_EVENT_UNFILTERED`: boss kills come from `ENCOUNTER_END`, `BOSS_KILL` and the player's target dying.
- Register events through `ns.RegisterEvents(frame, events)`: an event this client doesn't have is skipped instead of stopping the file from loading.
- Chat logging (`/progress log off|basic|verbose`) defaults to off on every build; only a choice the player made is saved, and it's never reset.
- Snapshots may call `Screenshot()` (manual by default; the player picks Never / Manual only / All in settings).
- Never put character, guild, realm or account names in commits, fixtures, tests, screenshots or docs: use made-up names (Aldren, Brisa, Testrealm).
