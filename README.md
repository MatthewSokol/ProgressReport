# Progress Report

**A weekly recap of your progress in Azeroth.** Progress Report keeps track of what every one of your characters achieved (levels, first dungeon clears, raid kills, gold, profession skill-ups, milestones) and shows it as a recap for this character, this realm and faction, and your whole account. Once a week it pops up with what you did, and you can share your wins with friends or your guild in one click.

For **WoW Forever**.

## How to use it

Install it and play: it records on its own. Type `/progress` for your recap, and once a week it pops up by itself.

New here? Type `/progress demo` for a two-minute tour of every feature, with a made-up account in the real windows (marked DEMO; nothing is sent or saved).

## What makes Progress Report different

- **What changed, not just what you have.** Alt trackers show your characters as they are now. Progress Report shows what moved this week or month, and when.
- **More than gold.** Gold sits next to levels, first clears, raid kills, skill-ups and milestones in one recap.
- **Across all your characters.** One recap for the character, the realm and faction, and the account, with firsts counted across alts ("2 characters cleared Shadowfang Keep").
- **Made to share.** One click posts your wins to guild, party, raid or a friend, and landmark snapshots keep the big moments.

## Features

- **Recap window** (`/progress`): pick a period (this week, last week, the last 7 days, the last 30 days, this month, last month or all time) and see three columns side by side:
  - **This character:** levels and XP gained, net gold, skill-ups per profession, quests, deaths, time played.
  - **This realm and faction:** the same, summed over your characters there.
  - **Account:** everything, with firsts rolled up across characters, for example "Shadowfang Keep: 2 characters cleared".
- **Weekly pop-up:** the first time each character logs in in a new week, Progress Report shows last week's recap. You choose how often (every week, every 2 weeks, every month, both, or never) and what a week is (Monday to Sunday, Sunday to Saturday, weekly reset to weekly reset, or a rolling 7 days). Months are always calendar months.
- **First clears and raid kills:** the last boss of each dungeon counts as a clear, and every raid boss counts, the first time each character kills it.
- **Milestones:** every 10 levels and max level, gold peaks (10g, 100g, 1,000g, 5,000g), profession ranks (75, 150, 225, 300), reputation Honored, Revered and Exalted, first clears and first raid kills. Each one appears in the timeline, with an optional chat line only you see.
- **Attune support:** with the Attune addon installed, every attunement and dungeon quest chain it finishes is a milestone too ("Attuned: Molten Core"), and raid attunements show in your top wins. Progress Report only reads Attune's data.
- **Share your wins:** the **Share** button (Guild, Party, Raid, Whisper..., Copy text...), the **[Share]** link next to any win in the timeline, or `/progress share`. A recap posts as up to five short lines (levels, first clears, milestones), not a wall of text. Copy text gives you the whole recap to paste into Discord.
- **Landmark snapshots:** capture your character at a big moment with the **Snapshot** button, `/progress snap Hit 60!`, a key binding, or automatically at milestones. A snapshot keeps your level, gold, zone, professions, equipped gear and average item level, plus an optional screenshot. The gallery (`/progress snaps`) shows each one with hoverable gear links.

## Screenshots

![The recap window: top wins, three columns and the timeline](docs/screenshots/recap.png)
*Your week at a glance: top wins, this character, your realm and your whole account, and a timeline of every win.*

![The weekly pop-up](docs/screenshots/popup.png)
*The weekly pop-up on your first login after the week ends.*

![The Share menu](docs/screenshots/share.png)
*Share your week for one character, your realm or your whole account.*

![The snapshot gallery](docs/screenshots/snapshots.png)
*Landmark snapshots with your gear, gold and professions at that moment.*

![Switching periods, then the Share menu](docs/screenshots/demo.gif)
*Switch periods, then share the week from the Share menu.*

## Commands

