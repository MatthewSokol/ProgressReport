-- The demo tour (/progress demo): a made-up account in Progress Report's real windows, one step per
-- feature, with a small tour panel (Back, Next, End tour). While it runs, ns.db, ns.cfg, ns.char and
-- ns.charKey point at made-up data, so every window reads it; tracking keeps writing your real
-- character (ns.myChar) and ProgressReportDB is never touched. The guard (ns.DemoBlocked, Core.lua)
-- refuses chat and screenshots. Nothing of it is saved: /reload or logging out ends it. Every name
-- here is made up.
local _, ns = ...

local DAY, GOLD = 86400, 10000
local ME = "Demo Paladin-Testrealm"

-- Demo gear: real items (name, quality, kind), in our own link type. Their tooltip is built from this
-- table (ns.DemoItemTooltip), never from the game's item tooltip, so no addon can add your data to it.
ns.DEMO_ITEMS = {
  [12784] = { name = "Arcanite Reaper", color = "ffa335ee", kind = "Two-Hand Axe" },
  [12640] = { name = "Lionheart Helm", color = "ffa335ee", kind = "Plate Head" },
}

function ns.DemoItemLink(id)
  local it = ns.DEMO_ITEMS[id]
  return ("|c%s|Hprdemoitem:%d|h[%s]|h|r"):format(it.color, id, it.name)
end

function ns.DemoItemTooltip(owner, id)
  local it = ns.DEMO_ITEMS[id]
  if not it then return end
  local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
  local c = it.color
  GameTooltip:SetOwner(owner, "ANCHOR_CURSOR")
  GameTooltip:SetText((icon and ("|T" .. icon .. ":16|t ") or "") .. it.name, tonumber(c:sub(3, 4), 16) / 255,
    tonumber(c:sub(5, 6), 16) / 255, tonumber(c:sub(7, 8), 16) / 255)
  GameTooltip:AddLine(it.kind, 1, 1, 1)
  GameTooltip:AddLine("Demo gear: shown for the tour.", 0.6, 0.6, 0.6)
  GameTooltip:Show()
end

local function NewChar(name, realm, faction, class, level)
  return { name = name, realm = realm, faction = faction, class = class, level = level, daily = {}, log = {},
    skills = {}, ms = {}, firsts = { clears = {}, bosses = {} } }
end

