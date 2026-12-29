-- Sharing wins: to guild, party, raid or a whisper (each send is the player's own click or typed
-- command), or as text to copy for Discord and the like.
local _, ns = ...

function ns.Trim(s)
  return ((s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- StaticPopup's edit box moved between client versions.
function ns.PopupEditBox(p)
  return (p.GetEditBox and p:GetEditBox()) or p.editBox or p.EditBox
end

local CHANNELS = {
  { id = "GUILD", text = "Guild", ok = function() return IsInGuild() end, why = "you're not in a guild." },
  { id = "PARTY", text = "Party", ok = function() return IsInGroup(rawget(_G, "LE_PARTY_CATEGORY_HOME")) end, why = "you're not in a group." },
  { id = "RAID", text = "Raid", ok = function() return IsInRaid() end, why = "you're not in a raid." },
}

-- text: one line, or a list of lines (a recap), all posted in order from the one click. In the demo tour
-- the lines are only shown to the player.
local function Send(text, chan, target)
  local lines = type(text) == "table" and text or { text }
  if ns.demo then
    ns.Print(chan == "WHISPER" and "the whisper would say:" or (chan:lower() .. " chat would show:"))
    for _, line in ipairs(lines) do DEFAULT_CHAT_FRAME:AddMessage(ns.Plain(line)) end
  end
  if ns.DemoBlocked("nothing is sent to chat") then return end
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  for _, line in ipairs(lines) do
    line = ns.Plain(line)
    if #line > 255 then line = line:sub(1, 252) .. "..." end
    send(line, chan, nil, target)
  end
end

-- where: guild, party, raid, whisper (target or ask), copy. text: a line or a list of lines.
function ns.ShareTo(where, text, target)
  where = (where or ""):upper()
  if where == "WHISPER" then
    target = ns.Trim(target)
    if target == "" then return ns.AskWhisper(text) end
    Send(text, "WHISPER", target)
    return
  elseif where == "COPY" then
    return ns.ShowCopy(type(text) == "table" and table.concat(text, "\n") or text)
  end
  for _, ch in ipairs(CHANNELS) do
    if ch.id == where then
      if not ch.ok() then return ns.Print(ch.why) end
      return Send(text, where)
    end
  end
  ns.Print("share to guild, party, raid, whisper <name> or copy.")
end

StaticPopupDialogs.PROGRESSREPORT_WHISPER = {
  text = "Whisper your wins to:",
  button1 = "Send",
  button2 = "Cancel",
  hasEditBox = 1,
  maxLetters = 64,
  OnShow = function(self)
    local eb = ns.PopupEditBox(self)
    local name = UnitIsPlayer("target") and GetUnitName and GetUnitName("target", true) or ""
    eb:SetText(name or "")
    eb:SetFocus()
    eb:HighlightText()
  end,
  OnAccept = function(self, data)
    ns.ShareTo("WHISPER", data, ns.PopupEditBox(self):GetText())
  end,
  EditBoxOnEnterPressed = function(self, data)
    local p = self:GetParent()
    ns.ShareTo("WHISPER", data or p.data, self:GetText())
    p:Hide()
  end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
  timeout = 0,
  whileDead = 1,
  hideOnEscape = 1,
  preferredIndex = 3,
}

function ns.AskWhisper(text)
  local p = StaticPopup_Show("PROGRESSREPORT_WHISPER", nil, nil, text)
  if p then p.data = text end
end

-- A window with the text selected, ready for Ctrl+C.
local copy
function ns.ShowCopy(text)
  if not copy then
    copy = CreateFrame("Frame", "ProgressReportCopyFrame", UIParent, "BasicFrameTemplateWithInset")
    copy:SetSize(540, 340)
    copy:SetPoint("CENTER", 0, 40)
    copy:SetFrameStrata("DIALOG")
    copy:SetMovable(true)
    copy:EnableMouse(true)
    copy:RegisterForDrag("LeftButton")
    copy:SetScript("OnDragStart", copy.StartMoving)
    copy:SetScript("OnDragStop", copy.StopMovingOrSizing)
    if copy.TitleText then copy.TitleText:SetText("Copy your recap (Ctrl+C)") end
    local sf = CreateFrame("ScrollFrame", "ProgressReportCopyScroll", copy, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 14, -32)
    sf:SetPoint("BOTTOMRIGHT", -34, 14)
    local eb = CreateFrame("EditBox", nil, sf)
    eb:SetMultiLine(true)
    eb:SetAutoFocus(false)
    eb:SetFontObject(ChatFontNormal)
    eb:SetWidth(480)
    eb:SetScript("OnEscapePressed", function() copy:Hide() end)
    sf:SetScrollChild(eb)
    copy.eb = eb
    tinsert(UISpecialFrames, "ProgressReportCopyFrame")
    ns.DemoMark(copy, "TOPLEFT", 10, -5)
  end
  copy.eb:SetText(text)
  copy:Show()
  copy.eb:SetFocus()
  copy.eb:HighlightText()
end

-- The share menu. With fixed (a function returning text) it shares that one win or snapshot; without,
-- it offers this period's recap for each scope.
local fallback
function ns.OpenShareMenu(owner, fixed)
  local period = ns.view.period
  local function textFor(scope)
    if fixed then return fixed() end
    return ns.ShareText(scope, period)
  end
  local function copyFor(scope)
    if fixed then return ns.Plain(fixed()) end
    return ns.CopyText(period, scope)
  end
  if MenuUtil and MenuUtil.CreateContextMenu then
    MenuUtil.CreateContextMenu(owner, function(_, root)
      local function channels(parent, scope)
        for _, ch in ipairs(CHANNELS) do
          if ch.ok() then parent:CreateButton(ch.text, function() ns.ShareTo(ch.id, textFor(scope)) end) end
        end
        parent:CreateButton("Whisper...", function() ns.AskWhisper(textFor(scope)) end)
        parent:CreateButton("Copy text...", function() ns.ShowCopy(copyFor(scope)) end)
      end
      if fixed then
        root:CreateTitle("Share this win")
        channels(root)
      else
        root:CreateTitle("Share: " .. ns.PERIOD_BY_ID[period].text)
        for _, sc in ipairs(ns.SCOPES) do channels(root:CreateButton(sc.text), sc.id) end
      end
    end)
    return
  end
  -- Clients without the menu API: a classic two-level dropdown menu.
  if not fallback then fallback = CreateFrame("Frame", "ProgressReportShareMenu", UIParent, "UIDropDownMenuTemplate") end
  UIDropDownMenu_Initialize(fallback, function(_, level)
    local function add(text, fn, arrow, value)
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.notCheckable, info.hasArrow, info.value = text, true, arrow, value
      info.func = fn and function() CloseDropDownMenus(); fn() end or nil
      UIDropDownMenu_AddButton(info, level)
    end
    local function channels(scope)
      for _, ch in ipairs(CHANNELS) do
        if ch.ok() then add(ch.text, function() ns.ShareTo(ch.id, textFor(scope)) end) end
      end
      add("Whisper...", function() ns.AskWhisper(textFor(scope)) end)
      add("Copy text...", function() ns.ShowCopy(copyFor(scope)) end)
    end
    if fixed then
      channels()
    elseif level == 1 then
      for _, sc in ipairs(ns.SCOPES) do add(sc.text, nil, true, sc.id) end
    else
      channels(UIDROPDOWNMENU_MENU_VALUE)
    end
  end, "MENU")
  ToggleDropDownMenu(1, nil, fallback, owner, 0, 0)
end

-- /progress share [guild|party|raid|whisper <name>|copy] [char|realm|account]
ns.commands.share = { function(rest)
  local where, more = rest:match("^(%S*)%s*(.-)$")
  where = where:lower()
  if where == "" then
    ns.Show()
    return ns.OpenShareMenu(ProgressReportFrame)
  end
  local target, scope = nil, "char"
  if where == "whisper" or where == "w" then
    target, scope = more:match("^(%S*)%s*(%S*)")
    where = "whisper"
  else
    scope = more
  end
  if scope ~= "realm" and scope ~= "account" then scope = "char" end
  local text = (where == "copy") and ns.CopyText(ns.view.period, scope) or ns.ShareText(scope, ns.view.period)
  if where == "whisper" and (target or "") == "" then return ns.AskWhisper(text) end
  ns.ShareTo(where, text, target)
end, "share [guild||party||raid||whisper <name>||copy] [realm||account] - post your wins (this character unless you add realm or account)", 20 }
