# Backlog

Work to pick from. One line per item: `- [ ] **Title:** what and why (source; level)`. Every line has an outline id.

## Inbox

- [ ] 0.1 P3 **Realm and account columns cut text short:** lines such as "Played 7h 26m" and "Boss kills 3 (1 raid)" end in "..." in the recap; widen or wrap them (listing screenshots, 2026-12-16; cosmetic)
- [ ] 0.2 P3 **Old attunements shown as new:** when Attune recognises more finished attunements at a later login (seen 2026-12-23: 3 in the same second, about 8 seconds after login), they're announced as milestones. Make the first Attune scan of every session quiet, not only a character's first ever (saved data, 2026-12-30; patch)
- [ ] 0.3 P1 **First screenshots of 1.2.0's features:** `attune.png` and `share-chat.png`, then the README and gallery. Sitting booked for 2026-12-31 10:00 AM, steps page https://claude.ai/artifact/2YC9yqSrZFQDGZyyVFyfNm. It covers TESTING.md 2.3.9 and 2.3.10, which are out of Mod Todo's queue meanwhile: queue them again if the sitting is dropped (screenshot check, 2026-12-30; none)
- [ ] 0.4 P4 **Settings during a fight:** `ns.OpenSettings` (Settings.lua:139) calls `Settings.OpenToCategory` without checking `InCombatLockdown()`, so in combat `/progress settings` and the Settings button do nothing and leave an ADDON_ACTION_BLOCKED entry. In combat: print one chat line (once), wait for `PLAYER_REGEN_ENABLED`, then open the page; add a smoke test. Verify: type it while fighting a mob: one line, no BugSack entry, the page opens after the fight. Rides along with the next code change, no release of its own (Perf Tuning row 46, 2026-12-31; patch)

## Next

- [x] 1 **CurseForge project:** create it (reserves the name "Progress Report"), then put `## X-Curse-Project-ID: <id>` and `## X-Website` in the TOC before the first Beta (viability check; none)
- [ ] 2 P4 **Name check on Wago and WoWInterface:** CurseForge had no "Progress Report" on 2026-12-03; check the other two sites before the first public upload (viability check; none)
- [x] 3 **Release tooling:** port DownToOne's `.github/workflows` (checks, release, promote) and `tools/cf-upload.js`, `tools/cf-promote.js`, `tools/changelog-section.js`, `tools/release-summary.sh` so a pushed `vX.Y.Z` tag ships a CurseForge Beta (dev-routine; none)
- [x] 4 **Listing screenshots:** the recap window, the pop-up, a shared win and the snapshot gallery, in `docs/screenshots/`, with every character, guild and realm name hidden or made up (wow-mod-seo; none)

## Later

- [ ] 5 P3 **Localised boss list:** match last bosses by encounter ID (ENCOUNTER_END / BOSS_KILL) instead of English names, so first clears work on every client language (design; minor)
- [ ] 6 P4 **Classic Era support:** a second interface number (11509) with API guards for the older settings and menu APIs (idea; minor)
- [ ] 7 P4 **Launcher:** a LibDataBroker / minimap button that opens the recap, as one more way in (ui conventions; minor)
- [ ] 8 P2 **Gear wins, BiS drops and Legacy Points (PR #11, started):** rebase onto main, add its demo step and first screenshot, then play its rows. The Legacy challenge reader waits on the legacy probe.
- [x] 9 P2 **CurseForge relations (1.2.0 is out as a Beta, so this is ready to do):** add LagLens (project 1888231) and Attune as Optional Dependency relations, through an approval page with a backup and an audit entry. The TOC already lists both in `## OptionalDeps`.

## Done
