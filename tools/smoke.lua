-- A week of play on the account: Brisa (seeded) cleared Shadowfang Keep on Tuesday and played last week;
-- Aldren logs in on Thursday for the first time with Progress Report, levels, earns gold, skills up,
-- clears Shadowfang Keep too, shares and takes snapshots. Corvin lives on another realm.
local DAY = 86400
local NOW = STUB_TIME                       -- Thu Dec 3 2026, 12:00
local TUE = NOW - 2 * DAY                   -- Tue Dec 1
local LASTSAT = NOW - 5 * DAY               -- Sat Nov 28 (last week)
local function key(t) local d = os.date("*t", t); return d.year * 10000 + d.month * 100 + d.day end

ProgressReportDB = { chars = {
  ["Brisa-Testrealm"] = { name = "Brisa", realm = "Testrealm", faction = "Alliance", class = "PRIEST", level = 24,
    daily = { [key(LASTSAT)] = { m0 = 50000, m1 = 150000, xp = 12000, q = 5, p = 3600 },
      [key(TUE)] = { m0 = 150000, m1 = 130000, p = 1800 } },
    log = { { t = LASTSAT, k = "lvl", v = 23 }, { t = TUE, k = "lvl", v = 24 },
      { t = TUE, k = "boss", n = "Archmage Arugal", i = "Shadowfang Keep", f = true },
      { t = TUE, k = "clear", n = "Archmage Arugal", i = "Shadowfang Keep", f = true },
      { t = TUE, k = "ms", text = "First clear: Shadowfang Keep", icon = "x", major = true, kind = "clear" } },
    skills = { Herbalism = 80 }, ms = {}, firsts = { clears = { ["Shadowfang Keep"] = TUE }, bosses = {} } },
  ["Corvin-Otherrealm"] = { name = "Corvin", realm = "Otherrealm", faction = "Horde", class = "WARRIOR", level = 40,
    daily = { [key(TUE)] = { m0 = 10000, m1 = 90000, p = 600 } }, log = { { t = TUE, k = "lvl", v = 40 } },
    skills = {}, ms = {}, firsts = { clears = {}, bosses = {} } },
  -- Saved by 1.0.0, which stored the 0 that GetMoney() gives during logout.
  ["Daro-Testrealm"] = { name = "Daro", realm = "Testrealm", faction = "Alliance", class = "ROGUE", level = 12,
    money = 0, peak = 250000, daily = { [key(TUE)] = { m0 = 0, m1 = 0, p = 900 } }, log = {},
    skills = {}, ms = {}, firsts = { clears = {}, bosses = {} } },
} }

LOGIN()
local ns = ProgressReport
local db = ProgressReportDB
EXPECT("ProgressReport global exists", ns ~= nil)
EXPECT("defaults filled in", db.settings.popup == "weekly" and db.settings.weekStart == "mon" and db.settings.autoSnap == "major")
EXPECT("chatLog not saved by default", db.chatLog == nil)
EXPECT("/progress, /preport registered", SLASH_PROGRESSREPORT1 == "/progress" and SLASH_PROGRESSREPORT2 == "/preport")
EXPECT("/pr claimed when free", rawget(_G, "SLASH_PROGRESSREPORT3") == "/pr")
local daro = db.chars["Daro-Testrealm"]
EXPECT("logout zeros from 1.0.0 dropped", db.v == 2 and daro.money == nil and daro.daily[key(TUE)].m1 == nil and daro.daily[key(TUE)].m0 == nil)
EXPECT("other balances kept", db.chars["Brisa-Testrealm"].daily[key(TUE)].m1 == 130000)
db.chars["Daro-Testrealm"] = nil  -- only here for the repair; the counts below expect three characters
local c = db.chars["Aldren-Testrealm"]
EXPECT("character record made", c ~= nil and c.name == "Aldren" and c.class == "MAGE" and c.level == 19)
EXPECT("existing levels are the baseline", c.ms.lvl10 == 0 and c.ms.lvl20 == nil)
EXPECT("existing gold is the baseline", c.ms.gold100 == 0 and c.peak == 1000000)
EXPECT("professions read", c.skills.Tailoring == 145 and c.skills.Enchanting == 140)

