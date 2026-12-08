-- The settings page (Options, AddOns, Progress Report; /progress settings or /progress options).
local _, ns = ...

local panel, category
local controls = {}

-- A dropdown of choices() = { { value, text, tip } }, ticked at cur(); picking one calls set(value).
local function ChoiceDropDown(name, width, choices, cur, set)
  local dd = CreateFrame("Frame", name, panel, "UIDropDownMenuTemplate")
  UIDropDownMenu_SetWidth(dd, width)
  local function textOf(v)
    for _, c in ipairs(choices()) do
      if c.value == v then return c.text end
    end
    return tostring(v)
  end
  UIDropDownMenu_Initialize(dd, function(_, level)
    for _, c in ipairs(choices()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = c.text, c.value, cur() == c.value
      info.tooltipTitle, info.tooltipText, info.tooltipOnButton = c.text, c.tip, true
      info.func = function(_, v)
        set(v)
        CloseDropDownMenus()
        UIDropDownMenu_SetText(dd, textOf(v))
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  dd.Sync = function() UIDropDownMenu_SetText(dd, textOf(cur())) end
  controls[#controls + 1] = dd
  return dd
end

local function Label(text, anchor, x, y)
  local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x or 0, y or -22)
  fs:SetWidth(170)
  fs:SetJustifyH("LEFT")
  fs:SetText(text)
  return fs
end

-- A labelled dropdown bound to a setting.
local function Setting(text, anchor, key, width, choices, after)
  local label = Label(text, anchor)
  local dd = ChoiceDropDown("ProgressReport_" .. key .. "DropDown", width, choices,
    function() return ns.cfg[key] end,
    function(v)
      ns.cfg[key] = v
      if after then after(v) end
    end)
  dd:SetPoint("LEFT", label, "RIGHT", 0, -2)
  return label
end

ns.POPUP_CHOICES = {
  { value = "never", text = "Never", tip = "No pop-up. /progress opens the recap whenever you like." },
  { value = "weekly", text = "Every week", tip = "Once per character per week: the first login after a week ends shows last week's recap." },
  { value = "biweekly", text = "Every 2 weeks", tip = "Once per character every two weeks, showing those two weeks." },
  { value = "monthly", text = "Every month", tip = "Once per character per calendar month, showing last month." },
  { value = "both", text = "Every week and month", tip = "Weekly recaps, plus a monthly recap on the first login of a new month." },
}

local function Create()
  panel = CreateFrame("Frame", "ProgressReportSettings")
  panel.name = "Progress Report"
  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Progress Report")
  local intro = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  intro:SetText("Your week in review: levels, first clears, milestones, gold and skill-ups for this character, realm and account.")

  local popup = Setting("Recap pop-up", intro, "popup", 190, function() return ns.POPUP_CHOICES end)
  local week = Setting("A week runs", popup, "weekStart", 190, function() return ns.WEEK_STARTS end,
    function() ns.Refresh() end)
  local note = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  note:SetPoint("TOPLEFT", week, "BOTTOMLEFT", 0, -8)
  note:SetText("Months are always calendar months (the 1st to the last day).")

  local auto = Setting("Auto snapshots", note, "autoSnap", 190, function()
    return {
      { value = "off", text = "Off", tip = "Snapshots only when you take one." },
      { value = "major", text = "Major milestones", tip = "A snapshot for first clears, raid kills, the level cap, every 10 levels from 40, exalted reputations and more." },
      { value = "all", text = "Every milestone", tip = "A snapshot for every milestone, big or small." },
    }
  end)
  local shots = Setting("Screenshots", auto, "shots", 190, function()
    return {
      { value = "never", text = "Never", tip = "Snapshots save your character's details only." },
      { value = "manual", text = "With my own snapshots", tip = "Take a screenshot when you take a snapshot yourself (button, /progress snap or key binding)." },
      { value = "all", text = "With every snapshot", tip = "Also take a screenshot for automatic milestone snapshots." },
    }
  end)

  local announce = CreateFrame("CheckButton", "ProgressReportAnnounceCheck", panel, "UICheckButtonTemplate")
  announce:SetPoint("TOPLEFT", shots, "BOTTOMLEFT", -4, -14)
  if announce.Text then announce.Text:SetText("Announce milestones in chat (only you see it)") end
  announce.tooltipText = "A line in your chat when you reach a milestone, so you know it's ready to share."
  announce:SetScript("OnClick", function(self) ns.cfg.announce = self:GetChecked() and true or false end)
  announce.Sync = function() announce:SetChecked(ns.cfg.announce) end
  controls[#controls + 1] = announce

  local boe = CreateFrame("CheckButton", "ProgressReportShareBoECheck", panel, "UICheckButtonTemplate")
  boe:SetPoint("TOPLEFT", announce, "BOTTOMLEFT", 0, -4)
  if boe.Text then boe.Text:SetText("Share BoE epics I loot but don't wear") end
  boe.tooltipText = "Off: a Bind on Equip epic you loot is celebrated in your chat and recap, but left out of "
    .. "what you share. Once you equip it, it's shared like any epic."
  boe:SetScript("OnClick", function(self)
    ns.cfg.shareBoE = self:GetChecked() and true or false
    if ns.Refresh then ns.Refresh() end
  end)
  boe.Sync = function() boe:SetChecked(ns.cfg.shareBoE) end
  controls[#controls + 1] = boe

  local logL = Label("Chat logging", boe, 4, -16)
  local log = ChoiceDropDown("ProgressReportLogDropDown", 120, function()
    local t = {
      { value = "off", text = "Off", tip = "Only recaps, milestones, warnings and replies to your commands." },
      { value = "basic", text = "Basic", tip = "Also routine lines: boss kills recorded, the addon loading." },
    }
    if ns.IsDevBuild() or ns.ChatLevel() == "verbose" then
      t[#t + 1] = { value = "verbose", text = "Verbose", tip = "Also debugging detail (for addon developers)." }
    end
    return t
  end, function() return ns.ChatLevel() end, function(v) ns.SetChatLevel(v) end)
  log:SetPoint("LEFT", logL, "RIGHT", 0, -2)

  local open = ns.Button(panel, "Open recap", 120, function() ns.Show() end, "Same as /progress.")
  open:SetPoint("TOPLEFT", logL, "BOTTOMLEFT", 0, -30)
  local preview = ns.Button(panel, "Preview pop-up", 130, function() ns.MaybePopup(true) end,
    "Show the recap the way the pop-up does (same as /progress popup).")
  preview:SetPoint("LEFT", open, "RIGHT", 8, 0)
  local snaps = ns.Button(panel, "Snapshots", 110, function() ns.ToggleSnapshots() end, "Your landmark moments.")
  snaps:SetPoint("LEFT", preview, "RIGHT", 8, 0)

  panel:SetScript("OnShow", function() for _, c in ipairs(controls) do c.Sync() end end)
  for _, c in ipairs(controls) do c.Sync() end -- OnShow may not fire the first time

  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    category = panel
  end
end

function ns.OpenSettings()
  if not category then return ns.Print("the settings page isn't available on this client.") end
  if Settings and Settings.OpenToCategory and category.GetID then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(panel)
  end
end

ns.Init(Create)
