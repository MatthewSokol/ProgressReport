# Progress Report

Players see it as **Progress Report** (`/progress`, `/preport`, and `/pr` when no other loaded addon claims it). Internal names: folder `ProgressReport`, global `ProgressReport` (the addon namespace), saved variables `ProgressReportDB`, slash key `PROGRESSREPORT`, binding header `PROGRESSREPORT`.

WoW **Forever** addon (interface 16001, modern APIs: Settings, `MenuUtil`, `C_AddOns`, `C_DateAndTime`). The addon lives in `ProgressReport/`; `README.md` documents its features.

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill (`pipeline.js loop` after every edit). The wow-mod-dev skill covers the rest of the routine (check, install, verify, branch and PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

## Repo specifics

- **Tests:** `node tools/harness.js tools/smoke.lua` runs the smoke scripts in a Lua VM (fengari) against `tools/wowstub.lua`. Setup once: `npm ci --prefix tools`. The harness loads only the `.lua` files the TOC lists (it skips `Bindings.xml`).
- **Install:** the wow-mod-dev `install.js` (the pipeline's tryout stage) copies to `_forever_\Interface\AddOns\ProgressReport` and fills `@project-version@`.
- **Packaging:** `package.ps1` builds `dist/ProgressReport-<version>.zip` from the `vX.Y.Z` tag on HEAD (`-Version` for a test build); `tools/verify-zip.ps1` checks it; `.pkgmeta` lets the CurseForge packager build the same zip from a pushed tag.
- **Checklist:** `TESTING.md` is the standing next-release checklist. A unit of work adds its group under 2.2 and updates the "Waiting since the last release" count.

## Demo tour

`/progress demo` (`Demo.lua`) swaps `ns.db`, `ns.cfg`, `ns.char` and `ns.charKey` for a made-up account; tracking keeps writing the real character through `ns.myChar`, and `ProgressReportDB` is never reassigned. `ns.DemoBlocked` (Core.lua) refuses chat and screenshots; `tools/demo.lua` tests the guard. `/progress demo shots` (dev builds only, `DemoShots.lua`) hides the DEMO markers for listing screenshots. A new feature gets its step in the same unit of work.

| Step | What it shows | Screenshot |
| --- | --- | --- |
| recap | The three columns for this week | Recap window |
| periods | The period dropdown on Last week | - |
| firsts | Top wins: a raid clear and a dungeon cleared by 2 characters | Top wins |
| milestones | The Timeline with milestones and snapshots | Timeline |
| popup | The weekly pop-up ("Your week in review") | Weekly pop-up |
| share | The Share... button and [Share] links (nothing is sent; picking a chat prints the lines it would post) | Shared recap |
| snaps | The snapshot gallery with gear links | Gallery |
| start | How to start for real and replay the tour | - |

## Rules for this addon

- Chat is sent only when the player clicks Share, a [Share] link, or types `/progress share`: one press posts one recap (at most 5 short lines, all sent at once) or one win (1 line), never on a timer or event. Milestone announcements are local `AddMessage` lines only the player sees.
- No `COMBAT_LOG_EVENT_UNFILTERED`: boss kills come from `ENCOUNTER_END`, `BOSS_KILL` and the player's target dying.
- Register events through `ns.RegisterEvents(frame, events)`: an event this client doesn't have is skipped instead of stopping the file from loading.
- Chat logging (`/progress log off|basic|verbose`) defaults to off on every build; only a choice the player made is saved, and it's never reset.
- Snapshots may call `Screenshot()` (manual by default; the player picks Never / Manual only / All in settings).
- Never put character, guild, realm or account names in commits, fixtures, tests, screenshots or docs: use made-up names (Aldren, Brisa, Testrealm).