-- The pop-up: due (new character) and Brisa played last week, so it shows last week.
EXPECT("weekly pop-up shown at login", ns.lastPopup == "lastweek", ns.lastPopup)
EXPECT("pop-up marked for this week", c.popWeekAt == ns.WeekStart(NOW))
ns.lastPopup = nil
ns.MaybePopup()
EXPECT("pop-up only once per week", ns.lastPopup == nil)

-- Weeks and months
local function ymd(t) return os.date("%Y-%m-%d %H:%M", t) end
EXPECT("Monday week starts Mon Nov 30", ymd(ns.WeekStart(NOW, "mon")) == "2026-11-30 00:00", ymd(ns.WeekStart(NOW, "mon")))
EXPECT("Sunday week starts Sun Nov 29", ymd(ns.WeekStart(NOW, "sun")) == "2026-11-29 00:00", ymd(ns.WeekStart(NOW, "sun")))
STUB_RESET_IN = 5 * DAY + 3 * 3600          -- next reset: Tue Dec 8, 15:00
EXPECT("reset week starts at the last reset", ymd(ns.WeekStart(NOW, "reset")) == "2026-12-01 15:00", ymd(ns.WeekStart(NOW, "reset")))
STUB_RESET_IN = nil
EXPECT("reset week falls back to Monday without the API", ymd(ns.WeekStart(NOW, "reset")) == "2026-11-30 00:00")
local a, b = ns.Range("lastweek")
EXPECT("last week is Nov 23 to Nov 30", ymd(a) == "2026-11-23 00:00" and ymd(b) == "2026-11-30 00:00", ymd(a) .. " / " .. ymd(b))
a, b = ns.Range("lastmonth")
EXPECT("last month is the calendar month", ymd(a) == "2026-11-01 00:00" and ymd(b) == "2026-12-01 00:00", ymd(a) .. " / " .. ymd(b))
a, b = ns.Range("thismonth")
EXPECT("this month starts on the 1st", ymd(a) == "2026-12-01 00:00" and b == NOW + 1)
EXPECT("range text", ns.RangeText("lastweek") == "Nov 23 to Nov 29", ns.RangeText("lastweek"))
db.settings.weekStart = "rolling"
a, b = ns.Range("thisweek")
EXPECT("rolling week is the last 7 days", a == NOW - 7 * DAY and b == NOW + 1)
EXPECT("months stay calendar months with rolling weeks", ns.Range("lastmonth") == ns.MonthStart(NOW, -1))
db.settings.weekStart = "mon"

