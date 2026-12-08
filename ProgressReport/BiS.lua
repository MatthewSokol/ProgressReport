-- Best in slot: Progress Report has no BiS lists of its own. It asks the BiS addons the player has
-- installed, through one small adapter each. ns.BiSTier(itemID) returns a label such as "pre-raid" or
-- "leveling" when an installed addon ranks the item first for this character, otherwise nil.
-- Every adapter is guarded: another addon changing its internals must never break Progress Report.
local _, ns = ...

ns.BIS_SOURCES = {}

-- GearQuest Forever (global GearQuest): per-class hunt lists with a curated rank per level band, spec
-- and faction. Rank 1 in the band holding your level is that band's best item; at level 60 it's the
-- pre-raid list.
local function GearQuest(id)
  local GQ = rawget(_G, "GearQuest")
  local data = type(GQ) == "table" and GQ.Data
  if type(data) ~= "table" or type(data.GetEntriesByItemId) ~= "function" then return nil end
  local list = data:GetEntriesByItemId(id)
  if type(list) ~= "table" then return nil end
  local _, class = UnitClass("player")
  local level = UnitLevel("player") or 1
  local faction = UnitFactionGroup("player")
  local spec = type(GQ.GetEffectiveSpec) == "function" and GQ:GetEffectiveSpec() or nil
  for _, e in ipairs(list) do
    local ok = e.curatedRank == 1 and type(e.minLevel) == "number" and type(e.maxLevel) == "number"
      and level >= e.minLevel and level <= e.maxLevel
    if ok and type(e.classes) == "table" and next(e.classes) and not (e.classes[class] or e.classes[class:lower()]) then ok = false end
    if ok and spec and type(e.specs) == "table" and next(e.specs) and not e.specs[spec] then ok = false end
    if ok and faction and type(e.factions) == "table" and next(e.factions) and not e.factions[faction] then ok = false end
    if ok then return (e.minLevel >= 60) and "pre-raid" or "leveling" end
  end
  return nil
end
ns.BIS_SOURCES[#ns.BIS_SOURCES + 1] = { name = "GearQuest Forever", fn = GearQuest }

-- The first installed source that ranks the item best for this character.
function ns.BiSTier(id)
  if not id then return nil end
  for _, src in ipairs(ns.BIS_SOURCES) do
    local ok, tier = pcall(src.fn, id)
    if ok and tier then return tier end
    if not ok then ns.Log("verbose", "BiS source %s failed: %s", src.name, tostring(tier)) end
  end
  return nil
end

-- Which sources answer right now, for /progress debug and the settings tooltip.
function ns.BiSSourcesActive()
  local names = {}
  if type(rawget(_G, "GearQuest")) == "table" then names[#names + 1] = "GearQuest Forever" end
  return names
end
