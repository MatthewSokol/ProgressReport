-- The recap window: a period picker, the top wins, three columns (this character, realm & faction, whole
-- account) and a timeline of every win with a [Share] link. Also the weekly pop-up.
local _, ns = ...

local W, H = 800, 580
local frame, periodDD, rangeText, popupText, banner, cols, feed
ns.view = { period = "thisweek" }
local linkTargets = {}

function ns.Button(parent, text, width, onClick, tip)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(width, 24)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  if tip then
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:SetText(text, 1, 1, 1)
      GameTooltip:AddLine(tip, nil, nil, nil, true)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
  end
  return b
end

-- A scrolling text pane with working links: item links show their tooltip, our [Share] links open the
-- share menu.
function ns.LinkPane(parent)
  local m = CreateFrame("ScrollingMessageFrame", nil, parent)
  m:SetFontObject(GameFontHighlightSmall)
  m:SetJustifyH("LEFT")
  m:SetFading(false)
  m:SetMaxLines(1500)
  -- Lines fill from the top, so a short list starts at the top of the pane. Fill() adds them in reverse
  -- because each new message goes above the last one.
  m:SetInsertMode(SCROLLING_MESSAGE_FRAME_INSERT_MODE_TOP)
  function m:Fill(lines)
    self:Clear()
    for i = #lines, 1, -1 do self:AddMessage(lines[i]) end
    self:ScrollToBottom()
  end
  if m.SetIndentedWordWrap then m:SetIndentedWordWrap(true) end
  m:SetHyperlinksEnabled(true)
  m:EnableMouse(true)
  m:EnableMouseWheel(true)
  m:SetScript("OnMouseWheel", function(self, delta)
    if delta > 0 then self:ScrollUp() else self:ScrollDown() end
  end)
  m:SetScript("OnHyperlinkEnter", function(self, link)
    local demoItem = link:match("^prdemoitem:(%d+)")
    if demoItem then return ns.DemoItemTooltip(self, tonumber(demoItem)) end
    if link:find("^item:") then
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      GameTooltip:SetHyperlink(link)
      GameTooltip:Show()
    end
  end)
  m:SetScript("OnHyperlinkLeave", GameTooltip_Hide)
  m:SetScript("OnHyperlinkClick", function(self, link, text, button)
    local kind, id = link:match("^(pr%a+):(%d+)")
    if kind then return ns.OnLink(self, kind, tonumber(id)) end
    if SetItemRef then SetItemRef(link, text, button, self) end
  end)
  return m
end

local function ShareLink(n)
  return ("|Hprwin:%d|h|cff66bbff[Share]|r|h"):format(n)
end

function ns.OnLink(owner, kind, id)
  if kind == "prsnap" then
    local s = ns.FindSnapshot(id)
    if s then ns.OpenShareMenu(owner, function() return ns.SnapShareText(s) end) end
  elseif kind == "prwin" then
    local it = linkTargets[id]
    if it then
      ns.OpenShareMenu(owner, function()
        return ns.WinShareText(it.c.name or "?", it.e.text or ("Snapshot: " .. (it.e.n or "")), it.t)
      end)
    end
  end
end

local function WeekName()
  for _, w in ipairs(ns.WEEK_STARTS) do
    if w.value == ns.cfg.weekStart then return w.text end
  end
  return ""
end

