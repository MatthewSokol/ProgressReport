-- Minimal WoW Forever (16001) API stubs: enough to load Progress Report, log in, fire the events it
-- tracks and drive its windows. Smoke scripts set STUB_* values and saved variables, then call LOGIN().

-- Only events that exist on Forever: registering an unknown event throws in game, so the stub does too.
KNOWN_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true, PLAYER_ENTERING_WORLD = true, PLAYER_LOGOUT = true,
  PLAYER_LEVEL_UP = true, PLAYER_XP_UPDATE = true, PLAYER_MONEY = true, SKILL_LINES_CHANGED = true,
  CHAT_MSG_SKILL = true, QUEST_TURNED_IN = true, PLAYER_DEAD = true, CHAT_MSG_COMBAT_FACTION_CHANGE = true,
  ENCOUNTER_END = true, BOSS_KILL = true, UNIT_HEALTH = true, PLAYER_TARGET_CHANGED = true, LOOT_OPENED = true,
  TIME_PLAYED_MSG = true, CHAT_MSG_LOOT = true, PLAYER_EQUIPMENT_CHANGED = true, UNIT_INVENTORY_CHANGED = true }
C_EventUtils = { IsEventValid = function(e) return KNOWN_EVENTS[e] == true end }

local frames = {}
local function stub(name)
  local o = { __name = name }
  return setmetatable(o, { __index = function(t, k)
    return function(self, ...)
      local a = { ... }
      if k == "CreateTexture" or k == "CreateFontString" or k == "CreateAnimationGroup" then
        return stub(name .. "." .. k)
      end
      if k == "GetStringWidth" or k == "GetWidth" or k == "GetHeight" then return 40 end
      if k == "GetText" then return rawget(t, "__text") or "" end
      if k == "SetText" then rawset(t, "__text", a[1]); return end
      if k == "IsShown" or k == "IsVisible" then return rawget(t, "__shown") or false end
      if k == "Show" then
        local was = rawget(t, "__shown"); rawset(t, "__shown", true)
        local fn = rawget(t, "__s_OnShow"); if fn and not was then fn(t) end
        return
      end
      if k == "Hide" then rawset(t, "__shown", false); return end
      if k == "SetScript" or k == "HookScript" then rawset(t, "__s_" .. a[1], a[2]); return end
      if k == "GetScript" then return rawget(t, "__s_" .. a[1]) end
      if k == "RegisterEvent" then
        if not KNOWN_EVENTS[a[1]] then error("Frame:RegisterEvent(): Attempt to register unknown event \"" .. tostring(a[1]) .. "\"", 2) end
        local ev = rawget(t, "__ev") or {}; ev[a[1]] = true; rawset(t, "__ev", ev); return
      end
      if k == "UnregisterEvent" then local ev = rawget(t, "__ev"); if ev then ev[a[1]] = nil end return end
      if k == "SetChecked" then rawset(t, "__checked", a[1] and true or false); return end
      if k == "GetChecked" then return rawget(t, "__checked") or false end
      if k == "Click" then local fn = rawget(t, "__s_OnClick"); if fn then fn(t, a[1] or "LeftButton") end return end
      return nil
    end
  end })
end
STUB_FRAME = stub

