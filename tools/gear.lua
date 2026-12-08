-- Gear wins: legendaries on loot, epics on equip and again on enchant, BoE epics private unless shared,
-- BiS drops from an installed BiS addon (a stand-in for GearQuest Forever here).
STUB_ITEMS = {
  [2001] = { "Testing Blade of Legends", 5, "INVTYPE_WEAPON", 1 },
  [2002] = { "Testing Cloak", 4, "INVTYPE_CLOAK", 2 },
  [2003] = { "Testing Helm", 4, "INVTYPE_HEAD", 1 },
  [2004] = { "Testing Boots", 4, "INVTYPE_FEET", 1 },
  [2005] = { "Testing Belt", 3, "INVTYPE_WAIST", 1 },
}
STUB_GEAR[8] = ITEM_LINK(2004) -- already worn before the feature saw this character
GearQuest = {
  GetEffectiveSpec = function() return "fire" end,
  Data = { GetEntriesByItemId = function(_, id)
    if id ~= 2005 then return {} end
    return { { curatedRank = 1, minLevel = 15, maxLevel = 24, classes = { MAGE = true }, specs = { fire = true },
      factions = { Alliance = true } } }
  end },
}
LOGIN()
local PR = ProgressReport
local c = PR.char
local function count(kind)
  local n = 0
  for _, e in ipairs(c.log) do if e.k == "ms" and e.kind == kind then n = n + 1 end end
  return n
end
local function loot(id, prefix) FIRE("CHAT_MSG_LOOT", (prefix or "You receive loot: ") .. ITEM_LINK(id) .. "."); RUN_TIMERS() end
local function equip(slot, id, enchant) STUB_GEAR[slot] = ITEM_LINK(id, enchant); FIRE("PLAYER_EQUIPMENT_CHANGED", slot, true); RUN_TIMERS() end

EXPECT("gear worn at first sight isn't a win", c.ms["epic:2004"] == 0 and count("epic") == 0)

loot(2001)
EXPECT("legendary counts on loot", c.ms["leg:2001"] and count("legendary") == 1)
EXPECT("legendary is a top win", PR.TopWins(PR.Summarize("char", PR.Range("thisweek")), 1)[1].label:find("Testing Blade of Legends", 1, true) ~= nil)

loot(2003)
EXPECT("a BoP epic doesn't count on loot", c.ms["epic:2003"] == nil and count("boe") == 0)
equip(1, 2003)
EXPECT("an epic counts when equipped", c.ms["epic:2003"] and count("epic") == 1)
equip(1, 2003, "1503")
EXPECT("and again when enchanted", c.ms["ench:2003"] and count("enchant") == 1)
FIRE("UNIT_INVENTORY_CHANGED", "player"); RUN_TIMERS()
EXPECT("each counts once", count("epic") == 1 and count("enchant") == 1)

loot(2002)
EXPECT("a BoE epic is celebrated on loot", c.ms["boe:2002"] and count("boe") == 1)
EXPECT("but isn't shared", not PR.ShareText("char", "thisweek"):find("Testing Cloak", 1, true) and not PR.CanShare("boe"))
PR.cfg.shareBoE = true
EXPECT("unless BoE sharing is on", PR.ShareText("char", "thisweek"):find("Testing Cloak", 1, true) ~= nil)
PR.cfg.shareBoE = false
equip(15, 2002, "2621")
EXPECT("an epic enchanted before it's worn is one win", c.ms["epic:2002"] and c.ms["ench:2002"] and count("epic") == 2 and count("enchant") == 1)
EXPECT("once worn, it's shared like any epic", PR.ShareText("char", "thisweek"):find("enchanted epic", 1, true) ~= nil)

equip(8, 2004, "911")
EXPECT("an epic worn before gets its enchant win", c.ms["ench:2004"] and count("enchant") == 2)

loot(2005)
EXPECT("a BiS drop from an installed BiS addon", c.ms["bis:2005"] and count("bis") == 1)
local bisText = ""
for _, e in ipairs(c.log) do if e.kind == "bis" then bisText = e.text end end
EXPECT("labelled with its list", bisText:find("Leveling BiS", 1, true) ~= nil, bisText)

loot(2001, "Brisa receives loot: ")
STUB_ITEMS[2006] = nil
FIRE("CHAT_MSG_LOOT", "You receive loot: |cffff8000|Hitem:2006::::::::60:::::::|h[Testing Relic]|h|r.")
STUB_ITEMS[2006] = { "Testing Relic", 5, "INVTYPE_TRINKET", 1 }
RUN_TIMERS()
EXPECT("item info that arrives late still counts", c.ms["leg:2006"] ~= nil)
EXPECT("other players' loot is ignored", count("legendary") == 2)

GearQuest.Data.GetEntriesByItemId = function() error("changed internals") end
STUB_ITEMS[2007] = { "Testing Ring", 4, "INVTYPE_FINGER", 1 }
loot(2007)
EXPECT("a broken BiS addon doesn't break loot tracking", c.ms["bis:2007"] == nil and PR.BiSTier(2007) == nil)