-- Progress
STUB_XP = 1500; FIRE("PLAYER_XP_UPDATE", "player")
STUB_XP = 19800; FIRE("PLAYER_XP_UPDATE", "player")
STUB_LEVEL, STUB_XP, STUB_XPMAX = 20, 300, 22000
FIRE("PLAYER_XP_UPDATE", "player")
FIRE("PLAYER_LEVEL_UP", 20)
local today = c.daily[key(NOW)]
EXPECT("XP counted across the level-up", today.xp == 500 + 18300 + 500, today.xp)
EXPECT("level 20 milestone", c.ms.lvl20 ~= nil and c.log[#c.log].text == "Reached level 20")
STUB_MONEY = 1420000; FIRE("PLAYER_MONEY")
STUB_PROFS[1][2] = 150; FIRE("SKILL_LINES_CHANGED"); RUN_TIMERS()
STUB_PROFS[1][2] = 155; FIRE("CHAT_MSG_SKILL", "Your skill in Tailoring has increased to 155."); RUN_TIMERS()
local skillLines = 0
for _, e in ipairs(c.log) do if e.k == "skill" then skillLines = skillLines + 1 end end
EXPECT("a day's skill-ups are one line", skillLines == 1, skillLines)
EXPECT("Tailoring 150 milestone", c.ms["skill:Tailoring150"] ~= nil)
FIRE("QUEST_TURNED_IN", 100, 500, 0)
FIRE("CHAT_MSG_COMBAT_FACTION_CHANGE", "You are now Honored with Stormwind.")
EXPECT("reputation milestone", c.ms["rep:Stormwind:Honored"] ~= nil)

-- Shadowfang Keep: the encounter ends, then BOSS_KILL for the same boss counts once.
STUB_INSTANCE = { "Shadowfang Keep", "party" }
FIRE("ENCOUNTER_END", 1, "Archmage Arugal", 1, 5, 1)
FIRE("BOSS_KILL", 1, "Archmage Arugal")
local kills = 0
for _, e in ipairs(c.log) do if e.k == "boss" then kills = kills + 1 end end
EXPECT("boss kill counted once", kills == 1, kills)
EXPECT("first clear recorded", c.firsts.clears["Shadowfang Keep"] ~= nil and c.ms["clear:Shadowfang Keep"] ~= nil)
RUN_TIMERS()
local auto = db.snaps[#db.snaps]
EXPECT("major milestone took an auto snapshot", auto and auto.auto and auto.label == "First clear: Shadowfang Keep")
EXPECT("auto snapshots take no screenshot by default", STUB_SHOTS == 0, STUB_SHOTS)
-- A failed attempt doesn't count; a raid boss that isn't last is a raid first kill.
STUB_INSTANCE = { "Molten Core", "raid" }
FIRE("ENCOUNTER_END", 2, "Lucifron", 9, 40, 0)
EXPECT("wipe not counted", c.firsts.bosses.Lucifron == nil)
FIRE("ENCOUNTER_END", 2, "Lucifron", 9, 40, 1)
EXPECT("raid first kill milestone", c.ms["boss:Lucifron"] ~= nil)
-- The Deadmines through the target: seen alive, then dead.
STUB_INSTANCE = { "The Deadmines", "party" }
STUB_TARGET = { name = "Edwin VanCleef", dead = false }
FIRE("PLAYER_TARGET_CHANGED")
STUB_TARGET.dead = true
FIRE("UNIT_HEALTH", "target")
EXPECT("last boss dying as the target clears the dungeon", c.firsts.clears["The Deadmines"] ~= nil)
STUB_TARGET = { name = "Bazzalan", dead = true }
FIRE("PLAYER_TARGET_CHANGED")
EXPECT("an old corpse doesn't count", c.firsts.clears["Ragefire Chasm"] == nil)
STUB_TARGET, STUB_INSTANCE = nil, { "Elwynn Forest", "none" }
TICK(60)
EXPECT("time played counted", (today.p or 0) >= 60, today.p)
RUN_TIMERS()

-- Summaries for this week
a, b = ns.Range("thisweek")
local me = ns.Summarize("char", a, b)
EXPECT("char: +1 level", me.levels == 1 and me.levelRows[1].from == 19 and me.levelRows[1].to == 20)
EXPECT("char: +42g net", me.money == 420000, me.money)
EXPECT("char: +10 skill-ups", me.skillups == 10 and me.skills.Tailoring.top == 155, me.skillups)
EXPECT("char: quests", me.quests == 1)
local realm = ns.Summarize("realm", a, b)
EXPECT("realm: Aldren and Brisa", realm.chars == 2, realm.chars)
EXPECT("realm: SFK first-cleared by 2 characters", #realm.clears["Shadowfang Keep"].first == 2)
EXPECT("realm: gold nets both", realm.money == 420000 - 20000, realm.money)
local acct = ns.Summarize("account", a, b)
EXPECT("account: 3 characters, all active", acct.chars == 3 and acct.active == 3, acct.active)
EXPECT("account: levels from everyone", acct.levels == 3, acct.levels)
local top = ns.TopWins(acct, 3)
EXPECT("top win is a raid first or a clear", top[1] and (top[1].label:find("Lucifron") or top[1].label:find("First clear")), top[1] and top[1].label)
local col = ns.ColumnText(realm)
EXPECT("realm column lists the shared clear", col:find("Shadowfang Keep: 2 chars", 1, true) ~= nil, col)

-- Sharing
local lines = ns.ShareText("char", "thisweek")
local text = table.concat(lines, "\n")
print(text)
EXPECT("recap share is a title and up to 4 short lines", #lines >= 3 and #lines <= 5, #lines)
EXPECT("title line has only who and when", lines[1] == "[Progress Report] Aldren, this week", lines[1])
for i, line in ipairs(lines) do EXPECT("share line " .. i .. " fits a chat line", #line <= 255, #line) end
EXPECT("share text has no escape codes", not text:find("|", 1, true), text)
EXPECT("share text names the clear", text:find("- First clears: Shadowfang Keep", 1, true) ~= nil, text)
local acctText = table.concat(ns.ShareText("account", "thisweek"), "\n")
print(acctText)
EXPECT("account share counts characters", acctText:find("Shadowfang Keep (2 characters)", 1, true) ~= nil, acctText)
ns.view.period = "thisweek"
SLASH("share guild")
EXPECT("/progress share guild posts to guild", STUB_SENT[1] and STUB_SENT[1].chan == "GUILD", STUB_SENT[1] and STUB_SENT[1].chan)
EXPECT("one press posts every line, in order", #STUB_SENT == #lines and STUB_SENT[#lines].msg == lines[#lines], #STUB_SENT)
STUB_GUILD = false
SLASH("share guild")
EXPECT("no guild, no post", #STUB_SENT == #lines and LAST_CHAT:find("not in a guild", 1, true) ~= nil, LAST_CHAT)
SLASH("share whisper Brisa account")
local w = STUB_SENT[#lines + 1]
EXPECT("whisper share", w and w.chan == "WHISPER" and w.target == "Brisa" and STUB_SENT[#STUB_SENT].target == "Brisa")
-- Long lists end in "+N more"; a week with one kind of news is one line.
local realSummarize = ns.Summarize
local fake = { levels = 0, levelRows = {}, clears = {}, wins = {}, skills = {}, skillups = 0, money = 0, quests = 0 }
for i = 1, 9 do fake.wins[i] = { t = i, kind = "raid", text = "First kill: A Boss With A Long Name " .. i, who = "Aldren" } end
ns.Summarize = function() return fake end
local one = ns.ShareText("char", "thisweek")
EXPECT("one kind of news is one line, cut with +N more", #one == 1 and #one[1] <= 255 and one[1]:find(", +5 more", 1, true) ~= nil, one[1])
fake.wins = {}
EXPECT("an empty week still says something", ns.ShareText("char", "thisweek")[1]:find("just getting started", 1, true) ~= nil)
ns.Summarize = realSummarize
SLASH("share whisper")
EXPECT("whisper without a name asks", STUB_POPUP and STUB_POPUP.which == "PROGRESSREPORT_WHISPER")
SLASH("share copy")
EXPECT("copy window shows the recap", ProgressReportCopyFrame:IsShown())
ns.OpenShareMenu(ProgressReportFrame)
local scopeItem = MENU_FIND(nil, "Whole account")
EXPECT("share menu offers each scope", scopeItem ~= nil and MENU_FIND(nil, "This character") ~= nil)
EXPECT("no guild channel without a guild", MENU_FIND(scopeItem.children, "Guild") == nil and MENU_FIND(scopeItem.children, "Copy text...") ~= nil)
STUB_GUILD = true

-- The window
ProgressReportFrame:Hide()
SLASH("")
EXPECT("/progress toggles the window", ProgressReportFrame:IsShown())
SLASH("lastmonth")
EXPECT("/progress lastmonth switches period", ns.view.period == "lastmonth")
SLASH("week")
RUN_TIMERS()
EXPECT("window title", ProgressReportFrame.TitleText:GetText() == "Progress Report")
local feed = PANE_TEXT(ns.feedPane)
EXPECT("timeline lists wins with share links", feed:find("First clear: Shadowfang Keep", 1, true) ~= nil
  and feed:find("[Share]", 1, true) ~= nil, feed)
EXPECT("timeline shows both characters", feed:find("Brisa", 1, true) ~= nil and feed:find("Aldren", 1, true) ~= nil)
local top = rawget(ns.feedPane, "__lines")[1] or ""
EXPECT("timeline fills from the top, newest entry first", rawget(ns.feedPane, "__mode") == SCROLLING_MESSAGE_FRAME_INSERT_MODE_TOP
  and top:find("prwin:1", 1, true) ~= nil, top)
local click = ns.feedPane:GetScript("OnHyperlinkClick")
STUB_MENU = nil
click(ns.feedPane, "prwin:1", "[Share]", "LeftButton")
EXPECT("a [Share] link opens the share menu", STUB_MENU and MENU_FIND(nil, "Guild") ~= nil)
MENU_FIND(nil, "Guild").fn()
EXPECT("sharing one win posts it", STUB_SENT[#STUB_SENT].msg:find("^%[Progress Report%] ") ~= nil, STUB_SENT[#STUB_SENT].msg)

-- Snapshots
SLASH("snap First mount!")
RUN_TIMERS()
local s = db.snaps[#db.snaps]
EXPECT("snapshot saved", s and s.label == "First mount!" and s.level == 20 and #s.gear == 3 and s.ilvl == 30)
EXPECT("manual snapshot takes a screenshot", STUB_SHOTS == 1, STUB_SHOTS)
EXPECT("snapshot in the log", c.log[#c.log].k == "snap")
db.settings.shots = "never"
SLASH("snap quiet")
RUN_TIMERS()
EXPECT("screenshots off", STUB_SHOTS == 1)
SLASH("snap")
EXPECT("/progress snap alone asks for a name", STUB_POPUP.which == "PROGRESSREPORT_SNAPSHOT")
local snapText = ns.SnapShareText(s)
EXPECT("snapshot share text", snapText:find("Landmark - Aldren: First mount!", 1, true) ~= nil and #snapText <= 255, snapText)
SLASH("snaps")
EXPECT("gallery opens", ProgressReportSnapsFrame:IsShown())

-- Pop-up settings
c.popWeekAt = nil
db.settings.popup = "never"
ns.MaybePopup()
EXPECT("never: no pop-up", ns.lastPopup == nil)
db.settings.popup = "monthly"
ns.MaybePopup()
EXPECT("monthly: last month's recap", ns.lastPopup == "lastmonth" and c.popMonth == 202612, ns.lastPopup)
ns.lastPopup = nil
db.settings.popup = "biweekly"
c.popWeekAt = ns.WeekStart(NOW) - 7 * DAY
ns.MaybePopup()
EXPECT("every 2 weeks: not after one week", ns.lastPopup == nil)
c.popWeekAt = ns.WeekStart(NOW) - 14 * DAY
ns.MaybePopup()
EXPECT("every 2 weeks: after two weeks", ns.lastPopup == "last2weeks", ns.lastPopup)
ns.lastPopup = nil
db.settings.popup, db.settings.weekStart = "weekly", "rolling"
c.popAt = NOW - 3 * DAY
ns.MaybePopup()
EXPECT("rolling: not before 7 days", ns.lastPopup == nil)
c.popAt = NOW - 8 * DAY
ns.MaybePopup()
EXPECT("rolling: after 7 days", ns.lastPopup == "7d", ns.lastPopup)
db.settings.weekStart = "mon"

-- Settings and commands
SLASH("settings")
EXPECT("/progress settings opens the page", STUB_OPENED == 42)
STUB_OPENED = nil
SLASH("options")
EXPECT("/progress options opens the page", STUB_OPENED == 42)
local popupChoices = DROPDOWN(ProgressReport_popupDropDown)
EXPECT("pop-up dropdown has 5 choices", #popupChoices == 5, #popupChoices)
popupChoices[4].func(nil, popupChoices[4].arg1)
EXPECT("picking a choice saves it", db.settings.popup == "monthly", db.settings.popup)
EXPECT("week dropdown has 4 choices", #DROPDOWN(ProgressReport_weekStartDropDown) == 4)
SLASH("log basic")
EXPECT("/progress log basic saved", db.chatLog == "basic")
SLASH("log nonsense")
EXPECT("bad level rejected", db.chatLog == "basic")
SLASH("debug")
EXPECT("/progress debug turns verbose on", db.chatLog == "verbose")
SLASH("bogus")
EXPECT("unknown word answers", LAST_CHAT:find("Unknown command", 1, true) ~= nil, LAST_CHAT)
SLASH("help")
EXPECT("money text", ns.MoneyText(123405) == "12g 34s 5c" and ns.MoneyText(-500) == "-5s" and ns.MoneyText(420000, true) == "+42g")
EXPECT("duration text", ns.DurationText(3 * 3600 + 5 * 60) == "3h 05m" and ns.DurationText(90000) == "1d 1h")
STUB_MONEY = 0; FIRE("PLAYER_LOGOUT"); STUB_MONEY = 1420000
EXPECT("logout keeps the balance (GetMoney() is 0 then)", c.money == 1420000 and c.daily[key(NOW)].m1 == 1420000, c.money)