local function Create()
  frame = CreateFrame("Frame", "ProgressReportFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(W, H)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:Hide()
  tinsert(UISpecialFrames, "ProgressReportFrame")
  ns.DemoMark(frame, "TOPLEFT", 10, -5)
  if frame.TitleText then
    frame.TitleText:SetText("Progress Report")
  else
    local t = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    t:SetPoint("TOP", 0, -5)
    t:SetText("Progress Report")
  end

  periodDD = CreateFrame("Frame", "ProgressReportPeriodDropDown", frame, "UIDropDownMenuTemplate")
  periodDD:SetPoint("TOPLEFT", 0, -30)
  UIDropDownMenu_SetWidth(periodDD, 120)
  UIDropDownMenu_Initialize(periodDD, function(_, level)
    for _, p in ipairs(ns.PERIODS) do
      if not p.hidden then
        local info = UIDropDownMenu_CreateInfo()
        info.text, info.arg1, info.checked = p.text, p.id, ns.view.period == p.id
        info.tooltipTitle, info.tooltipText, info.tooltipOnButton = p.text, ns.RangeText(p.id), true
        info.func = function(_, id)
          ns.view.period, ns.view.popup = id, nil
          CloseDropDownMenus()
          ns.Refresh()
        end
        UIDropDownMenu_AddButton(info, level)
      end
    end
  end)
  rangeText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  rangeText:SetPoint("LEFT", periodDD, "RIGHT", -4, 2)
  popupText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  popupText:SetPoint("TOPRIGHT", -24, -36)

  local tw = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  tw:SetPoint("TOPLEFT", 20, -66)
  tw:SetText("Top wins")
  banner = {}
  for i = 1, 3 do
    local row = CreateFrame("Frame", nil, frame)
    row:SetSize(W - 40, 26)
    row:SetPoint("TOPLEFT", 20, -84 - (i - 1) * 28)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(i == 1 and 26 or 22, i == 1 and 26 or 22)
    row.icon:SetPoint("LEFT")
    row.text = row:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormalLarge" or "GameFontHighlight")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.text:SetJustifyH("LEFT")
    banner[i] = row
  end

  cols = {}
  local colW = math.floor((W - 48) / 3)
  for i, sc in ipairs(ns.SCOPES) do
    local col = CreateFrame("Frame", nil, frame)
    col:SetSize(colW, 214)
    col:SetPoint("TOPLEFT", 16 + (i - 1) * (colW + 8), -172)
    local bg = col:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(1, 1, 1, 0.05)
    col.title = col:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    col.title:SetPoint("TOPLEFT", 10, -8)
    col.title:SetJustifyH("LEFT")
    col.sub = col:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    col.sub:SetPoint("TOPLEFT", col.title, "BOTTOMLEFT", 0, -2)
    col.body = col:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    col.body:SetPoint("TOPLEFT", col.sub, "BOTTOMLEFT", 0, -8)
    col.body:SetPoint("BOTTOMRIGHT", -10, 6) -- clipped to the column, never over the timeline
    col.body:SetJustifyH("LEFT")
    col.body:SetJustifyV("TOP")
    if col.body.SetSpacing then col.body:SetSpacing(2) end
    col.scope = sc.id
    cols[i] = col
  end

  local th = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  th:SetPoint("TOPLEFT", 20, -394)
  th:SetText("Timeline")
  local tsub = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  tsub:SetPoint("LEFT", th, "RIGHT", 10, 0)
  tsub:SetText("every win and snapshot in this period, all characters, newest first")
  feed = ns.LinkPane(frame)
  ns.feedPane = feed
  feed:SetPoint("TOPLEFT", 20, -412)
  feed:SetPoint("BOTTOMRIGHT", -20, 42)

  local share = ns.Button(frame, "Share...", 100, function(self) ns.OpenShareMenu(self) end,
    "Post this period's wins to guild, party, raid or a whisper, or copy a recap for Discord.")
  share:SetPoint("BOTTOMLEFT", 16, 10)
  local snap = ns.Button(frame, "Take snapshot", 120, function() ns.PromptSnapshot() end,
    "Save this moment as a landmark: level, gold, zone, professions and gear, plus a screenshot if your settings say so.")
  snap:SetPoint("LEFT", share, "RIGHT", 6, 0)
  local snaps = ns.Button(frame, "Snapshots", 100, function() ns.ToggleSnapshots() end,
    "Every landmark moment you saved, on every character.")
  snaps:SetPoint("LEFT", snap, "RIGHT", 6, 0)
  local settings = ns.Button(frame, "Settings", 90, function() ns.OpenSettings() end,
    "How often the recap pops up, what counts as a week, snapshots and chat.")
  settings:SetPoint("BOTTOMRIGHT", -16, 10)

  frame:SetScript("OnShow", function() ns.Refresh() end)
end

function ns.Refresh()
  if not frame or not frame:IsShown() or not ns.char then return end
  local id = ns.view.period
  local p = ns.PERIOD_BY_ID[id] or ns.PERIOD_BY_ID.thisweek
  UIDropDownMenu_SetText(periodDD, p.text)
  rangeText:SetText(ns.RangeText(id) .. "   |cff888888weeks: " .. WeekName():lower() .. "|r")
  popupText:SetText(ns.view.popup or "")
  local a, b = ns.Range(id)
  local account
  for _, col in ipairs(cols) do
    local s = ns.Summarize(col.scope, a, b)
    if col.scope == "account" then account = s end
    col.title:SetText(ns.ScopeTitle(col.scope))
    col.sub:SetText(ns.ScopeSub(col.scope, s))
    col.body:SetText(ns.ColumnText(s))
  end
  local tops = ns.TopWins(account, 3)
  for i, row in ipairs(banner) do
    local w = tops[i]
    if w then
      row.icon:SetTexture(w.icon)
      row.icon:Show()
      row.text:SetText(w.label)
    elseif i == 1 then
      row.icon:SetTexture(ns.ICON)
      row.icon:Show()
      row.text:SetText("|cff888888No wins yet in this period. Go make some history!|r")
    else
      row.icon:Hide()
      row.text:SetText("")
    end
  end
  wipe(linkTargets)
  local lines = {}
  local items = ns.Timeline(a, b, 300)
  for n, it in ipairs(items) do
    linkTargets[n] = it
    local e, c = it.e, it.c
    local icon = (e.k == "snap") and ns.ICONS.snap or (e.icon or ns.ICON)
    local text = (e.k == "snap") and ("Snapshot: " .. (e.n or "")) or e.text
    if e.major then text = "|cffffd100" .. text .. "|r" end
    lines[#lines + 1] = (("|cff888888%s|r  |T%s:14|t %s%s|r  %s  %s"):format(date("%b %d %H:%M", it.t), icon,
      ns.ClassColor(c.class), c.name or "?", text, ShareLink(n)))
  end
  if #items == 0 then lines[1] = "|cff888888Nothing recorded in this period yet.|r" end
  feed:Fill(lines)