| Command | What it does |
| --- | --- |
| `/progress` | Open or close the recap window (also `/preport`, and `/pr` when no other addon uses it) |
| `/progress week`, `lastweek`, `7d`, `30d`, `month`, `lastmonth`, `all` | Open the recap for that period |
| `/progress share [guild\|party\|raid\|whisper <name>\|copy]` | Share this character's wins |
| `/progress snap [label]` | Take a landmark snapshot |
| `/progress snaps` | Open the snapshot gallery |
| `/progress popup` | Show the weekly pop-up now |
| `/progress demo` | A two-minute tour of every feature (`next`, `back`, `off`, `list`, or a step's name) |
| `/progress whatsnew` | What's new in this version |
| `/progress settings` (or `options`) | Open the settings |
| `/progress log off\|basic\|verbose` | How much the addon logs to chat (off by default) |
| `/progress help` | List the commands |

Key bindings (Key Bindings → AddOns → Progress Report): **Toggle Progress Report** and **Take a snapshot**.

## Settings

Options → AddOns → Progress Report, or `/progress settings`:

- **Pop-up:** Never, Every week (default), Every 2 weeks, Every month, Every week and month.
- **A week runs:** Monday to Sunday (default), Sunday to Saturday, Weekly reset to weekly reset, Rolling 7 days.
- **Auto snapshots:** Off, Major milestones (default), Every milestone.
- **Screenshots with snapshots:** Never, Manual snapshots only (default), All snapshots.
- **Announce milestones in chat:** a line only you see (on by default).
- **Chat logging:** Off (default), Basic.

## Privacy

With LagLens installed (optional), Progress Report's reports show up in LagLens snapshots for debugging: its own work (scans, recap builds), so a hitch can be traced to it or ruled out.

Everything stays on your computer, in `ProgressReportDB`. Nothing is sent to anyone unless you click Share or type `/progress share`, and then only the recap or win you chose.

<!-- feature-status:start -->
## Feature status

### Released

- **Attune support:** with the Attune addon installed, each attunement or dungeon quest chain it finishes is a milestone and a win ("Attuned: Molten Core"); raid attunements rank near the top of your top wins. What a character had already finished counts as its starting point, not as news.
- **LagLens reports:** with the LagLens addon installed, Progress Report tells it how often it scans professions, checks targets, logs events and builds a recap (and how long a slow recent one took), so a hitch can be traced. Nothing is sent anywhere, and nothing changes without LagLens.
- **Demo tour** (`/progress demo`): a two-minute walk through every feature with a made-up account in the real windows, marked DEMO. Nothing is sent to chat, no screenshot is taken and nothing is saved while it runs.
- **Welcome and What's new popups:** a short welcome after a fresh install, and the highlights after an update, each with a Take the tour button. `/progress whatsnew` shows it again.
- Recap window (`/progress`): your progress for this week, last week, the last 7 or 30 days, this month, last month or all time, side by side for this character, this realm and faction, and your whole account.
- Tracks levels and XP, net gold change, profession skill-ups, quests turned in, deaths and time played for every character you log in.
- First dungeon clears and raid boss kills per character, rolled up across your account ("Shadowfang Keep: 2 characters cleared").
- Milestones: every 10 levels, max level, gold peaks, profession ranks (75/150/225/300), reputation Honored/Revered/Exalted, first clears and first raid kills, with an optional chat announcement only you see.
- A recap pop-up once per character per week, or every 2 weeks, every month, or never; a week can run Monday to Sunday, Sunday to Saturday, reset to reset, or be a rolling 7 days. Months are calendar months.
- Share your wins: the Share button (Guild, Party, Raid, Whisper, Copy text), a [Share] link on each win, or `/progress share`. Nothing is sent unless you click or type it.
- Landmark snapshots: the Snapshot button, `/progress snap [label]`, a key binding, or automatically at milestones. Each keeps your level, gold, zone, professions, gear and average item level, with an optional screenshot, in a gallery with gear tooltips.
- Settings page (`/progress settings` or `/progress options`): pop-up frequency, week definition, auto snapshots, screenshots, milestone announcements and chat logging (off by default).

<!-- feature-status:end -->

## License

MIT
