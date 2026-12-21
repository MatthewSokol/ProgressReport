-- Records what each character does: levels and XP, gold, profession skill-ups, quests, deaths, time
-- played, boss kills and first clears, reputation, and the milestones among them. Kept per character in
-- ProgressReportDB.chars["Name-Realm"]; Summary.lua adds it up for a period.
local _, ns = ...
local ICONS = ns.ICONS
local LOG_MAX = 5000

local GOLD_STEPS = { 10, 100, 1000, 5000, 10000 }
local SKILL_STEPS = { 75, 150, 225, 300 }

local function Secret(v)
  return issecretvalue and issecretvalue(v)
end

local function NewChar()
  return { daily = {}, log = {}, skills = {}, ms = {}, firsts = { clears = {}, bosses = {} } }
end

-- A day's totals: m0/m1 (gold at the day's first and last sight), xp, q (quests), d (deaths), p (seconds).
local function Day(c, t)
  local k = ns.DayKey(t or time())
  local d = c.daily[k]
  if not d then
    d = {}
    c.daily[k] = d
  end
  return d
end
ns.Day = Day

local function Bump(field, n)
  local d = Day(ns.myChar)
  d[field] = (d[field] or 0) + (n or 1)
end

-- The event log: { t, k = "lvl"|"skill"|"boss"|"clear"|"ms"|"snap", ... }, oldest first.
function ns.AddLog(c, e)
  ns.LagCount("logentry")
  e.t = e.t or time()
  local log = c.log
  log[#log + 1] = e
  if #log > LOG_MAX then table.remove(log, 1) end
  if ns.OnChange then ns.OnChange() end
  return e
end
local AddLog = ns.AddLog

-- A milestone happens once per character (id): it's logged, announced, and may record a snapshot.
-- kind: level, cap, clear, raid, skill, learn, gold, rep, attune (AttuneLink.lua).
function ns.Milestone(id, text, icon, major, kind)
  local c = ns.myChar
  if not c or c.ms[id] then return end
  c.ms[id] = time()
  AddLog(c, { k = "ms", text = text, icon = icon, major = major or nil, kind = kind })
  if ns.cfg.announce then
    ns.Print("|T%s:0|t %s%s|r  |cff888888/progress share|r", icon, major and "|cffffd100" or "|cffffffff", text)
  end
  local auto = ns.cfg.autoSnap
  if auto == "all" or (auto == "major" and major) then
    -- automatic snapshots pause while the demo tour runs: they'd land in its made-up data
    C_Timer.After(2, function() if not ns.demo then ns.TakeSnapshot(text, true) end end)
  end
end

local function OnLevel(level)
  local c = ns.myChar
  level = tonumber(level) or UnitLevel("player")
  c.level = level
  AddLog(c, { k = "lvl", v = level })
  local cap = GetMaxPlayerLevel and GetMaxPlayerLevel()
  if cap and level >= cap then
    ns.Milestone("lvlcap" .. level, ("Reached level %d, the level cap!"):format(level), ICONS.max, true, "cap")
  elseif level % 10 == 0 then
    ns.Milestone("lvl" .. level, ("Reached level %d"):format(level), ICONS.level, level >= 40, "level")
  end
end

-- XP only goes down at a level-up, so a drop means the bar wrapped.
local lastXP, lastMax
local function OnXP()
  local xp, maxXP = UnitXP("player"), UnitXPMax("player")
  if type(xp) ~= "number" or Secret(xp) then return end
  if lastXP then
    local gained = (xp >= lastXP) and (xp - lastXP) or ((lastMax or lastXP) - lastXP + xp)
    if gained > 0 then Bump("xp", gained) end
  end
  lastXP, lastMax = xp, maxXP
end

local function OnMoney()
  local c = ns.myChar
  local m = GetMoney()
  local d = Day(c)
  if d.m0 == nil then d.m0 = c.money or m end
  d.m1 = m
  c.money = m
  if m > (c.peak or 0) then
    c.peak = m
    for _, g in ipairs(GOLD_STEPS) do
      if m >= g * 10000 then
        ns.Milestone("gold" .. g, ("Holding %dg for the first time"):format(g), ICONS.gold, g >= 1000, "gold")
      end
    end
  end
end

-- Professions and their ranks: { [name] = rank }, and whether the client gave any.
local function ReadSkills()
  local t, found = {}, false
  if GetProfessions and GetProfessionInfo then
    local p = { GetProfessions() }
    for i = 1, 6 do
      if p[i] then
        local name, _, rank = GetProfessionInfo(p[i])
        if name and rank then t[name], found = rank, true end
      end
    end
  end
  if not found and GetNumSkillLines and GetSkillLineInfo then
    local wanted = { Professions = true, ["Secondary Skills"] = true }
    wanted[rawget(_G, "TRADE_SKILLS") or "Professions"] = true
    wanted[rawget(_G, "SECONDARY_SKILLS") or "Secondary Skills"] = true
    local inProf = false
    for i = 1, GetNumSkillLines() do
      local name, isHeader, _, rank = GetSkillLineInfo(i)
      if isHeader then
        inProf = wanted[name] or false
      elseif inProf and name and rank then
        t[name], found = rank, true
      end
    end
  end
  return t, found
end

-- Today's entry for a skill, so a day of grinding is one line: "Tailoring 105 to 150".
local function TodaySkillEntry(c, name)
  local today, log = ns.DayKey(time()), c.log
  for i = #log, math.max(1, #log - 80), -1 do
    local e = log[i]
    if ns.DayKey(e.t) ~= today then return nil end
    if e.k == "skill" and e.n == name then return e end
  end
end

local scanned = false -- the first read of a session only sets the baseline for newly learned professions
local function ScanSkills()
  ns.LagCount("skillscan")
  local c = ns.myChar
  local now, found = ReadSkills()
  if not found then return end
  local baseline = next(c.skills) == nil
  for name, rank in pairs(now) do
    local old = c.skills[name]
    if baseline then
      for _, step in ipairs(SKILL_STEPS) do
        if rank >= step then c.ms["skill:" .. name .. step] = 0 end
      end
    elseif old == nil then
      if scanned then
        AddLog(c, { k = "skill", n = name, a = 0, v = rank })
        ns.Milestone("learn:" .. name, ("Learned %s"):format(name), ICONS.skill, false, "learn")
      end
    elseif rank > old then
      local e = TodaySkillEntry(c, name)
      if e then
        e.v = rank
        if ns.OnChange then ns.OnChange() end
      else
        AddLog(c, { k = "skill", n = name, a = old, v = rank })
      end
      for _, step in ipairs(SKILL_STEPS) do
        if old < step and rank >= step then
          ns.Milestone("skill:" .. name .. step, ("%s reached %d"):format(name, step), ICONS.skill, step >= 300, "skill")
        end
      end
    end
    c.skills[name] = rank
  end
  scanned = true
end
ns.ScanSkills = ScanSkills

local scanQueued
local function QueueScan()
  if scanQueued then return end
  scanQueued = true
  C_Timer.After(0.5, function()
    scanQueued = false
    ScanSkills()
  end)
end

-- A boss died. Sources: ENCOUNTER_END, BOSS_KILL, or a listed boss this character saw alive dying as
-- its target. The same boss within 10 minutes counts once.
local recent, seenAlive = {}, {}
function ns.BossKill(name, source)
  if type(name) ~= "string" or name == "" or Secret(name) then return end
  local now = GetTime()
  if recent[name] and now - recent[name] < 600 then return end
  recent[name] = now
  seenAlive[name] = nil -- looting the corpse later doesn't count it again
  local c = ns.myChar
  local instName, instType = GetInstanceInfo()
  local last, world = ns.LAST_BOSSES[name], ns.WORLD_BOSSES[name]
  local raid = (instType == "raid") or (last and last[2] == "raid") or world or false
  local inst = (last and last[1]) or (world and "World boss") or instName or "?"
  local firstKill = not c.firsts.bosses[name]
  if firstKill then c.firsts.bosses[name] = time() end
  AddLog(c, { k = "boss", n = name, i = inst, r = raid or nil, f = firstKill or nil })
  if last then
    local firstClear = not c.firsts.clears[inst]
    if firstClear then c.firsts.clears[inst] = time() end
    AddLog(c, { k = "clear", n = name, i = inst, r = raid or nil, f = firstClear or nil })
    if firstClear then
      ns.Milestone("clear:" .. inst, ("First clear: %s"):format(inst), raid and ICONS.raid or ICONS.clear, true, "clear")
    end
  elseif raid and firstKill then
    ns.Milestone("boss:" .. name, ("First kill: %s (%s)"):format(name, inst), ICONS.raid, true, "raid")
  end
  ns.Log("basic", "%s down (%s, from %s).", name, inst, source or "?")
end

local function CheckTarget()
  ns.LagCount("targetcheck")
  if not UnitExists("target") or UnitIsPlayer("target") then return end
  local name = UnitName("target")
  if type(name) ~= "string" or Secret(name) then return end
  if not (ns.LAST_BOSSES[name] or ns.WORLD_BOSSES[name]) then return end
  if UnitIsDead("target") then
    -- only a boss seen alive recently: targeting an old corpse doesn't count
    if seenAlive[name] and GetTime() - seenAlive[name] < 1800 then ns.BossKill(name, "target") end
  else
    seenAlive[name] = GetTime()
  end
end

-- "You are now Exalted with Stormwind." Honored, Revered and Exalted are milestones.
local repPattern
local function OnFaction(msg)
  if type(msg) ~= "string" or Secret(msg) then return end
  if not repPattern then
    local s = rawget(_G, "FACTION_STANDING_CHANGED") or "You are now %s with %s."
    s = s:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
    s = s:gsub("%%%d%%%$s", "(.+)"):gsub("%%s", "(.+)") -- "%1$s" was escaped to "%1%$s" above
    repPattern = "^" .. s .. "$"
  end
  local standing, faction = msg:match(repPattern)
  if not standing then return end
  local labels = {
    rawget(_G, "FACTION_STANDING_LABEL6") or "Honored",
    rawget(_G, "FACTION_STANDING_LABEL7") or "Revered",
    rawget(_G, "FACTION_STANDING_LABEL8") or "Exalted",
  }
  for i, label in ipairs(labels) do
    if standing == label then
      ns.Milestone("rep:" .. faction .. ":" .. label, ("%s with %s"):format(label, faction), ICONS.rep, i == 3, "rep")
    end
  end
end

local lastTick
local function TickPlayed()
  local now = GetTime()
  if lastTick and ns.myChar then
    local dt = now - lastTick
    if dt > 0 and dt < 900 then Bump("p", dt) end
  end
  lastTick = now
end

-- A character Progress Report hasn't seen before: what it already has isn't news.
local function Baseline(c)
  local level = UnitLevel("player") or 1
  for l = 10, level, 10 do c.ms["lvl" .. l] = 0 end
  local cap = GetMaxPlayerLevel and GetMaxPlayerLevel()
  if cap and level >= cap then c.ms["lvlcap" .. level] = 0 end
  local m = GetMoney()
  c.peak = m
  for _, g in ipairs(GOLD_STEPS) do
    if m >= g * 10000 then c.ms["gold" .. g] = 0 end
  end
end

local function Refresh(c)
  c.name = (UnitName("player"))
  c.realm = GetRealmName()
  c.faction = UnitFactionGroup("player")
  local _, class = UnitClass("player")
  c.class = class
  c.level = UnitLevel("player")
  c.seen = time()
  c.since = c.since or time()
end

local H = {}
H.PLAYER_LEVEL_UP = function(level) OnLevel(level) end
H.PLAYER_XP_UPDATE = function(unit) if unit == nil or unit == "player" then OnXP() end end
H.PLAYER_MONEY = OnMoney
H.SKILL_LINES_CHANGED = QueueScan
H.CHAT_MSG_SKILL = QueueScan
H.QUEST_TURNED_IN = function() Bump("q") end
H.PLAYER_DEAD = function() Bump("d") end
H.CHAT_MSG_COMBAT_FACTION_CHANGE = OnFaction
H.ENCOUNTER_END = function(_, name, _, _, success)
  if success == 1 or success == true then ns.BossKill(name, "encounter") end
end
H.BOSS_KILL = function(_, name) ns.BossKill(name, "boss kill") end
H.UNIT_HEALTH = function(unit) if unit == "target" then CheckTarget() end end
H.PLAYER_TARGET_CHANGED = CheckTarget
H.LOOT_OPENED = CheckTarget
H.TIME_PLAYED_MSG = function(total) if type(total) == "number" and not Secret(total) then ns.myChar.played = total end end
-- No OnMoney() here: GetMoney() returns 0 during logout on Forever. PLAYER_MONEY already saved the balance.
H.PLAYER_LOGOUT = function()
  TickPlayed()
  ns.myChar.seen = time()
end
H.PLAYER_ENTERING_WORLD = function(initial, reload)
  if initial or reload then
    C_Timer.After(6, function() if ns.MaybePopup then ns.MaybePopup() end end)
  end
end

local EVENTS = { "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "PLAYER_MONEY", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL",
  "QUEST_TURNED_IN", "PLAYER_DEAD", "CHAT_MSG_COMBAT_FACTION_CHANGE", "ENCOUNTER_END", "BOSS_KILL", "UNIT_HEALTH",
  "PLAYER_TARGET_CHANGED", "LOOT_OPENED", "TIME_PLAYED_MSG", "PLAYER_LOGOUT", "PLAYER_ENTERING_WORLD" }

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, ...)
  if ns.myChar and H[event] then H[event](...) end
end)

ns.OnLogin(function()
  local key = ns.CharKey()
  local c = ns.db.chars[key]
  local fresh = c == nil
  if fresh then
    c = NewChar()
    ns.db.chars[key] = c
  end
  c.daily, c.log, c.skills, c.ms = c.daily or {}, c.log or {}, c.skills or {}, c.ms or {}
  c.firsts = c.firsts or { clears = {}, bosses = {} }
  -- ns.char is the record the windows show (the demo tour swaps it); ns.myChar is where tracking writes.
  ns.char, ns.myChar, ns.charKey = c, c, key
  Refresh(c)
  if fresh then Baseline(c) end
  OnMoney()
  OnXP()
  ScanSkills()
  TickPlayed()
  if C_Timer.NewTicker then C_Timer.NewTicker(60, TickPlayed) end
  ns.RegisterEvents(events, EVENTS)
end)
