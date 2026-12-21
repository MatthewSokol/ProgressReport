-- Progress Report: namespace, saved data, chat output, chat logging, events and the slash command.
local ADDON, ns = ...

-- LagLensReports.lua replaces these. They stay here, in a file older builds already listed, so a /reload
-- after an update (the game keeps the old .toc file list until it restarts) never calls a missing helper.
ns.LagCount = ns.LagCount or function() end
ns.LagMark = ns.LagMark or function() end
ProgressReport = ns
ns.ADDON = ADDON
ns.ICON = "Interface\\AddOns\\ProgressReport\\Icon"

BINDING_HEADER_PROGRESSREPORT = "Progress Report"
BINDING_NAME_PROGRESSREPORT_TOGGLE = "Toggle Progress Report"
BINDING_NAME_PROGRESSREPORT_SNAPSHOT = "Take a snapshot (landmark moment)"

-- Settings the player can change; only these keys get defaults. chatLog is left out on purpose: only a
-- choice the player made is saved, so logging stays off until they pick a level (wow-mod-dev ui.md §5).
local DEFAULTS = {
  popup = "weekly",    -- never | weekly | biweekly | monthly | both
  weekStart = "mon",   -- mon | sun | reset | rolling (months are always calendar months)
  announce = true,     -- a chat line (only you see it) when a milestone happens
  autoSnap = "major",  -- off | major | all: record a snapshot when a milestone happens
  shots = "manual",    -- never | manual | all: take a screenshot with a snapshot
}
ns.DEFAULTS = DEFAULTS

