-- Attune (a separate addon) tracks raid attunements and dungeon quest chains. When it finishes one it
-- marks Attune_DB.toons[<character>].attuned[<id>] = 100 and offers to tell the guild. Each of those is
-- a milestone here: "Attuned: Molten Core". Read only: nothing in Attune_DB is ever changed. Without
-- Attune loaded this file does nothing.
local _, ns = ...

local function AttuneToon()
  local db = rawget(_G, "Attune_DB")
  if type(db) ~= "table" or type(db.toons) ~= "table" then return nil end
  -- Attune keys a character by name on Forever ("Name" or "Name Extra"), and by Name-Realm elsewhere.
  local name, extra = UnitName("player")
  if not name then return nil end
  local norm = rawget(_G, "GetNormalizedRealmName")
  local realm = (norm and norm()) or GetRealmName()
  local keys = { name, extra and extra ~= "" and (name .. " " .. extra) or nil, name .. "-" .. (realm or ""),
    name .. "-" .. (GetRealmName() or "") }
  for _, k in pairs(keys) do
    local t = db.toons[k]
    if type(t) == "table" and type(t.attuned) == "table" then return t end
  end
end

local function AttuneInfo(id)
  local data = rawget(_G, "Attune_Data")
  local a = type(data) == "table" and type(data.attuneById) == "table" and data.attuneById[id]
  if type(a) ~= "table" or type(a.NAME) ~= "string" or a.NAME == "" then return nil end
  return a
end

-- The first look at a character records the attunements it already has, quietly: they aren't news.
function ns.ScanAttune()
  ns.LagCount("attunescan")
  local c = ns.myChar
  local toon = c and AttuneToon()
  if not toon then return end
  local first = not c.attuneSeen
  for id, pct in pairs(toon.attuned) do
    local msId = "attune:" .. tostring(id)
    if tonumber(pct) and tonumber(pct) >= 100 and not c.ms[msId] then
      local a = AttuneInfo(id)
      if first then
        c.ms[msId] = 0
      elseif a then
        local raid = (tonumber(a.GROUPSIZE) or 0) > 5
        ns.Milestone(msId, ("Attuned: %s"):format(a.NAME), a.ICON or ns.ICONS.attune, raid, "attune")
      end
    end
  end
  c.attuneSeen = true
end

ns.OnLogin(function()
  -- Attune finishes its own login scan first, quietly; ours waits for it, then checks every 15 seconds
  -- (a short table walk) so a finish shows up shortly after the quest that completed it.
  C_Timer.After(12, function()
    ns.ScanAttune()
    if C_Timer.NewTicker and AttuneToon() then C_Timer.NewTicker(15, ns.ScanAttune) end
  end)
end)
