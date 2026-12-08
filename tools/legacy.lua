-- Legacy Points: each challenge is a win with the new total; recaps name 1 or 2 gains, count 3 or more,
-- and always say "for a total of X LP".
C_LegacyTest = { GetChallenges = function() end } -- a stand-in namespace for the probe to find
LOGIN()
local PR = ProgressReport
local c = PR.char
local function week() return PR.Summarize("char", PR.Range("thisweek")) end

EXPECT("no Legacy gains, no Legacy text", PR.LegacyText(week()) == nil)

PR.LegacyGain(101, "Reach level 20 with a Mage", 37)
EXPECT("a challenge is a win with its total", (c.log[#c.log].text or ""):find("for a total of 37 LP", 1, true) ~= nil)
EXPECT("one gain is named", PR.LegacyText(week()) == "+1 LP: Reach level 20 with a Mage, for a total of 37 LP", PR.LegacyText(week()))
PR.LegacyGain(101, "Reach level 20 with a Mage", 37)
EXPECT("a challenge counts once", select(1, PR.LegacySummary(week())) == 1)

STUB_TIME = STUB_TIME + 60
PR.LegacyGain(102, "Tailoring 150", 38)
EXPECT("two gains are both named", PR.LegacyText(week()) == "+2 LP: Reach level 20 with a Mage and Tailoring 150, for a total of 38 LP", PR.LegacyText(week()))
EXPECT("the column names them", PR.ColumnText(week()):find("Tailoring 150", 1, true) ~= nil)

STUB_TIME = STUB_TIME + 60
PR.LegacyGain(103, "Enchanting 150", 39)
EXPECT("three or more are counted", PR.LegacyText(week()) == "+3 Legacy Points, for a total of 39 LP", PR.LegacyText(week()))
EXPECT("the column doesn't list three", not PR.ColumnText(week()):find("Enchanting 150", 1, true))
EXPECT("the share line has it", PR.ShareText("char", "thisweek"):find("+3 Legacy Points, for a total of 39 LP", 1, true) ~= nil)
local top = false
for _, w in ipairs(PR.TopWins(week(), 5)) do if w.label:find("Legacy Points", 1, true) then top = true end end
EXPECT("it's a top win", top)

PR.LegacyGain(104, "Unknown total")
EXPECT("a gain without a known total still counts", (c.log[#c.log].text or ""):find("(+1 LP)", 1, true) ~= nil)

RUN_TIMERS()
local probe = ProgressReportDB.legacyProbe
local seen = false
for _, g in ipairs(probe and probe.globals or {}) do if g:find("C_LegacyTest: GetChallenges", 1, true) then seen = true end end
EXPECT("the probe saves the client's Legacy API names", seen)
