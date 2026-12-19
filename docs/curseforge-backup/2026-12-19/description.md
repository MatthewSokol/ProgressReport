**A weekly recap of your progress in Azeroth.** Progress Report keeps track of what every one of your characters achieved (levels, first dungeon clears, raid kills, gold, profession skill-ups, milestones) and shows it as a recap for this character, this realm and faction, and your whole account. Once a week it pops up with what you did, and you can share your wins with friends or your guild in one click.

For **WoW Forever**.

## How to use it

Install it and play: it records on its own. Type `/progress` for your recap, and once a week it pops up by itself.

New here? Type `/progress demo` for a two-minute tour of every feature, with a made-up account in the real windows (marked DEMO; nothing is sent or saved).

## What makes Progress Report different

*   **What changed, not just what you have.** Alt trackers show your characters as they are now. Progress Report shows what moved this week or month, and when.
*   **More than gold.** Gold sits next to levels, first clears, raid kills, skill-ups and milestones in one recap.
*   **Across all your characters.** One recap for the character, the realm and faction, and the account, with firsts counted across alts ("2 characters cleared Shadowfang Keep").
*   **Made to share.** One click posts your wins to guild, party, raid or a friend, and landmark snapshots keep the big moments.

## Features

*   **Recap window** (`/progress`): pick a period (this week, last week, the last 7 days, the last 30 days, this month, last month or all time) and see three columns side by side:
    *   **This character:** levels and XP gained, net gold, skill-ups per profession, quests, deaths, time played.
    *   **This realm and faction:** the same, summed over your characters there.
    *   **Account:** everything, with firsts rolled up across characters, for example "Shadowfang Keep: 2 characters cleared".
*   **Weekly pop-up:** the first time each character logs in in a new week, Progress Report shows last week's recap. You choose how often (every week, every 2 weeks, every month, both, or never) and what a week is (Monday to Sunday, Sunday to Saturday, weekly reset to weekly reset, or a rolling 7 days). Months are always calendar months.
*   **First clears and raid kills:** the last boss of each dungeon counts as a clear, and every raid boss counts, the first time each character kills it.
*   **Milestones:** every 10 levels and max level, gold peaks (10g, 100g, 1,000g, 5,000g), profession ranks (75, 150, 225, 300), reputation Honored, Revered and Exalted, first clears and first raid kills. Each one appears in the timeline, with an optional chat line only you see.
*   **Share your wins:** the **Share** button (Guild, Party, Raid, Whisper…, Copy text…), the **\[Share\]** link next to any win in the timeline, or `/progress share`. Copy text gives you the whole recap to paste into Discord.
*   **Landmark snapshots:** capture your character at a big moment with the **Snapshot** button, `/progress snap Hit 60!`, a key binding, or automatically at milestones. A snapshot keeps your level, gold, zone, professions, equipped gear and average item level, plus an optional screenshot. The gallery (`/progress snaps`) shows each one with hoverable gear links.

## Commands

| Command                                                                                                                                             | What it does                                                                                                                     |
| --------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| <code>/progress</code>                                                                                                                              | Open or close the recap window (also <code>/preport</code>, and <code>/pr</code> when no other addon uses it)                    |
| <code>/progress week</code>, <code>lastweek</code>, <code>7d</code>, <code>30d</code>, <code>month</code>, <code>lastmonth</code>, <code>all</code> | Open the recap for that period                                                                                                   |
| <code>/progress share [guild\|party\|raid\|whisper &lt;name&gt;\|copy]</code>                                                                       | Share this character's wins                                                                                                      |
| <code>/progress snap [label]</code>                                                                                                                 | Take a landmark snapshot                                                                                                         |
| <code>/progress snaps</code>                                                                                                                        | Open the snapshot gallery                                                                                                        |
| <code>/progress popup</code>                                                                                                                        | Show the weekly pop-up now                                                                                                       |
| <code>/progress demo</code>                                                                                                                         | A two-minute tour of every feature (<code>next</code>, <code>back</code>, <code>off</code>, <code>list</code>, or a step's name) |
| <code>/progress whatsnew</code>                                                                                                                     | What's new in this version                                                                                                       |
| <code>/progress settings</code> (or <code>options</code>)                                                                                           | Open the settings                                                                                                                |
| <code>/progress log off\|basic\|verbose</code>                                                                                                      | How much the addon logs to chat (off by default)                                                                                 |
| <code>/progress help</code>                                                                                                                         | List the commands                                                                                                                |

Key bindings (Key Bindings → AddOns → Progress Report): **Toggle Progress Report** and **Take a snapshot**.

## Settings

Options → AddOns → Progress Report, or `/progress settings`:

*   **Pop-up:** Never, Every week (default), Every 2 weeks, Every month, Every week and month.
*   **A week runs:** Monday to Sunday (default), Sunday to Saturday, Weekly reset to weekly reset, Rolling 7 days.
*   **Auto snapshots:** Off, Major milestones (default), Every milestone.
*   **Screenshots with snapshots:** Never, Manual snapshots only (default), All snapshots.
*   **Announce milestones in chat:** a line only you see (on by default).
*   **Chat logging:** Off (default), Basic.

## Privacy

Everything stays on your computer, in `ProgressReportDB`. Nothing is sent to anyone unless you click Share or type `/progress share`, and then only the one message you chose.

## License

MIT
