-- Gear wins: a legendary counts the moment it's looted; an epic counts when it's first equipped and again
-- when it's enchanted; a Bind on Equip epic you loot but don't wear is celebrated (chat line, recap) but
-- only shared if "Share BoE epics" is on. Best-in-slot drops come from BiS addons the player has installed
-- (BiS.lua). Each item counts once per character.
local _, ns = ...

local EPIC, LEGENDARY = 4, 5
local BIND_ON_EQUIP = 2
local SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 } -- not shirt (4) or tabard (19)

local function Secret(v)
  return issecretvalue and issecretvalue(v)
end

local function GetInfo(item)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  return f(item)
end

-- name, link, quality, equipLoc, texture, bindType; nil until the client has the item cached.
local function Info(item)
  local name, link, quality, _, _, _, _, _, equipLoc, texture, _, _, _, bindType = GetInfo(item)
  if not name then return nil end
  return { name = name, link = link, quality = quality, equipLoc = equipLoc, icon = texture, bind = bindType }
end

-- Item ID and enchant ID from an item link ("item:19019:1900:...").
local function Parse(link)
  if type(link) ~= "string" then return nil end
  local id, enchant = link:match("item:(%d+):?(%d*)")
  return tonumber(id), tonumber(enchant) or 0
end
ns.ParseItemLink = Parse

-- Kinds of gear win, for Summary.lua: what they score in the top wins and whether they're shared.
ns.GEAR_KINDS = { legendary = 98, bis = 92, epic = 70, boe = 40, enchant = 35 }

-- BoE epics stay private unless the player turned sharing them on.
function ns.CanShare(kind)
  return kind ~= "boe" or ns.cfg.shareBoE == true
end

-- An item this character just got (looted, given by a quest, created). Waits for item info if needed.
local function OnItem(link, tries)
  local id = Parse(link)
  if not id then return end
  local it = Info(link)
  if not it then
    tries = (tries or 0) + 1
    if tries <= 5 then C_Timer.After(1, function() OnItem(link, tries) end) end
    return
  end
  if it.quality == LEGENDARY then
    ns.Milestone("leg:" .. id, ("Looted a legendary: %s"):format(it.link or it.name), it.icon, true, "legendary")
  elseif it.quality == EPIC and it.bind == BIND_ON_EQUIP and it.equipLoc ~= "" then
    ns.Milestone("boe:" .. id, ("Looted a BoE epic: %s"):format(it.link or it.name), it.icon, false, "boe")
  end
  local tier = ns.BiSTier and ns.BiSTier(id)
  if tier then
    local label = tier:sub(1, 1):upper() .. tier:sub(2)
    ns.Milestone("bis:" .. id, ("%s BiS: %s"):format(label, it.link or it.name), it.icon, true, "bis")
  end
end
ns.OnGearItem = OnItem

-- "You receive loot: %s." and its siblings, as patterns that capture the item link.
local selfPatterns
local function SelfPatterns()
  if selfPatterns then return selfPatterns end
  selfPatterns = {}
  for _, key in ipairs({ "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF",
    "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF", "LOOT_ITEM_CREATED_SELF_MULTIPLE" }) do
    local s = rawget(_G, key)
    if type(s) == "string" then
      s = s:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"):gsub("%%s", "(.+)", 1):gsub("%%d", "%%d+")
      selfPatterns[#selfPatterns + 1] = "^" .. s
    end
  end
  return selfPatterns
end

local function OnLootMsg(msg)
  if type(msg) ~= "string" or Secret(msg) then return end
  for _, p in ipairs(SelfPatterns()) do
    local what = msg:match(p)
    if what then
      local link = what:match("|Hitem:.-|h.-|h")
      if link then OnItem(link) end
      return
    end
  end
end

-- What's equipped: an epic worn for the first time, or a worn epic that just got its enchant.
local function ScanEquipped()
  local c = ns.char
  if not c then return end
  local baseline = not c.gearSeen -- the first scan of a character: what it already wears isn't news
  for _, slot in ipairs(SLOTS) do
    local link = GetInventoryItemLink("player", slot)
    local id, enchant = Parse(link)
    local it = id and Info(link)
    if it and it.quality == EPIC then
      local wore, enchanted = "epic:" .. id, "ench:" .. id
      if baseline then
        c.ms[wore] = c.ms[wore] or 0
        if enchant > 0 then c.ms[enchanted] = c.ms[enchanted] or 0 end
      elseif not c.ms[wore] then
        if enchant > 0 then
          c.ms[enchanted] = time() -- one win, not two, for an epic that was enchanted before it was worn
          ns.Milestone(wore, ("Equipped an enchanted epic: %s"):format(it.link or it.name), it.icon, true, "epic")
        else
          ns.Milestone(wore, ("Equipped an epic: %s"):format(it.link or it.name), it.icon, true, "epic")
        end
      elseif enchant > 0 then
        ns.Milestone(enchanted, ("Enchanted an epic: %s"):format(it.link or it.name), it.icon, false, "enchant")
      end
    end
  end
  c.gearSeen = true
end
ns.ScanEquipped = ScanEquipped

local scanQueued
local function QueueScan()
  if scanQueued then return end
  scanQueued = true
  C_Timer.After(0.5, function()
    scanQueued = false
    ScanEquipped()
  end)
end

local H = {
  CHAT_MSG_LOOT = OnLootMsg,
  PLAYER_EQUIPMENT_CHANGED = QueueScan,
  UNIT_INVENTORY_CHANGED = function(unit) if unit == "player" then QueueScan() end end,
}

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, ...)
  if ns.char and H[event] then H[event](...) end
end)

ns.OnLogin(function()
  ns.RegisterEvents(events, { "CHAT_MSG_LOOT", "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED" })
  C_Timer.After(3, ScanEquipped) -- item info for worn gear is usually cached by then
end)
