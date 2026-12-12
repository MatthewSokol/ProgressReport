-- Snapshots: landmark moments. A snapshot keeps the character as it was (level, gold, zone, professions,
-- equipped gear, average item level) and can take a screenshot. The gallery lists them all.
local _, ns = ...

local SLOTS = { 1, 2, 3, 15, 5, 4, 19, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
local NO_ILVL = { [4] = true, [19] = true } -- shirt and tabard

local function ItemLevel(link)
  local get = (C_Item and C_Item.GetDetailedItemLevelInfo) or rawget(_G, "GetDetailedItemLevelInfo")
  if get then
    local ok, lvl = pcall(get, link)
    if ok and type(lvl) == "number" then return lvl end
  end
  if GetItemInfo then
    local ok, _, _, _, lvl = pcall(GetItemInfo, link)
    if ok and type(lvl) == "number" then return lvl end
  end
end

function ns.DefaultSnapLabel()
  local zone = GetRealZoneText and GetRealZoneText() or ""
  return ("Level %d%s"):format(UnitLevel("player") or 0, (zone ~= "") and (" in " .. zone) or "")
end

function ns.FindSnapshot(id)
  for _, s in ipairs(ns.db.snaps) do
    if s.id == id then return s end
  end
end

function ns.TakeSnapshot(label, auto)
  local c = ns.char
  if not c then return end
  label = ns.Trim(label)
  if label == "" then label = ns.DefaultSnapLabel() end
  local s = { t = time(), key = ns.charKey, name = c.name, class = c.class, label = label, auto = auto or nil,
    level = UnitLevel("player"), money = GetMoney(), played = c.played, gear = {}, skills = {},
    zone = GetRealZoneText and GetRealZoneText() or nil, sub = GetSubZoneText and GetSubZoneText() or nil }
  for name, rank in pairs(c.skills) do s.skills[name] = rank end
  local total, n = 0, 0
  for _, slot in ipairs(SLOTS) do
    local link = GetInventoryItemLink("player", slot)
    if link then
      s.gear[#s.gear + 1] = link
      local lvl = not NO_ILVL[slot] and ItemLevel(link)
      if lvl then total, n = total + lvl, n + 1 end
    end
  end
  if n > 0 then s.ilvl = math.floor(total / n + 0.5) end
  ns.db.snapSeq = (ns.db.snapSeq or 0) + 1
  s.id = ns.db.snapSeq
  local list = ns.db.snaps
  list[#list + 1] = s
  while #list > 300 do table.remove(list, 1) end
  ns.AddLog(c, { k = "snap", n = label, id = s.id })

  local shots = ns.cfg.shots
  local shoot = Screenshot and (shots == "all" or (shots == "manual" and not auto))
  if shoot and ns.DemoBlocked("no screenshot is taken") then shoot = false end
  if shoot then
    -- our windows out of the picture, then back
    local hidden = {}
    for _, name in ipairs({ "ProgressReportFrame", "ProgressReportSnapsFrame", "ProgressReportCopyFrame" }) do
      local f = rawget(_G, name)
      if f and f:IsShown() then
        f:Hide()
        hidden[#hidden + 1] = f
      end
    end
    C_Timer.After(0.3, function()
      Screenshot()
      s.shot = true
      C_Timer.After(1, function() for _, f in ipairs(hidden) do f:Show() end end)
    end)
  end
  ns.Print("|T%s:0|t snapshot saved: %s%s", ns.ICONS.snap, label, shoot and " (screenshot taken)" or "")
  if ns.RefreshSnapshots then ns.RefreshSnapshots() end
  return s
end

function ns.SnapShareText(s)
  local parts = { s.label .. " (" .. ns.DayText(s.t) .. ")", "level " .. (s.level or 0) }
  if s.ilvl then parts[#parts + 1] = "item level " .. s.ilvl end
  local skills = {}
  for name, rank in pairs(s.skills or {}) do skills[#skills + 1] = name .. " " .. rank end
  table.sort(skills)
  for _, sk in ipairs(skills) do parts[#parts + 1] = sk end
  if s.zone then parts[#parts + 1] = s.zone end
  return ns.Fit("Landmark - " .. (s.name or "?") .. ": ", parts)
end

StaticPopupDialogs.PROGRESSREPORT_SNAPSHOT = {
  text = "Name this landmark moment:",
  button1 = "Save",
  button2 = "Cancel",
  hasEditBox = 1,
  maxLetters = 80,
  OnShow = function(self)
    local eb = ns.PopupEditBox(self)
    eb:SetText(ns.DefaultSnapLabel())
    eb:SetFocus()
    eb:HighlightText()
  end,
  OnAccept = function(self) ns.TakeSnapshot(ns.PopupEditBox(self):GetText()) end,
  EditBoxOnEnterPressed = function(self)
    local p = self:GetParent()
    ns.TakeSnapshot(self:GetText())
    p:Hide()
  end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0,
  whileDead = 1,
  hideOnEscape = 1,
  preferredIndex = 3,
}

function ns.PromptSnapshot()
  StaticPopup_Show("PROGRESSREPORT_SNAPSHOT")
end

-- The gallery.
local gallery, pane, onlyMine
local function CreateGallery()
  gallery = CreateFrame("Frame", "ProgressReportSnapsFrame", UIParent, "BasicFrameTemplateWithInset")
  gallery:SetSize(600, 500)
  gallery:SetPoint("CENTER", 140, -20)
  gallery:SetFrameStrata("HIGH")
  gallery:SetToplevel(true)
  gallery:SetClampedToScreen(true)
  gallery:SetMovable(true)
  gallery:EnableMouse(true)
  gallery:RegisterForDrag("LeftButton")
  gallery:SetScript("OnDragStart", gallery.StartMoving)
  gallery:SetScript("OnDragStop", gallery.StopMovingOrSizing)
  gallery:Hide()
  tinsert(UISpecialFrames, "ProgressReportSnapsFrame")
  ns.DemoMark(gallery, "TOPLEFT", 10, -5)
  if gallery.TitleText then gallery.TitleText:SetText("Progress Report: snapshots") end
  pane = ns.LinkPane(gallery)
  pane:SetPoint("TOPLEFT", 16, -34)
  pane:SetPoint("BOTTOMRIGHT", -16, 44)
  local take = ns.Button(gallery, "Take snapshot", 120, function() ns.PromptSnapshot() end,
    "Save this moment as a landmark.")
  take:SetPoint("BOTTOMLEFT", 14, 10)
  local mine = CreateFrame("CheckButton", "ProgressReportSnapsMine", gallery, "UICheckButtonTemplate")
  mine:SetPoint("LEFT", take, "RIGHT", 12, 0)
  if mine.Text then mine.Text:SetText("Only this character") end
  mine:SetScript("OnClick", function(self)
    onlyMine = self:GetChecked() and true or false
    ns.RefreshSnapshots()
  end)
  local hint = gallery:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  hint:SetPoint("BOTTOMRIGHT", -16, 16)
  hint:SetText("hover gear for tooltips")
  gallery:SetScript("OnShow", function() ns.RefreshSnapshots() end)
end

function ns.RefreshSnapshots()
  if not gallery or not gallery:IsShown() then return end
  local list, shown, lines = ns.db.snaps, 0, {}
  for i = #list, 1, -1 do
    local s = list[i]
    if not onlyMine or s.key == ns.charKey then
      shown = shown + 1
      lines[#lines + 1] = (("|T%s:18|t |cffffd100%s|r  |cff888888%s%s|r  |Hprsnap:%d|h|cff66bbff[Share]|r|h"):format(
        ns.ICONS.snap, s.label or "?", date("%b %d %Y, %H:%M", s.t), s.shot and ", screenshot" or "", s.id or 0))
      local where = s.zone and ("  in " .. s.zone .. ((s.sub and s.sub ~= "") and (" (" .. s.sub .. ")") or "")) or ""
      lines[#lines + 1] = (("     %s%s|r  level %d%s  |cffffffff%s|r"):format(ns.ClassColor(s.class), s.name or "?",
        s.level or 0, where, ns.MoneyText(s.money)))
      local skills = {}
      for name, rank in pairs(s.skills or {}) do skills[#skills + 1] = name .. " " .. rank end
      table.sort(skills)
      if #skills > 0 then lines[#lines + 1] = "     " .. table.concat(skills, ", ") end
      if #(s.gear or {}) > 0 then
        lines[#lines + 1] = (("     |cff888888gear%s:|r %s"):format(s.ilvl and (" (item level " .. s.ilvl .. ")") or "",
          table.concat(s.gear, " ")))
      end
      lines[#lines + 1] = " "
    end
  end
  if shown == 0 then
    lines[#lines + 1] = ("|cff888888No snapshots yet. Click Take snapshot, type /progress snap, or bind a key " ..
      "(Options, Keybindings, AddOns). Milestones can take them for you too (Settings).|r")
  end
  pane:Fill(lines)
end

function ns.ToggleSnapshots()
  if not gallery then CreateGallery() end
  if gallery:IsShown() then gallery:Hide() else gallery:Show() end
end

ns.commands.snap = { function(rest)
  if rest == "" then return ns.PromptSnapshot() end
  ns.TakeSnapshot(rest)
end, "snap [name] - save this moment as a landmark snapshot", 30 }
ns.commands.snapshot = { ns.commands.snap[1] }
ns.commands.snaps = { function() ns.ToggleSnapshots() end, "snaps - your snapshot gallery", 31 }