local function Print(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  DEFAULT_CHAT_FRAME:AddMessage("|T" .. ns.ICON .. ":0|t |cff66ccffProgress Report|r: " .. msg)
end
ns.Print = Print

-- The demo guard. While the tour runs (ns.demo, Demo.lua), every action that reaches other players or
-- the disk starts here and is refused: chat messages and screenshots.
function ns.DemoBlocked(what)
  if not ns.demo then return false end
  Print("during the demo tour %s. Type /progress demo off to end it.", what)
  return true
end

-- The DEMO marker: one label per window, shown only while the tour runs (screenshot mode hides it).
ns.demoMarks = {}
function ns.DemoMark(parent, point, x, y)
  local m = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  m:SetPoint(point, x, y)
  m:SetText("|cffff3333DEMO|r")
  ns.demoMarks[#ns.demoMarks + 1] = m
  m:SetShown(ns.demo ~= nil and not ns.demoShots)
  return m
end

function ns.ShowDemoMarks()
  for _, m in ipairs(ns.demoMarks) do m:SetShown(ns.demo ~= nil and not ns.demoShots) end
end

-- Chat logging: off, basic or verbose. Feature output, warnings and replies to commands always use Print;
-- Log("basic") is for routine lines, Log("verbose") for debugging detail.
local LOG_LEVELS = { off = 0, basic = 1, verbose = 2 }
ns.LOG_LEVELS = LOG_LEVELS

-- Only a clean release tag (1.2.0 or v1.2.0) is a release; anything else is a dev build.
function ns.IsDevVersion(v)
  return (v or ""):match("^v?%d+%.%d+%.%d+$") == nil
end

function ns.IsDevBuild()
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  return ns.IsDevVersion(get and get(ADDON, "Version"))
end

function ns.ChatLevel()
  local db = ns.db
  return (db and LOG_LEVELS[db.chatLog or ""] and db.chatLog) or "off"
end

function ns.LogText()
  if ns.db and LOG_LEVELS[ns.db.chatLog or ""] then return ns.ChatLevel() end
  return "off (the default)"
end

function ns.SetChatLevel(level)
  ns.db.chatLog = level
end

ns.debugBuffer = {}
function ns.Log(level, msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  local buf = ns.debugBuffer
  buf[#buf + 1] = msg
  if #buf > 200 then table.remove(buf, 1) end
  if LOG_LEVELS[ns.ChatLevel()] >= LOG_LEVELS[level] then
    Print(level == "verbose" and ("|cff888888[debug]|r " .. msg) or msg)
  end
end

-- Events: an event this client doesn't have is skipped (registering it would throw) and listed in
-- ns.skippedEvents, which /progress debug shows.
ns.skippedEvents = {}
function ns.RegisterEvents(frame, events)
  local valid = C_EventUtils and C_EventUtils.IsEventValid
  for _, ev in ipairs(events) do
    if (valid and not valid(ev)) or not pcall(frame.RegisterEvent, frame, ev) then
      ns.skippedEvents[#ns.skippedEvents + 1] = ev
    end
  end
end

-- The current character: "Name-Realm" (UnitName's first value only; some clients add a surname).
function ns.CharKey()
  return (UnitName("player")) .. "-" .. (GetRealmName() or "?")
end

function ns.ClassColor(class)
  local c = RAID_CLASS_COLORS and class and RAID_CLASS_COLORS[class]
  return (c and c.colorStr) and ("|c" .. c.colorStr) or "|cffffffff"
end

-- Money as text: 12g 34s 5c, zero parts left out; signed adds a + to gains.
function ns.MoneyText(copper, signed)
  copper = math.floor(copper or 0)
  local sign = ""
  if copper < 0 then sign, copper = "-", -copper elseif signed and copper > 0 then sign = "+" end
  local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
  local parts = {}
  if g > 0 then parts[#parts + 1] = g .. "g" end
  if s > 0 then parts[#parts + 1] = s .. "s" end
  if c > 0 or #parts == 0 then parts[#parts + 1] = c .. "c" end
  return sign .. table.concat(parts, " ")
end

-- Seconds as "2d 3h", "4h 05m" or "12m".
function ns.DurationText(sec)
  sec = math.floor(sec or 0)
  local d, h, m = math.floor(sec / 86400), math.floor(sec / 3600) % 24, math.floor(sec / 60) % 60
  if d > 0 then return ("%dd %dh"):format(d, h) end
  if h > 0 then return ("%dh %02dm"):format(h, m) end
  return ("%dm"):format(m)
end

-- Slash commands. Other files add words to ns.commands: ns.commands.word = { fn, "help text", order }.
ns.commands = {}
local SETTINGS_WORDS = { settings = true, options = true, config = true }

local function Help()
  Print("commands (/progress, /preport%s):", ns.prAlias and ", /pr" or "")
  print("  /progress - open or close the recap window")
  print("  /progress settings - pop-up, week, snapshot and chat options")
  local words = {}
  for word, c in pairs(ns.commands) do if c[2] then words[#words + 1] = word end end
  table.sort(words, function(a, b) return (ns.commands[a][3] or 50) < (ns.commands[b][3] or 50) end)
  for _, word in ipairs(words) do print("  /progress " .. ns.commands[word][2]) end
  print("  /progress log off||basic||verbose - how much the addon logs to chat (now: " .. ns.LogText() .. ")")
end
ns.Help = Help

local function Slash(msg)
  local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
  cmd = cmd:lower()
  if cmd == "" then
    return ns.Toggle()
  elseif cmd == "help" or cmd == "?" then
    return Help()
  elseif SETTINGS_WORDS[cmd] then
    return ns.OpenSettings()
  elseif cmd == "log" then
    rest = rest:lower()
    if rest == "" then return Print("chat logging: " .. ns.LogText()) end
    if not LOG_LEVELS[rest] then return Print("use /progress log off, basic or verbose.") end
    ns.SetChatLevel(rest)
    return Print("chat logging: " .. rest)
  elseif cmd == "debug" then -- verbose on, or back to the default
    local db = ns.db
    if ns.ChatLevel() ~= "verbose" then
      db.chatLogPrev = db.chatLog
      ns.SetChatLevel("verbose")
    else
      ns.SetChatLevel(db.chatLogPrev) -- back to the player's own choice
      db.chatLogPrev = nil
    end
    Print("chat logging: " .. ns.LogText())
    if #ns.skippedEvents > 0 then Print("events this client lacks: " .. table.concat(ns.skippedEvents, ", ")) end
    return
  elseif ns.commands[cmd] then
    return ns.commands[cmd][1](rest)
  end
  Print("Unknown command: /progress help lists them")
end

SLASH_PROGRESSREPORT1, SLASH_PROGRESSREPORT2 = "/progress", "/preport"
SlashCmdList.PROGRESSREPORT = Slash
ns.Slash = Slash

-- /pr is short and generic, so it's claimed only when no other loaded addon (or Blizzard) has it.
-- Returns the owner's key when taken.
function ns.SlashOwner(cmd)
  cmd = cmd:upper()
  for _, list in ipairs({ SlashCmdList, rawget(_G, "SecureCmdList") or {} }) do
    for key in pairs(list) do
      if key ~= "PROGRESSREPORT" then
        local i = 1
        local s = rawget(_G, "SLASH_" .. key .. i)
        while s do
          if type(s) == "string" and s:upper() == cmd then return key end
          i = i + 1
          s = rawget(_G, "SLASH_" .. key .. i)
        end
      end
    end
  end
end

local function ClaimPr()
  local owner = ns.SlashOwner("/pr")
  if owner then
    ns.Log("basic", "/pr belongs to %s; use /progress or /preport.", owner)
  else
    SLASH_PROGRESSREPORT3 = "/pr"
    ns.prAlias = true
  end
end

-- Startup: files register ns.Init(fn) (saved variables are in) and ns.OnLogin(fn) (the character is known).
local inits, logins = {}, {}
function ns.Init(fn) inits[#inits + 1] = fn end
function ns.OnLogin(fn) logins[#logins + 1] = fn end

local function RunAll(list, what)
  for _, fn in ipairs(list) do
    local ok, err = pcall(fn)
    if not ok then Print("|cffff4040%s error:|r %s", what, tostring(err)) end
  end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self, event, name)
  if event == "ADDON_LOADED" then
    if name ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    ns.freshInstall = ProgressReportDB == nil -- the Welcome popup (WhatsNew.lua)
    ProgressReportDB = ProgressReportDB or {}
    local db = ProgressReportDB
    db.v = db.v or 1
    db.settings = db.settings or {}
    for k, v in pairs(DEFAULTS) do
      if db.settings[k] == nil then db.settings[k] = v end
    end
    db.chars = db.chars or {}
    if db.v < 2 then
      -- Up to 1.0.0 the balance was saved at logout, when Forever's GetMoney() returns 0: drop those zeros.
      for _, c in pairs(db.chars) do
        if c.money == 0 and (c.peak or 0) > 0 then
          c.money = nil
          for _, d in pairs(c.daily or {}) do
            if d.m0 == 0 then d.m0 = nil end
            if d.m1 == 0 then d.m1 = nil end
          end
        end
      end
      db.v = 2
    end
    db.snaps = db.snaps or {}
    ns.db, ns.cfg = db, db.settings
    RunAll(inits, "startup")
  else
    self:UnregisterEvent("PLAYER_LOGIN")
    ClaimPr()
    RunAll(logins, "login")
    ns.Log("basic", "loaded. /progress opens your recap.")
  end
end)

-- The addon compartment (minimap addon menu) on clients that have it.
function ProgressReport_OnCompartmentClick() ns.Toggle() end