-- A made-up account: this week and last week, whatever the week setting says.
function ns.DemoData()
  local I = ns.ICONS
  local now = time()
  local wa = ns.Range("thisweek", now)
  local la, lb = ns.Range("lastweek", now)
  local function W(f) return math.floor(wa + (now - wa) * f) end -- a moment this week (0 to 1)
  local function L(f) return math.floor(la + (lb - la) * f) end   -- a moment last week
  local chars = {}
  local function Add(c, key) chars[key] = c return c end
  local function Day(c, t, d) c.daily[ns.DayKey(t)] = d end
  local function Log(c, e) c.log[#c.log + 1] = e end
  local function Ms(c, t, text, icon, major, kind) Log(c, { t = t, k = "ms", text = text, icon = icon, major = major, kind = kind }) end
  local function Clear(c, t, boss, inst, raid)
    Log(c, { t = t, k = "boss", n = boss, i = inst, r = raid, f = true })
    Log(c, { t = t, k = "clear", n = boss, i = inst, r = raid, f = true })
    Ms(c, t, "First clear: " .. inst, raid and I.raid or I.clear, true, "clear")
  end

  local me = Add(NewChar("Demo Paladin", "Testrealm", "Alliance", "PALADIN", 42), ME)
  me.skills = { Blacksmithing = 230, Mining = 225 }
  Day(me, L(0.3), { m0 = 900 * GOLD, m1 = 1050 * GOLD, xp = 42000, q = 9, p = 7200 })
  Day(me, L(0.7), { m0 = 1050 * GOLD, m1 = 1180 * GOLD, xp = 51000, q = 11, p = 9000 })
  Log(me, { t = L(0.7), k = "lvl", v = 40 })
  Ms(me, L(0.7), "Reached level 40", I.level, true, "level")
  Day(me, W(0.2), { m0 = 1180 * GOLD, m1 = 1320 * GOLD, xp = 38000, q = 7, p = 6400 })
  Day(me, W(0.6), { m0 = 1320 * GOLD, m1 = 1645 * GOLD, xp = 56000, q = 12, p = 10800, d = 1 })
  Log(me, { t = W(0.2), k = "lvl", v = 41 })
  Ms(me, W(0.4), "Holding 1000g for the first time", I.gold, true, "gold")
  Clear(me, W(0.5), "High Inquisitor Whitemane", "Scarlet Monastery: Cathedral")
  Log(me, { t = W(0.6), k = "skill", n = "Blacksmithing", a = 190, v = 230 })
  Ms(me, W(0.6), "Blacksmithing reached 225", I.skill, false, "skill")
  Log(me, { t = W(0.7), k = "lvl", v = 42 })
  Log(me, { t = W(0.75), k = "snap", n = "Arcanite Reaper at last", id = 2 })

  local mage = Add(NewChar("Sample Mage", "Testrealm", "Alliance", "MAGE", 34), "Sample Mage-Testrealm")
  Day(mage, L(0.5), { m0 = 80 * GOLD, m1 = 95 * GOLD, xp = 30000, q = 8, p = 5400 })
  Log(mage, { t = L(0.5), k = "lvl", v = 31 })
  Day(mage, W(0.3), { m0 = 95 * GOLD, m1 = 140 * GOLD, xp = 61000, q = 14, p = 9600 })
  for i, v in ipairs({ 32, 33, 34 }) do Log(mage, { t = W(0.2 + i * 0.15), k = "lvl", v = v }) end
  Clear(mage, W(0.55), "High Inquisitor Whitemane", "Scarlet Monastery: Cathedral")
  Log(mage, { t = W(0.4), k = "skill", n = "Tailoring", a = 120, v = 160 })
  Ms(mage, W(0.4), "Tailoring reached 150", I.skill, false, "skill")
  Ms(mage, W(0.45), "Attuned: Razorfen Downs", I.attune, false, "attune")

  -- Horde on the same realm: in the account column, not in "Realm & faction".
  local rogue = Add(NewChar("Sample Rogue", "Testrealm", "Horde", "ROGUE", 60), "Sample Rogue-Testrealm")
  Day(rogue, W(0.8), { m0 = 4200 * GOLD, m1 = 4580 * GOLD, p = 12600 })
  Log(rogue, { t = W(0.8), k = "boss", n = "Ragnaros", i = "Molten Core", r = true, f = true })
  Log(rogue, { t = W(0.8), k = "clear", n = "Ragnaros", i = "Molten Core", r = true, f = true })
  Ms(rogue, W(0.8), "First clear: Molten Core", I.raid, true, "clear")
  Log(rogue, { t = W(0.85), k = "snap", n = "Ragnaros down!", id = 3 })

  local druid = Add(NewChar("Sample Druid", "Otherrealm", "Alliance", "DRUID", 18), "Sample Druid-Otherrealm")
  Day(druid, W(0.35), { m0 = 6 * GOLD, m1 = 11 * GOLD, xp = 9000, q = 10, p = 3600 })
  Log(druid, { t = W(0.35), k = "lvl", v = 18 })
  Ms(druid, W(0.36), "Honored with Darnassus", I.rep, false, "rep")

  -- Real items, shown with our own tooltip (UI.lua): never SetHyperlink, which other addons fill with your data.
  local reaper, helm = ns.DemoItemLink(12784), ns.DemoItemLink(12640)
  local snaps = {
    { id = 1, t = L(0.7), key = ME, name = "Demo Paladin", class = "PALADIN", label = "Hit 40!", level = 40,
      money = 1180 * GOLD, zone = "Stranglethorn Vale", sub = "Booty Bay", skills = { Blacksmithing = 190 }, gear = {} },
    { id = 2, t = W(0.75), key = ME, name = "Demo Paladin", class = "PALADIN", label = "Arcanite Reaper at last",
      level = 42, money = 1645 * GOLD, zone = "Ironforge", skills = { Blacksmithing = 230, Mining = 225 },
      gear = { helm, reaper }, ilvl = 63 },
    { id = 3, t = W(0.85), key = "Sample Rogue-Testrealm", name = "Sample Rogue", class = "ROGUE", label = "Ragnaros down!",
      level = 60, money = 4580 * GOLD, zone = "Molten Core", skills = {}, gear = {}, auto = true },
  }
  return { chars = chars, snaps = snaps, snapSeq = 3 }
end

local function Say(msg) ns.Print("|cffffd100Tour:|r " .. msg) end -- always prints: the player asked

-- Each step: the window it shows, its 1-3 lines (in the panel and in chat), and how it sets up.
local function Recap(period, popup)
  return function()
    ns.Show(period)
    ns.view.popup = popup
    ns.Refresh()
  end
end
local function Gallery()
  ns.Show()
  if not (ProgressReportSnapsFrame and ProgressReportSnapsFrame:IsShown()) then ns.ToggleSnapshots() end
end

local STEPS = {
  { key = "recap", title = "Your recap", frame = "ProgressReportFrame", setup = Recap("thisweek"), lines = {
    "This is the recap window with a made-up account. You're Demo Paladin on Testrealm.",
    "Three columns: this character, your characters on this realm and faction, and the whole account.",
    "Levels, net gold, skill-ups, quests, deaths and time played, added up for you." } },
  { key = "periods", title = "Pick a period", frame = "ProgressReportFrame", setup = Recap("lastweek"), lines = {
    "The dropdown at the top left picks the period: now it shows Last week.",
    "Try This month, the last 7 or 30 days, or All time.",
    "What a week is (Monday, Sunday, weekly reset or rolling) is in Settings." } },
  { key = "firsts", title = "First clears and raid kills", frame = "ProgressReportFrame", setup = Recap("thisweek"), lines = {
    "Top wins shows the week's best: Sample Rogue's first Molten Core clear leads.",
    "Each dungeon's last boss counts as a clear, the first time each character kills it.",
    "The realm and account columns count them across characters: Scarlet Monastery, 2 chars." } },
  { key = "milestones", title = "Milestones and the timeline", frame = "ProgressReportFrame", setup = Recap("thisweek"), lines = {
    "The Timeline lists every milestone and snapshot, newest first, on every character.",
    "Milestones: every 10 levels, gold peaks, profession ranks, reputation, first clears.",
    "With the Attune addon, each attunement it finishes is one too: Sample Mage, Razorfen Downs.",
    "In real play each one also prints a chat line only you see (Settings can turn it off)." } },
  { key = "popup", title = "Weekly pop-up", frame = "ProgressReportFrame", setup = Recap("lastweek", "Your week in review"), lines = {
    "The first time each character logs in in a new week, this pops up with last week's recap.",
    "Settings picks how often: every week, 2 weeks, month, both, or never.",
    "/progress popup shows it any time." } },
  { key = "share", title = "Share your wins", frame = "ProgressReportFrame", setup = Recap("thisweek"), lines = {
    "Share... (bottom left) posts this period's wins to guild, party, raid or a whisper, as a few short lines.",
    "Each [Share] link in the Timeline shares that one win. Copy text gives a recap for Discord.",
    "In the tour nothing is sent: try Share... and pick a chat to see the lines it would post." } },
  { key = "snaps", title = "Landmark snapshots", frame = "ProgressReportSnapsFrame", setup = Gallery, lines = {
    "Snapshots keep a big moment: level, gold, zone, professions and gear (hover the links).",
    "Take one with Take snapshot, /progress snap Hit 60!, a key binding, or at milestones.",
    "A screenshot can come with it (Settings). The tour takes none." } },
  { key = "start", title = "Your turn", frame = "ProgressReportFrame", setup = Recap("thisweek"), lines = {
    "That's the tour. Progress Report is already recording: just play.",
    "Type /progress any time for your own recap; it pops up by itself next week.",
    "Replay the tour with /progress demo." } },
}
ns.DEMO_STEPS = STEPS

-- The tour panel (wow-mod-dev demo.md section 2): the recap window's frame style, beside the right
-- edge of the step's window and moving with it (top center when none is open), draggable anywhere.
local panel, step, saved
local function BuildPanel()
  local f = CreateFrame("Frame", "ProgressReportTour", UIParent, "BasicFrameTemplateWithInset")
  f:SetWidth(300)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function() f.dragged = true; f:StartMoving() end)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  if f.CloseButton then f.CloseButton:SetScript("OnClick", function() ns.DemoEnd() end) end
  if f.TitleText then f.TitleText:SetText("Progress Report tour") end
  ns.DemoMark(f, "TOPLEFT", 10, -5)
  f.count = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.count:SetPoint("TOPRIGHT", -14, -32)
  f.heading = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  f.heading:SetPoint("TOPLEFT", 14, -32)
  f.heading:SetWidth(230)
  f.heading:SetJustifyH("LEFT")
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.text:SetPoint("TOPLEFT", f.heading, "BOTTOMLEFT", 0, -8)
  f.text:SetWidth(272)
  f.text:SetJustifyH("LEFT")
  if f.text.SetSpacing then f.text:SetSpacing(3) end
  f.back = ns.Button(f, "Back", 86, function() ns.DemoGo(step - 1) end)
  f.back:SetPoint("BOTTOMLEFT", 12, 12)
  f.next = ns.Button(f, "Next", 86, function() ns.DemoGo(step + 1) end)
  f.next:SetPoint("LEFT", f.back, "RIGHT", 7, 0)
  local stop = ns.Button(f, "End tour", 86, function() ns.DemoEnd() end)
  stop:SetPoint("LEFT", f.next, "RIGHT", 7, 0)
  return f
