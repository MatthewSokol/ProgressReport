-- Adds up what was recorded for a period and a scope (this character, realm & faction, whole account),
-- and turns it into the window's columns, the top wins, the timeline, and text to share or copy.
local _, ns = ...

local GOLD, GREY, GREEN, RED = "|cffffd100", "|cff888888", "|cff40ff40", "|cffff6060"

ns.SCOPES = {
  { id = "char", text = "This character" },
  { id = "realm", text = "Realm & faction" },
  { id = "account", text = "Whole account" },
}

function ns.ScopeKeys(scope)
  local me, keys = ns.char, {}
  for key, c in pairs(ns.db.chars) do
    if scope == "account" or key == ns.charKey
      or (scope == "realm" and c.realm == me.realm and c.faction == me.faction) then
      keys[#keys + 1] = key
    end
  end
  table.sort(keys)
  return keys
end

local function Commas(n)
  local s, r = tostring(math.floor(n)), 0
  repeat s, r = s:gsub("^(%d+)(%d%d%d)", "%1,%2") until r == 0
  return s
end
ns.Commas = Commas

-- Net gold over [a, b): the last balance seen in the period minus the last one seen before it (or the
-- period's first balance when there's nothing earlier).
function ns.NetMoney(c, a, b)
  local ka, kb = ns.DayKey(a), ns.DayKey(math.max(a, b - 1))
  local days = {}
  for k, d in pairs(c.daily) do
    if d.m1 and k <= kb then days[#days + 1] = k end
  end
  table.sort(days)
  local before, open, close
  for _, k in ipairs(days) do
    local d = c.daily[k]
    if k < ka then
      before = d.m1
    else
      if open == nil then open = d.m0 or d.m1 end
      close = d.m1
    end
  end
  if close == nil then return 0 end
  return close - (before or open)
end

function ns.Summarize(scope, a, b)
  local s = { scope = scope, chars = 0, active = 0, levels = 0, xp = 0, money = 0, skillups = 0, quests = 0,
    deaths = 0, played = 0, kills = 0, raidKills = 0, levelRows = {}, skills = {}, clears = {}, wins = {} }
  local ka, kb = ns.DayKey(a), ns.DayKey(math.max(a, b - 1))
  for _, key in ipairs(ns.ScopeKeys(scope)) do
    local c = ns.db.chars[key]
    local active = false
    s.chars = s.chars + 1
    for k, d in pairs(c.daily) do
      if k >= ka and k <= kb then
        s.xp = s.xp + (d.xp or 0)
        s.quests = s.quests + (d.q or 0)
        s.deaths = s.deaths + (d.d or 0)
        s.played = s.played + (d.p or 0)
        if (d.p or 0) >= 60 or (d.xp or 0) > 0 or (d.q or 0) > 0 then active = true end
      end
    end
    local net = ns.NetMoney(c, a, b)
    s.money = s.money + net
    if net ~= 0 then active = true end
    local lvFrom, lvTo
    for _, e in ipairs(c.log) do
      if e.t >= a and e.t < b then
        active = true
        if e.k == "lvl" then
          s.levels = s.levels + 1
          lvFrom, lvTo = lvFrom or (e.v - 1), e.v
        elseif e.k == "skill" then
          local gain = e.v - (e.a or e.v)
          s.skillups = s.skillups + gain
          local sk = s.skills[e.n]
          if not sk then
            sk = { name = e.n, gain = 0, top = 0 }
            s.skills[e.n] = sk
          end
          sk.gain = sk.gain + gain
          if e.v > sk.top then sk.top = e.v end
        elseif e.k == "boss" then
          s.kills = s.kills + 1
          if e.r then s.raidKills = s.raidKills + 1 end
        elseif e.k == "clear" then
          local cl = s.clears[e.i]
          if not cl then
            cl = { inst = e.i, raid = e.r, count = 0, first = {} }
            s.clears[e.i] = cl
          end
          cl.count = cl.count + 1
          if e.f then cl.first[#cl.first + 1] = c.name end
        elseif e.k == "ms" then
          s.wins[#s.wins + 1] = { t = e.t, text = e.text, icon = e.icon, major = e.major, kind = e.kind,
            who = c.name, class = c.class, key = key }
        end
      end
    end
    if lvTo then s.levelRows[#s.levelRows + 1] = { who = c.name, class = c.class, from = lvFrom, to = lvTo } end
    if active then s.active = s.active + 1 end
  end
  table.sort(s.wins, function(x, y)
    if (x.major and 1 or 0) ~= (y.major and 1 or 0) then return x.major and true or false end
    return x.t > y.t
  end)
  return s
end

-- Any progress at all in [a, b), on any character (the pop-up skips empty periods).
function ns.HasActivity(a, b)
  local ka, kb = ns.DayKey(a), ns.DayKey(math.max(a, b - 1))
  for _, c in pairs(ns.db.chars) do
    for _, e in ipairs(c.log) do
      if e.t >= a and e.t < b then return true end
    end
    for k, d in pairs(c.daily) do
      if k >= ka and k <= kb and ((d.p or 0) >= 60 or (d.xp or 0) > 0 or (d.q or 0) > 0) then return true end
    end
  end
  return false
end

local function SortedClears(s)
  local list = {}
  for _, cl in pairs(s.clears) do list[#list + 1] = cl end
  table.sort(list, function(x, y)
    if #x.first ~= #y.first then return #x.first > #y.first end
    return x.inst < y.inst
  end)
  return list
end

local function SortedSkills(s)
  local list = {}
  for _, sk in pairs(s.skills) do list[#list + 1] = sk end
  table.sort(list, function(x, y)
    if x.gain ~= y.gain then return x.gain > y.gain end
    return x.name < y.name
  end)
  return list
end

-- Forever's GetRealmName() can be empty (one realm per client): say "Your realm" then.
function ns.RealmName(c)
  return ((c.realm or "") ~= "") and c.realm or "Your realm"
end

function ns.ScopeTitle(scope)
  local c = ns.char
  if scope == "char" then return ns.ClassColor(c.class) .. (c.name or "?") .. "|r" end
  if scope == "realm" then return ns.RealmName(c) .. " " .. GREY .. "(" .. (c.faction or "?") .. ")|r" end
  return "Whole account"
end

function ns.ScopeSub(scope, s)
  if scope == "char" then return ("Level %d"):format(ns.char.level or 0) end
  return ("%d character%s, %d active"):format(s.chars, s.chars == 1 and "" or "s", s.active)
end

-- One column of the window: label/value rows, details indented under them.
function ns.ColumnText(s)
  local L = {}
  local none = GREY .. "-|r"
  local function row(label, value) L[#L + 1] = GOLD .. label .. "|r   " .. value end
  local function sub(text) L[#L + 1] = "     " .. text end
  if s.levels > 0 then
    if s.scope == "char" then
      local r = s.levelRows[1]
      row("Levels", ("+%d  (%d to %d)"):format(s.levels, r.from, r.to))
    else
      row("Levels", "+" .. s.levels)
      for i, r in ipairs(s.levelRows) do
        if i > 3 then sub(GREY .. ("+%d more"):format(#s.levelRows - 3) .. "|r") break end
        sub(("%s%s|r %d to %d"):format(ns.ClassColor(r.class), r.who, r.from, r.to))
      end
    end
  else
    row("Levels", none)
  end
  if s.xp > 0 then row("XP earned", Commas(s.xp)) end
  local gold = none
  if s.money > 0 then gold = GREEN .. ns.MoneyText(s.money, true) .. "|r"
  elseif s.money < 0 then gold = RED .. ns.MoneyText(s.money) .. "|r" end
  row("Gold", gold)
  local skills = SortedSkills(s)
  row("Skill-ups", #skills > 0 and ("+" .. s.skillups) or none)
  for i = 1, math.min(4, #skills) do
    local sk = skills[i]
    sub(("%s +%d (now %d)"):format(sk.name, sk.gain, sk.top))
  end
  local clears, firsts = SortedClears(s), 0
  for _, cl in ipairs(clears) do
    if #cl.first > 0 then firsts = firsts + 1 end
  end
  row("First clears", firsts > 0 and tostring(firsts) or none)
  for _, cl in ipairs(clears) do
    if #cl.first > 0 then
      if s.scope == "char" then sub(cl.inst)
      else sub(("%s: %d char%s"):format(cl.inst, #cl.first, #cl.first == 1 and "" or "s")) end
    end
  end
  if s.kills > 0 then
    row("Boss kills", s.raidKills > 0 and ("%d (%d raid)"):format(s.kills, s.raidKills) or tostring(s.kills))
  end
  if s.quests > 0 then row("Quests", tostring(s.quests)) end
  if s.played >= 60 then row("Played", ns.DurationText(s.played)) end
  if s.deaths > 0 then row("Deaths", tostring(s.deaths)) end
  return table.concat(L, "\n")
end

-- The biggest wins of a summary, best first: { icon, label, plain }.
function ns.TopWins(s, n)
  local list = {}
  local multi = s.scope ~= "char"
  for _, cl in pairs(s.clears) do
    if #cl.first > 0 then
      local who = multi and ("  " .. GREY .. "(" .. table.concat(cl.first, ", ") .. ")|r") or ""
      list[#list + 1] = { score = cl.raid and 100 or 80, t = 0, icon = cl.raid and ns.ICONS.raid or ns.ICONS.clear,
        label = "First clear: " .. cl.inst .. who }
    end
  end
  for _, w in ipairs(s.wins) do
    if w.kind ~= "clear" and w.kind ~= "learn" then
      local score = (w.kind == "raid" and 95) or (w.kind == "cap" and 90) or (w.kind == "attune" and (w.major and 85 or 50)) or (w.major and 60) or 30
      local who = multi and ("  " .. GREY .. "(" .. w.who .. ")|r") or ""
      list[#list + 1] = { score = score, t = w.t, icon = w.icon, label = w.text .. who }
    end
  end
  if s.levels > 0 then
    local label = (s.scope == "char") and ("+%d level%s this period"):format(s.levels, s.levels == 1 and "" or "s")
      or ("+%d levels across %d character%s"):format(s.levels, #s.levelRows, #s.levelRows == 1 and "" or "s")
    list[#list + 1] = { score = 50, t = 0, icon = ns.ICONS.level, label = label }
  end
  if s.skillups > 0 then
    list[#list + 1] = { score = 20, t = 0, icon = ns.ICONS.skill, label = ("+%d profession skill-ups"):format(s.skillups) }
  end
  if s.money > 0 then
    list[#list + 1] = { score = 10, t = 0, icon = ns.ICONS.gold, label = ns.MoneyText(s.money, true) .. " net gold" }
  end
  table.sort(list, function(x, y)
    if x.score ~= y.score then return x.score > y.score end
    return x.t > y.t
  end)
  local top = {}
  for i = 1, math.min(n or 3, #list) do top[i] = list[i] end
  return top
end

-- Every win and snapshot in [a, b) on every character, newest first.
function ns.Timeline(a, b, limit)
  local items = {}
  for key, c in pairs(ns.db.chars) do
    for _, e in ipairs(c.log) do
      if e.t >= a and e.t < b and (e.k == "ms" or e.k == "snap") then
        items[#items + 1] = { t = e.t, e = e, c = c, key = key }
      end
    end
  end
  table.sort(items, function(x, y) return x.t > y.t end)
  while limit and #items > limit do table.remove(items) end
  return items
end

-- Chat-safe text: no color codes, icons or pipes.
function ns.Plain(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|H.-|h(.-)|h", "%1")
  return (text:gsub("|", ""))
end

-- "[Progress Report] head: part; part; ..." cut at a part boundary to fit one chat line (255 bytes).
local function Fit(head, parts)
  local out = "[Progress Report] " .. head
  for i, p in ipairs(parts) do
    local add = (i == 1 and "" or "; ") .. ns.Plain(p)
    if #out + #add > 250 then return out .. "; ..." end
    out = out .. add
  end
  return out
end
ns.Fit = Fit

-- "Label: a, b, c, +2 more": the first few items, each whole, kept short enough to read in chat.
local function ListLine(label, items)
  local out, shown = label .. ": ", 0
  for i, item in ipairs(items) do
    local add = (i == 1 and "" or ", ") .. ns.Plain(item)
    if i > 4 or (i > 1 and #out + #add > 200) then break end
    out, shown = out .. add, i
  end
  if shown < #items then out = out .. (", +%d more"):format(#items - shown) end
  return out
end

-- The recap for chat, as a list of short lines (like a damage meter's report): a title, then at most one
-- line each for levels, first clears, milestones and the rest. A single line of news joins the title.
function ns.ShareText(scope, periodId)
  local a, b = ns.Range(periodId)
  local s = ns.Summarize(scope, a, b)
  local c = ns.char
  local who = (scope == "char" and c.name)
    or (scope == "realm" and ((c.realm or "") ~= "" and ("My %s characters on %s"):format(c.faction or "", c.realm)
      or ("My %s characters"):format(c.faction or "")))
    or "My characters"
  local lines, clears, wins, also = {}, {}, {}, {}
  if s.levels > 0 then
    lines[1] = (scope == "char") and ("Levels: +%d (now %d)"):format(s.levels, c.level or 0)
      or ("Levels: +%d across %d character%s"):format(s.levels, #s.levelRows, #s.levelRows == 1 and "" or "s")
  end
  for _, cl in ipairs(SortedClears(s)) do
    if #cl.first > 0 then
      clears[#clears + 1] = #cl.first == 1 and cl.inst or ("%s (%d characters)"):format(cl.inst, #cl.first)
    end
  end
  if #clears > 0 then lines[#lines + 1] = ListLine("First clears", clears) end
  for _, w in ipairs(s.wins) do
    if w.kind == "raid" or w.kind == "cap" or w.kind == "skill" or w.kind == "rep" or w.kind == "gold"
      or w.kind == "attune" then
      wins[#wins + 1] = (scope == "char") and w.text or (w.who .. ": " .. w.text)
    end
  end
  if #wins > 0 then lines[#lines + 1] = ListLine("Milestones", wins) end
  if s.skillups > 0 then also[#also + 1] = ("+%d profession skill-ups"):format(s.skillups) end
  if s.money > 0 then also[#also + 1] = ns.MoneyText(s.money, true) end
  if s.quests > 0 then also[#also + 1] = ("%d quest%s"):format(s.quests, s.quests == 1 and "" or "s") end
  if #also > 0 then lines[#lines + 1] = ListLine("Also", also) end
  local p = ns.PERIOD_BY_ID[periodId] or ns.PERIOD_BY_ID.thisweek
  local title = ns.Plain(("[Progress Report] %s, %s"):format(who, p.share))
  if #lines == 0 then return { title .. ": just getting started" } end
  if #lines == 1 then return { title .. " - " .. lines[1] } end
  for i, line in ipairs(lines) do lines[i] = "- " .. line end
  table.insert(lines, 1, title)
  return lines
end

function ns.WinShareText(name, text, t)
  return Fit(name .. ": ", { text .. " (" .. ns.DayText(t) .. ")" })
end

-- A longer recap to paste elsewhere (Discord-style markdown).
function ns.CopyText(periodId, scope)
  local a, b = ns.Range(periodId)
  local p = ns.PERIOD_BY_ID[periodId] or ns.PERIOD_BY_ID.thisweek
  local lines = { ("**Progress Report: %s** (%s)"):format(p.text, ns.RangeText(periodId)) }
  for _, sc in ipairs(ns.SCOPES) do
    if not scope or scope == sc.id then
      local s = ns.Summarize(sc.id, a, b)
      lines[#lines + 1] = ""
      lines[#lines + 1] = "**" .. ns.Plain(ns.ScopeTitle(sc.id)) .. "** (" .. ns.Plain(ns.ScopeSub(sc.id, s)) .. ")"
      for line in ns.ColumnText(s):gmatch("[^\n]+") do
        local indent = line:match("^%s+") and "  " or ""
        lines[#lines + 1] = indent .. "- " .. ns.Plain(line):gsub("^%s+", ""):gsub("%s%s+", " ")
      end
      local wins = ns.TopWins(s, 5)
      if #wins > 0 then
        lines[#lines + 1] = "Top wins:"
        for _, w in ipairs(wins) do lines[#lines + 1] = "  - " .. ns.Plain(w.label):gsub("%s%s+", " ") end
      end
    end
  end
  return table.concat(lines, "\n")
end
