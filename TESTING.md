# Release testing checklist

A standing checklist, like a CI pipeline: each stage is a gate, and nothing ships unless every gate is green
on the **same build**. It fills as work happens. Each unit of work adds its own group under 2.2 when it
starts, so it always holds everything the next release needs tested. Cut a release when it gets too long.

**Waiting since the last release** (1.0.0): **3 changes, 8 rows** (2.2.4, 2.2.17 and 2.2.18).

**Build under test:** `<commit>` (`git describe --tags`), stamped `<date>`. A fix sends the build back to
stage 1: restamp it, untick stage 1, the smoke rows and every row the fix touches.

## Who runs and ticks a row

Every row starts with an outline id (`1.2`, `2.2.1.3`), so you can say "2.2.1.3 is in trouble". Ids only need to hold for the pass under way.

- **`auto executed · <trigger>`**: Claude runs the row unasked as soon as the trigger is met, and ticks it when it succeeds.
- **`auto validated`**: a check proves the row (a script's exit code, or the saved data read after the game exits). Only Claude ticks it, after the proof passes. If the proof fails or can't run, only you can **Override** it, with a note. The row then counts as passed with a known issue, and the note goes into the release notes.
- **Both tags:** rows Claude runs that prove themselves.
- **Untagged:** your rows. You do them in game and tick them, because they need eyes (layout, text).

**Tiers** (a tag after each row's id):
- **`[beta]`**: the bar for a CurseForge Beta: clean install, upgrade from the last release, one quick test of the core feature, one of a new feature. A Beta ships once these pass with no blocking bug.
- **`[release]`**: the bar for promoting that Beta to Release (your go-ahead): the new features' main rows, with no open problem and a few days in Beta without a new bug.
- **`[backlog]`**: everything else (edge cases, long-running behavior). It never blocks; a failure becomes a fix in the next Beta. Rows that need another player, or can't be tested yet, go here too.

**Standing rows** (1 automated, 2.1 smoke, 3 release) stay across releases. **Unit groups** under 2.2 come and go: Claude adds a group when a unit of work starts (`2.2.n <title> (#PR)`), updates its rows as the PRs change, and writes the candidate version into the header once the unit merges.

Every section collapses and expands. Its header shows its id, title and done count (`7 / 12`), plus open problems (`· 1 problem`).

Test environments use wow-mod-dev's `wow-env.js` (`<env>` below) and need the game closed. Each profile snapshots first, and `<env> restore --client _forever_` ends each pass.

## Problems are failed tests

Write down anything that's wrong on its row. Claude triages every open problem the next time it reads the checklist:

1. **Blocks the release (the default).** Claude adds a **Fix** row under the flagged step (`2.2.1.3.fix`), fixes it on a branch, merges it as a new candidate and restamps the build. Then come **Re-test** rows for you (`2.2.1.3.retest`). The flag clears only when the re-test passes.
2. **Deferred, only on your word ("not this release").** It's filed in `BACKLOG.md` with your note and listed as a known issue in the release notes.
3. **The step was wrong, not the code.** Claude fixes the row's text, and you re-check that row only.

The release needs **zero open problems**.

<details open>
<summary><b>1 Stage 1: automated</b> · 0 / 3</summary>

- [ ] 1.1 `pipeline.js loop` passes (bracket check, smoke tests, install, installed copy verified) `auto executed · after each change` `auto validated`
- [ ] 1.2 Nothing crosses Blizzard's add-on rules: chat is sent only on a click or a typed command, one message per press; no combat log parsing `auto executed · before smoke`
- [ ] 1.3 No character, guild, realm or account names in the repo, commits, fixtures or screenshots `auto executed · before smoke`

</details>

<details open>
<summary><b>2.1 Smoke pass</b> · 0 / 5</summary>

- [ ] 2.1.1 `<env> snapshot pre-smoke` `auto executed · game closed`
- [ ] 2.1.2 [beta] Clean install (`<env> profile clean --addon ProgressReport --addon !BugGrabber`): full restart, log in: no Lua errors (`/console scriptErrors 1`), `/progress` opens the window
- [ ] 2.1.3 [beta] Upgrade from the last release (`<env> profile upgrade --addon ProgressReport --from vX.Y.Z`): your history, snapshots, settings and chat logging level are kept (skip until there is a release)
- [ ] 2.1.4 With no other addons (`<env> profile only ProgressReport !BugGrabber BugSack`): log in, the recap works alone, no errors
- [ ] 2.1.5 `<env> restore --client _forever_` `auto executed · after you say the smoke pass is done`

</details>

<details open>
<summary><b>2.2.1 Weekly recap first build</b> · 0 / 27</summary>

- [ ] 2.2.1.1 [beta] Loads without Lua errors on a fresh install and after `/reload`
- [ ] 2.2.1.2 [beta] `/progress`, `/preport` and the Toggle Progress Report key binding each open and close the window
- [ ] 2.2.1.3 [release] The period dropdown switches between This week, Last week, Last 7 days, Last 30 days, This month, Last month and All time, and the numbers change to match
- [ ] 2.2.1.4 [beta] Three columns show: this character, this realm and faction, and the account, with your other characters' progress in the last two
- [ ] 2.2.1.5 [release] Level-up: gaining a level adds +1 level (and the XP) to all three columns and a line in the timeline
- [ ] 2.2.1.6 [release] Gold: earning or spending gold changes the net gold for the period by that amount
- [ ] 2.2.1.7 [release] Profession skill-up: a skill-up shows under skill-ups with the profession and its new rank
- [ ] 2.2.1.8 [beta] Dungeon first clear: killing a dungeon's last boss (e.g. Archmage Arugal in Shadowfang Keep) adds a first clear; on a second character the account column says "2 characters cleared"
- [ ] 2.2.1.9 [backlog] Raid boss: a first raid boss kill shows as a first kill and a milestone
- [ ] 2.2.1.10 [release] Milestones: reaching a level that's a multiple of 10 (or a gold peak or profession rank) adds a milestone and, with announcements on, a chat line only you see
- [ ] 2.2.1.11 [beta] Weekly pop-up: the first login of a character in a new week shows last week's recap once; a relog or `/reload` the same week doesn't show it again; another character shows it once too
- [ ] 2.2.1.12 [release] Pop-up frequency: Never stops it; Every month shows it at the first login of a new month; `/progress popup` shows it now whatever the setting
- [ ] 2.2.1.13 [release] Week definition: switching between Monday to Sunday, Sunday to Saturday, Weekly reset and Rolling 7 days changes the This week and Last week date ranges in the window header; This month and Last month stay calendar months
- [ ] 2.2.1.14 [beta] Share → Guild posts one line with this character's wins to guild chat
- [ ] 2.2.1.15 [backlog] Share → Party and Raid post to that chat; with no group they say you're not in one instead of sending
- [ ] 2.2.1.16 [release] Share → Whisper... asks for a name and whispers it; `/progress share whisper <name>` does the same
- [ ] 2.2.1.17 [release] Share → Copy text... shows the full recap selected, ready for Ctrl+C
- [ ] 2.2.1.18 [backlog] The [Share] link next to a win in the timeline shares just that win
- [ ] 2.2.1.19 [beta] The Snapshot button takes a snapshot: it appears in the gallery with your level, gold, zone, professions and gear
- [ ] 2.2.1.20 [release] `/progress snap Hit 30!` takes a snapshot with that label, and the Take a snapshot key binding takes one too
- [ ] 2.2.1.21 [backlog] Auto snapshot: with Major milestones, a first clear or every-10-levels milestone adds a snapshot by itself
- [ ] 2.2.1.22 [release] Screenshots: with Manual snapshots only, a manual snapshot saves a screenshot (Screenshots folder) and an auto one doesn't; Never saves none
- [ ] 2.2.1.23 [release] Gallery (`/progress snaps`): hovering a gear link shows the item tooltip; [Share] on a snapshot posts it
- [ ] 2.2.1.24 [beta] Settings page: `/progress settings` and `/progress options` open it; every dropdown shows the current choice ticked, with a tooltip on each option, and the choice is kept after `/reload`
- [ ] 2.2.1.25 [release] Chat logging: a fresh install starts at Off; `/progress log basic` and `/progress log off` change what shows; your saved level stays after `/reload`
- [ ] 2.2.1.26 [backlog] `/pr` opens the window when no other addon uses `/pr`; with an addon that uses `/pr`, `/pr` stays theirs and `/progress` still works
- [ ] 2.2.1.27 [backlog] `/progress help` lists the commands; an unknown word says "Unknown command: /progress help lists them"

</details>

<details>
<summary><b>2.2.4 Fix: Timeline and Snapshots show one line</b> · 1 / 2</summary>

- [ ] 2.2.4.1 [beta] `/progress` on a period with several wins: the Timeline lists them from the top of its pane, newest first, and the mouse wheel scrolls to older ones
- [x] 2.2.4.2 [beta] `/progress snaps` shows each snapshot from the top: its label and date, then the character line, professions and gear
</details>

<details open>
<summary><b>2.2.18 Gold kept at logout</b> · 0 / 2</summary>

- [ ] 2.2.18.1 [beta] After `/reload` on the fixed build, a character that has played since 1.0.0 shows net gold for This week that matches what it earned or spent since the reload (not 0, not its whole balance)
- [ ] 2.2.18.2 [release] Log out and back in on the same day: the gold earned before logging out still counts in This week

</details>

<details>
<summary><b>2.2.17 Demo tour and What's new popups</b> · 0 / 4</summary>

- [ ] 2.2.17.1 [beta] `/progress demo`: Next through all 8 steps; each shows the made-up account (Demo Paladin, Sample Mage, Sample Rogue, Sample Druid) with a red DEMO marker, and the tour panel sits beside the window's right edge; Share... → Guild, a [Share] link and Take snapshot send nothing and take no screenshot ("during the demo tour nothing is sent to chat"); End tour brings back your own recap and settings
- [ ] 2.2.17.2 [beta] After the upgrade, a few seconds after login (after the weekly recap if it shows): the What's new popup lists 1.1.0; Take the tour starts the tour; it doesn't show again after `/reload`
- [ ] 2.2.17.3 [release] `/progress whatsnew` shows the popup again; Escape and Close close it
- [ ] 2.2.17.4 [backlog] A fresh install (`<env> profile clean`) shows the Welcome popup once, with Take the tour
</details>

<details>
<summary><b>3 Release</b> · 0 / 3</summary>

- [ ] 3.1 `pipeline.js prep X.Y.Z` passes in a clean checkout (check, tests, package, zip verified) `auto executed · on your go` `auto validated`
- [ ] 3.2 The zip has one `ProgressReport/` folder, the TOC version filled in, and no dev files (`tools/verify-zip.ps1`) `auto executed · after prep` `auto validated`
- [ ] 3.3 Push the `vX.Y.Z` tag (Beta: standing permission once the [beta] rows pass; Release: your go-ahead after 3 days of play) `auto executed · after the gate`

</details>