end

local function Place(frameName)
  if panel.dragged then return end
  local f = frameName and rawget(_G, frameName)
  panel:ClearAllPoints()
  if f and f:IsShown() then
    panel:SetPoint("TOPLEFT", f, "TOPRIGHT", 8, 0)
  else
    panel:SetPoint("TOP", UIParent, "TOP", 0, -80)
  end
end

-- The made-up data in, the real data kept aside (ProgressReportDB itself is never reassigned).
local function Begin()
  saved = { db = ns.db, cfg = ns.cfg, char = ns.char, key = ns.charKey, period = ns.view.period,
    recapOpen = ProgressReportFrame and ProgressReportFrame:IsShown() }
  local d = ns.DemoData()
  d.settings = {}
  for k, v in pairs(ns.cfg) do d.settings[k] = v end -- a copy: settings changed in the tour aren't kept
  d.chatLog = ns.db.chatLog
  ns.demo = d
  ns.db, ns.cfg, ns.char, ns.charKey = d, d.settings, d.chars[ME], ME
  ns.ShowDemoMarks()
  Say("a made-up account in Progress Report's own windows, marked DEMO. Nothing is sent or saved; /reload ends it.")
end

function ns.DemoGo(i)
  if i < 1 or i > #STEPS then return end
  if not ns.char then return ns.Print("the tour starts once you're logged in.") end
  if not ns.demo then Begin() end
  step = i
  local s = STEPS[i]
  s.setup()
  panel = panel or BuildPanel()
  panel.count:SetText(i .. "/" .. #STEPS)
  panel.heading:SetText(s.title)
  panel.text:SetText(table.concat(s.lines, "\n"))
  panel:SetHeight(32 + (panel.heading:GetStringHeight() or 14) + 8 + (panel.text:GetStringHeight() or 60) + 46)
  panel.back:SetEnabled(i > 1)
  panel.next:SetEnabled(i < #STEPS)
  Place(s.frame)
  panel:Show()
  Say("|cffffffff" .. i .. "/" .. #STEPS .. " " .. s.title .. "|r")
  for _, line in ipairs(s.lines) do Say(line) end
end

function ns.DemoEnd()
  if not ns.demo then return end
  ns.db, ns.cfg, ns.char, ns.charKey = saved.db, saved.cfg, saved.char, saved.key
  ns.view.period, ns.view.popup = saved.period, nil
  ns.demo = nil
  ns.ShowDemoMarks()
  if panel then panel:Hide() end
  for _, name in ipairs({ "ProgressReportSnapsFrame", "ProgressReportCopyFrame" }) do
    local f = rawget(_G, name)
    if f and f:IsShown() then f:Hide() end
  end
  if ProgressReportFrame and ProgressReportFrame:IsShown() then
    if saved.recapOpen then ns.Refresh() else ProgressReportFrame:Hide() end
  end
  saved = nil
  ns.Print("tour ended: back to your own characters and settings.")
end

-- /progress demo [next|back|off|list|shots|<step>]
local function DemoCommand(arg)
  arg = (arg or ""):lower()
  if arg == "" or arg == "start" then ns.DemoGo(1)
  elseif arg == "next" then ns.DemoGo(ns.demo and step + 1 or 1)
  elseif arg == "back" then if ns.demo then ns.DemoGo(step - 1) end
  elseif arg == "off" or arg == "end" or arg == "stop" then ns.DemoEnd()
  elseif arg == "shots" then
    if ns.DemoShotsToggle then ns.DemoShotsToggle() else ns.Print("screenshot mode is only in dev builds.") end
  elseif arg == "list" then
    for i, s in ipairs(STEPS) do ns.Print("%d. %s - %s", i, s.key, s.title) end
  else
    for i, s in ipairs(STEPS) do
      if s.key == arg then return ns.DemoGo(i) end
    end
    ns.Print("/progress demo, then next, back, off, list, or a step: recap, periods, firsts, milestones, popup, share, snaps, start.")
  end
end
ns.commands.demo = { DemoCommand, "demo - a two-minute tour of every feature, with made-up characters", 5 }
