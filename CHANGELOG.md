# Changelog

All notable changes. The format follows Keep a Changelog; versions follow Semantic Versioning.

## [Unreleased]

## [1.2.0] - 2026-12-29

### Added
- **Attune support:** with the Attune addon installed, each attunement or dungeon quest chain it finishes is a milestone and a win ("Attuned: Molten Core"); raid attunements rank near the top of your top wins. What a character had already finished counts as its starting point, not as news.
- **LagLens reports:** with the LagLens addon installed, Progress Report tells it how often it scans professions, checks targets, logs events and builds a recap (and how long a slow recent one took), so a hitch can be traced. Nothing is sent anywhere, and nothing changes without LagLens.

### Changed
- **Shared recaps are easier to read:** Share and `/progress share` post a title and up to four short lines (levels, first clears, milestones, the rest) instead of one long line. Long lists show the first few and "+N more". A single win or snapshot is still one line.
- **Demo tour:** Share... shows you the lines it would post; still nothing is sent.

### Known issues
- After an Attune update, attunements a character finished long ago can show up once as new "Attuned" milestones at login.
- Released before these were checked in game: the new recap lines in real guild, party and whisper chat, and a raid attunement in Top wins. Report anything odd on the CurseForge page.

## [1.1.0] - 2026-12-19

### Added
- **Demo tour** (`/progress demo`): a two-minute walk through every feature with a made-up account in the real windows, marked DEMO. Nothing is sent to chat, no screenshot is taken and nothing is saved while it runs.
- **Welcome and What's new popups:** a short welcome after a fresh install, and the highlights after an update, each with a Take the tour button. `/progress whatsnew` shows it again.

### Fixed
- The recap's Timeline and the Snapshots window showed only one line, at the bottom of the pane: they now list every entry from the top, newest first.
- Net gold read 0 (or your whole balance): logging out saved a balance of 0. Existing records are repaired on the first load.

### Known issues
- Released before these were played in game: the Timeline scrolling from the top on a busy week, the demo tour's 8 steps, the What's new popup after an update (and `/progress whatsnew`), and net gold across a logout. Report anything odd on the CurseForge page.

## [1.0.0] - 2026-12-12

### Changed
- First full release. The same features as the 0.1.0 Beta: the recap window, levels, gold, professions, quests and dungeon clears across your characters, milestones, the weekly recap pop-up, shared wins and landmark snapshots.

## [0.1.0] - 2026-12-05

### Added
- Recap window (`/progress`): your progress for this week, last week, the last 7 or 30 days, this month, last month or all time, side by side for this character, this realm and faction, and your whole account.
- Tracks levels and XP, net gold change, profession skill-ups, quests turned in, deaths and time played for every character you log in.
- First dungeon clears and raid boss kills per character, rolled up across your account ("Shadowfang Keep: 2 characters cleared").
- Milestones: every 10 levels, max level, gold peaks, profession ranks (75/150/225/300), reputation Honored/Revered/Exalted, first clears and first raid kills, with an optional chat announcement only you see.
- A recap pop-up once per character per week, or every 2 weeks, every month, or never; a week can run Monday to Sunday, Sunday to Saturday, reset to reset, or be a rolling 7 days. Months are calendar months.
- Share your wins: the Share button (Guild, Party, Raid, Whisper, Copy text), a [Share] link on each win, or `/progress share`. Nothing is sent unless you click or type it.
- Landmark snapshots: the Snapshot button, `/progress snap [label]`, a key binding, or automatically at milestones. Each keeps your level, gold, zone, professions, gear and average item level, with an optional screenshot, in a gallery with gear tooltips.
- Settings page (`/progress settings` or `/progress options`): pop-up frequency, week definition, auto snapshots, screenshots, milestone announcements and chat logging (off by default).