function CreateFrame(kind, name, parent, template)
  local f = stub(name or kind)
  frames[#frames + 1] = f
  if name then _G[name] = f end
  if template == "UICheckButtonTemplate" then rawset(f, "Text", stub((name or kind) .. ".Text")) end
  if template == "BasicFrameTemplateWithInset" then rawset(f, "TitleText", stub((name or kind) .. ".TitleText")) end
  if kind == "ScrollingMessageFrame" then
    rawset(f, "__lines", {})
    rawset(f, "AddMessage", function(self, msg) table.insert(rawget(self, "__lines"), msg) end)
    rawset(f, "Clear", function(self) rawset(self, "__lines", {}) end)
  end
  return f
end

-- All lines a scrolling pane holds, joined.
function PANE_TEXT(pane) return table.concat(rawget(pane, "__lines") or {}, "\n") end

function FIRE(event, ...)
  for _, f in ipairs(frames) do
    local ev, fn = rawget(f, "__ev"), rawget(f, "__s_OnEvent")
    if ev and ev[event] and fn then
      local ok, err = xpcall(fn, debug.traceback, f, event, ...)
      if not ok then print("ERROR in " .. event .. ": " .. err) end
    end
  end
end

function CALL(label, fn, ...)
  if type(fn) ~= "function" then return print("ERROR " .. label .. ": not a function") end
  local ok, err = xpcall(fn, debug.traceback, ...)
  if not ok then print("ERROR " .. label .. ": " .. err) end
end
function EXPECT(label, cond, detail)
  print((cond and "ok    " or "FAIL  ") .. label .. ((not cond and detail ~= nil) and (": " .. tostring(detail)) or ""))
end

-- Clock: time() is STUB_TIME (a Thursday, noon), which scripts move; date() is the real formatter.
STUB_TIME = os.time({ year = 2026, month = 12, day = 3, hour = 12, min = 0, sec = 0 })
time = function(t) if t then return os.time(t) end return STUB_TIME end
date = os.date
STUB_NOW = 1000
GetTime = function() return STUB_NOW end
STUB_RESET_IN = nil -- seconds to the weekly reset, when a script sets it
C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return STUB_RESET_IN end }