end

-- Changes arrive in bursts (a boss kill logs two lines); refresh once.
local pending
function ns.OnChange()
  if pending or not frame or not frame:IsShown() then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    ns.Refresh()
  end)
end

function ns.Show(period)
  if not frame then Create() end
  if period then ns.view.period, ns.view.popup = period, nil end
  if frame:IsShown() then ns.Refresh() else frame:Show() end
end

function ns.Toggle()
  if frame and frame:IsShown() then
    frame:Hide()
  else
    ns.view.popup = nil
    ns.Show()
  end
end

-- The pop-up: due once per character per week (or 2 weeks, or month), on the first login after the
-- period ends. Returns the period to show, its title, and a function that marks it seen.
function ns.PopupDue(now)
  local cfg, c = ns.cfg, ns.char
  local mode = cfg.popup
  if mode == "never" then return nil end
  if mode == "monthly" or mode == "both" then
    local mk = ns.MonthKey(now)
    if c.popMonth ~= mk then
      return "lastmonth", "Your month in review", function()
        c.popMonth, c.popWeekAt, c.popAt = mk, ns.WeekStart(now), now
      end
    end
  end
  if mode == "weekly" or mode == "biweekly" or mode == "both" then
    local n = (mode == "biweekly") and 2 or 1
    local title = (n == 2) and "Your two weeks in review" or "Your week in review"
    if cfg.weekStart == "rolling" then
      if not c.popAt or now - c.popAt >= n * ns.WEEK then
        return (n == 2) and "14d" or "7d", title, function() c.popAt = now end
      end
    else
      local ws = ns.WeekStart(now)
      if not c.popWeekAt or ws >= c.popWeekAt + n * ns.WEEK - 7200 then
        return (n == 2) and "last2weeks" or "lastweek", title, function() c.popWeekAt, c.popAt = ws, now end
      end
    end
  end
  return nil
end

-- At login: show the recap when one is due and anything happened in its period. force (/progress
-- popup) shows it now without marking it seen.
function ns.MaybePopup(force)
  if not ns.char or (ns.demo and not force) then return end -- the weekly pop-up waits out the demo tour
  local now = time()
  local id, title, mark = ns.PopupDue(now)
  if force then
    if not id then
      id = (ns.cfg.weekStart == "rolling") and "7d" or "lastweek"
      title = "Your week in review"
    end
    mark = nil
  elseif not id then
    return
  end
  local a, b = ns.Range(id, now)
  if not force and not ns.HasActivity(a, b) then
    ns.Log("verbose", "pop-up skipped: nothing recorded %s.", ns.RangeText(id, now))
    if id == "lastmonth" then -- an empty month mustn't hold back the weekly recap
      ns.char.popMonth = ns.MonthKey(now)
      return ns.MaybePopup()
    end
    return
  end
  if mark then mark() end
  ns.lastPopup = id
  ns.Show(id)
  ns.view.popup = title
  ns.Refresh()
  if PlaySound and SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_OPEN then PlaySound(SOUNDKIT.IG_QUEST_LIST_OPEN) end
end

local PERIOD_WORDS = { week = "thisweek", thisweek = "thisweek", lastweek = "lastweek", ["7d"] = "7d",
  ["30d"] = "30d", month = "thismonth", thismonth = "thismonth", lastmonth = "lastmonth", all = "all" }
for word, id in pairs(PERIOD_WORDS) do
  ns.commands[word] = { function() ns.Show(id) end }
end
ns.commands.week[2] = "week, lastweek, 7d, 30d, month, lastmonth or all - open the recap on that period"
ns.commands.week[3] = 10
ns.commands.popup = { function() ns.MaybePopup(true) end, "popup - show the recap pop-up now", 40 }
