-- Attune (another addon) marks a finished attunement with attuned[id] = 100. Progress Report reads that:
-- what a character had at the first look is the baseline, a later finish is a milestone. Attune keys a
-- Forever character by name alone.
Attune_Data = { attuneById = {
  ["101"] = { ID = "101", NAME = "Molten Core", GROUPSIZE = 40, ICON = "Interface\\Icons\\spell_fire_lavaspawn" },
  ["160"] = { ID = "160", NAME = "Ragefire Chasm", GROUPSIZE = 5, ICON = "Interface\\Icons\\spell_fire_fire" },
  ["163"] = { ID = "163", NAME = "The Hall of Thanes", GROUPSIZE = 5 },
} }
Attune_DB = { toons = { Aldren = { attuned = { ["160"] = 100, ["101"] = 40 } } } }

LOGIN()
local ns = ProgressReport
local c = ns.myChar
RUN_TIMERS()
EXPECT("an attunement already done is the baseline", c.ms["attune:160"] == 0 and c.attuneSeen == true)
local before = #c.log
EXPECT("no milestone for the baseline", before == 0 or c.log[before].kind ~= "attune")

Attune_DB.toons.Aldren.attuned["101"] = 100
TICK(15)
local e = c.log[#c.log]
EXPECT("a new raid attunement is a major milestone", e and e.kind == "attune" and e.text == "Attuned: Molten Core"
  and e.major == true and e.icon:find("lavaspawn", 1, true) ~= nil, e and e.text)

Attune_DB.toons.Aldren.attuned["163"] = 100
TICK(15)
e = c.log[#c.log]
EXPECT("a dungeon quest chain counts, not major", e and e.text == "Attuned: The Hall of Thanes" and not e.major)
local n = #c.log
TICK(15)
EXPECT("each attunement once", #c.log == n)

local wins = ns.TopWins(ns.Summarize("char", 0, time() + 60))
EXPECT("Molten Core leads the top wins", (wins[1] and wins[1].label:find("Molten Core", 1, true)), wins and wins[1] and wins[1].label)
EXPECT("Attune's data is left alone", Attune_DB.toons.Aldren.attuned["101"] == 100 and Attune_DB.toons.Aldren.ms == nil)