-- C_Timer: short timers queue up and RUN_TIMERS() drains them; tickers wait for TICK().
local timers, tickers = {}, {}
C_Timer = {
  After = function(d, fn) timers[#timers + 1] = fn end,
  NewTicker = function(d, fn) local t = { fn = fn, Cancel = function(self) self.cancelled = true end }
    tickers[#tickers + 1] = t; return t end,
}
function RUN_TIMERS()
  local n = 0
  while #timers > 0 and n < 1000 do
    local fn = table.remove(timers, 1); n = n + 1
    STUB_NOW = STUB_NOW + 1
    local ok, err = xpcall(fn, debug.traceback)
    if not ok then print("ERROR in timer: " .. err) end
  end
end
function TICK(seconds)
  STUB_NOW = STUB_NOW + (seconds or 60)
  for _, t in ipairs(tickers) do if not t.cancelled then t.fn(t) end end
end

-- The player.
STUB_PLAYER, STUB_REALM, STUB_FACTION, STUB_CLASS = "Aldren", "Testrealm", "Alliance", "MAGE"
STUB_LEVEL, STUB_XP, STUB_XPMAX, STUB_MONEY = 19, 1000, 20000, 1000000
STUB_TARGET = nil -- { name = "...", dead = false, player = false }
UnitName = function(unit)
  if unit == "player" then return STUB_PLAYER end
  if unit == "target" then return STUB_TARGET and STUB_TARGET.name end
end
GetUnitName = function(unit) return UnitName(unit) end
UnitExists = function(unit) return unit == "player" or (unit == "target" and STUB_TARGET ~= nil) end
UnitIsPlayer = function(unit) return unit == "player" or (unit == "target" and STUB_TARGET and STUB_TARGET.player) or false end
UnitIsDead = function(unit) return unit == "target" and STUB_TARGET and STUB_TARGET.dead or false end
UnitLevel = function() return STUB_LEVEL end
UnitXP = function() return STUB_XP end
UnitXPMax = function() return STUB_XPMAX end
UnitClass = function() return "Mage", STUB_CLASS end
UnitRace = function() return "Human", "Human" end
UnitFactionGroup = function() return STUB_FACTION end
GetRealmName = function() return STUB_REALM end
GetMaxPlayerLevel = function() return 60 end
GetMoney = function() return STUB_MONEY end
GetRealZoneText = function() return "Duskwood" end
GetSubZoneText = function() return "Darkshire" end

-- Professions: STUB_PROFS = { { "Tailoring", 145 }, ... }
STUB_PROFS = { { "Tailoring", 145 }, { "Enchanting", 140 } }
GetProfessions = function() return (STUB_PROFS[1] and 1 or nil), (STUB_PROFS[2] and 2 or nil) end
GetProfessionInfo = function(i) local p = STUB_PROFS[i]; return p[1], "icon", p[2], 300 end

-- Instances
STUB_INSTANCE = { "Elwynn Forest", "none" }
GetInstanceInfo = function() return STUB_INSTANCE[1], STUB_INSTANCE[2] end

-- Gear: links for a few slots, all item level 30.
STUB_GEAR = { [1] = "|cff1eff00|Hitem:1001::::::::20:::::::|h[Testing Hood]|h|r", [5] = "|cff1eff00|Hitem:1002::::::::20:::::::|h[Testing Robe]|h|r",
  [16] = "|cff0070dd|Hitem:1003::::::::20:::::::|h[Testing Staff]|h|r" }
GetInventoryItemLink = function(_, slot) return STUB_GEAR[slot] end
C_Item = { GetDetailedItemLevelInfo = function() return 30 end }
-- Item info for gear tests: STUB_ITEMS[id] = { name, quality, equipLoc, bind }; other items aren't cached.
STUB_ITEMS = {}
GetItemInfo = function(item)
  local id = tonumber(type(item) == "string" and item:match("item:(%d+)") or item)
  local it = id and STUB_ITEMS[id]
  if not it then return nil end
  local link = ("|cffa335ee|Hitem:%d::::::::60:::::::|h[%s]|h|r"):format(id, it[1])
  return it[1], link, it[2], 60, 60, "Armor", "Plate", 1, it[3], 135000 + id, 100, 4, 4, it[4]
end
function ITEM_LINK(id, enchant)
  local name = STUB_ITEMS[id] and STUB_ITEMS[id][1] or "?"
  return ("|cffa335ee|Hitem:%d:%s:::::::60:::::::|h[%s]|h|r"):format(id, enchant or "", name)
end
LOOT_ITEM_SELF = "You receive loot: %s."
LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %sx%d."
LOOT_ITEM_PUSHED_SELF = "You receive item: %s."
LOOT_ITEM_CREATED_SELF = "You create: %s."
STUB_SHOTS = 0
Screenshot = function() STUB_SHOTS = STUB_SHOTS + 1 end

-- Groups and chat: everything sent is kept in STUB_SENT.
STUB_GUILD, STUB_GROUP, STUB_RAID = true, false, false
IsInGuild = function() return STUB_GUILD end
IsInGroup = function() return STUB_GROUP end
IsInRaid = function() return STUB_RAID end
STUB_SENT = {}
SendChatMessage = function(msg, chan, _, target) STUB_SENT[#STUB_SENT + 1] = { msg = msg, chan = chan, target = target } end
C_ChatInfo = {}

-- StaticPopup: Show records which one and returns a popup with an edit box.
StaticPopupDialogs = {}
STUB_POPUP = nil
StaticPopup_Show = function(which, _, _, data)
  local p = stub("StaticPopup1")
  rawset(p, "editBox", stub("StaticPopup1EditBox"))
  rawset(p, "data", data)
  STUB_POPUP = { which = which, popup = p, data = data }
  local d = StaticPopupDialogs[which]
  if d and d.OnShow then d.OnShow(p, data) end
  return p
end

-- MenuUtil: CreateContextMenu builds the menu into STUB_MENU = { { text, fn, children = {...} } }.
local function menuNode(list)
  return {
    CreateTitle = function(_, text) list[#list + 1] = { title = text } end,
    CreateDivider = function() end,
    CreateButton = function(_, text, fn)
      local item = { text = text, fn = fn, children = {} }
      list[#list + 1] = item
      local node = menuNode(item.children)
      return node
    end,
  }
end
MenuUtil = { CreateContextMenu = function(owner, gen) STUB_MENU = {}; gen(owner, menuNode(STUB_MENU)) end }
function MENU_FIND(list, text)
  for _, item in ipairs(list or STUB_MENU or {}) do if item.text == text then return item end end
end

-- Settings panel (Dragonflight-style API, which Forever has)
Settings = {
  RegisterCanvasLayoutCategory = function(panel, name)
    STUB_CATEGORY = { panel = panel, name = name, GetID = function() return 42 end }
    return STUB_CATEGORY
  end,
  RegisterAddOnCategory = function() end,
  OpenToCategory = function(id) STUB_OPENED = id end,
}

SlashCmdList = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) LAST_CHAT = msg; print("[chat] " .. msg) end }
GameTooltip = stub("GameTooltip")
GameTooltip_Hide = function() end
UIParent = stub("UIParent")
GameFontHighlightSmall, ChatFontNormal = {}, {}
RAID_CLASS_COLORS = setmetatable({}, { __index = function() return { colorStr = "ff3fc7eb" } end })
SOUNDKIT = setmetatable({}, { __index = function() return 1 end })
PlaySound = function() end
C_AddOns = { GetAddOnMetadata = function(_, key) return key == "Version" and "test" or nil end }
issecretvalue = function() return false end
UISpecialFrames = {}
tinsert, tremove = table.insert, table.remove
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end

-- UIDropDownMenu: Initialize keeps the builder; DROPDOWN(dd) builds it and returns the buttons.
UIDropDownMenu_SetWidth = function() end
UIDropDownMenu_SetText = function(dd, text) rawset(dd, "__ddtext", text) end
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_Initialize = function(dd, fn) rawset(dd, "__init", fn) end
CloseDropDownMenus = function() end
ToggleDropDownMenu = function() end
local ddButtons
UIDropDownMenu_AddButton = function(info) ddButtons[#ddButtons + 1] = info end
function DROPDOWN(dd) ddButtons = {}; rawget(dd, "__init")(dd, 1); return ddButtons end

-- Optional globals the addon checks for on purpose; reading them while they're nil is fine.
local OPTIONAL = { LAST_CHAT = true, ProgressReportDB = true, GetAddOnMetadata = true, InterfaceOptions_AddCategory = true,
  InterfaceOptionsFrame_OpenToCategory = true, STUB_OPENED = true, STUB_CATEGORY = true, SetItemRef = true,
  UIDROPDOWNMENU_MENU_VALUE = true, STUB_MENU = true, STUB_POPUP = true, STUB_TARGET = true, STUB_RESET_IN = true,
  GetNumSkillLines = true, GetSkillLineInfo = true, ProgressReportFrame = true, ProgressReportSnapsFrame = true,
  ProgressReportCopyFrame = true }
setmetatable(_G, { __index = function(_, k)
  if OPTIONAL[k] then return nil end
  print("UNDEFINED global read: " .. tostring(k))
end })

-- Loads the addon's files in .toc order, like the client: each gets (addonName, namespace).
function LOAD_ADDON()
  local ns = {}
  for _, f in ipairs(ADDON_FILES) do
    local chunk, err = load(f.src, "@" .. f.name)
    if not chunk then
      print("COMPILE ERROR " .. err)
    else
      local ok, e = xpcall(chunk, debug.traceback, ADDON_NAME, ns)
      if not ok then print("LOAD ERROR " .. f.name .. ": " .. e) end
    end
  end
end

-- Log in the way the client does it.
function LOGIN()
  LOAD_ADDON()
  FIRE("ADDON_LOADED", ADDON_NAME)
  FIRE("PLAYER_LOGIN")
  FIRE("PLAYER_ENTERING_WORLD", true, false)
  RUN_TIMERS()
end

function SLASH(msg) CALL("/progress " .. msg, SlashCmdList.PROGRESSREPORT, msg); RUN_TIMERS() end
