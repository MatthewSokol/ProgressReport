-- Welcome and What's new popups (wow-mod-dev whats-new.md). Once after a fresh install (Welcome) or an
-- upgrade with highlights (What's new), after login settles, out of combat and never over the weekly
-- recap; /progress whatsnew shows it again. The highlights, newest first: a version's lines are added
-- when its candidate is made, from its changelog's Added/Changed bullets. A fix-only patch adds none.
local ADDON, ns = ...

ns.WhatsNew = {
  { v = "1.2.0",
    "Attune: each attunement or dungeon quest chain it finishes is now a milestone and a win.",
    "Share posts your recap as a few short lines instead of one long one." },
  { v = "1.1.0",
    "New: /progress demo, a two-minute tour of every feature with a made-up account.",
    "This popup: what's new after each update, with a button for the tour." },
}

local function Parse(v)
  local a, b, c = tostring(v or ""):match("(%d+)%.(%d+)%.(%d+)")
  if not a then return nil end
  return { tonumber(a), tonumber(b), tonumber(c) }
end

function ns.VersionNewer(a, b) -- is X.Y.Z a newer than b? (nil b: yes)
  local x, y = Parse(a), Parse(b)
  if not x then return false end
  if not y then return true end
  for i = 1, 3 do
    if x[i] ~= y[i] then return x[i] > y[i] end
  end
  return false
end

-- The version the popups go by: the TOC's X.Y.Z part. A dev build (v1.0.0-3-gabc1234) previews the
-- newest highlights once, so they can be tested before the release.
function ns.RunningVersion()
  local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local v = (get and get(ADDON, "Version")) or ""
  local xyz = v:match("%d+%.%d+%.%d+")
  local newest = ns.WhatsNew[1] and ns.WhatsNew[1].v
  if ns.IsDevVersion(v) and newest and ns.VersionNewer(newest, xyz) then return newest end
  return xyz or newest
end

-- The highlights since a version, newest first: at most three a version and eight in all.
function ns.WhatsNewSince(last, running)
  local lines, more = {}, false
  for _, e in ipairs(ns.WhatsNew) do
    if ns.VersionNewer(e.v, last) and not ns.VersionNewer(e.v, running) then
      for i = 1, math.min(#e, 3) do
        if #lines < 8 then lines[#lines + 1] = { v = e.v, text = e[i] } else more = true end
      end
      if #e > 3 then more = true end
    end
  end
  return lines, more
end

local popup
local function Build()
  local f = CreateFrame("Frame", "ProgressReportWhatsNew", UIParent, "BasicFrameTemplateWithInset")
  f:SetSize(400, 250)
  f:SetPoint("CENTER", 0, 80)
  f:SetFrameStrata("DIALOG")
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  tinsert(UISpecialFrames, "ProgressReportWhatsNew") -- Escape closes it
  local icon = f:CreateTexture(nil, "ARTWORK")
  icon:SetSize(32, 32)
  icon:SetPoint("TOPLEFT", 14, -32)
  icon:SetTexture(ns.ICON)
  f.heading = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  f.heading:SetPoint("LEFT", icon, "RIGHT", 10, 0)
  f.body = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  f.body:SetPoint("TOPLEFT", 16, -76)
  f.body:SetWidth(368)
  f.body:SetJustifyH("LEFT")
  if f.body.SetSpacing then f.body:SetSpacing(4) end
  local tour = ns.Button(f, "Take the tour", 120, function() f:Hide(); ns.DemoGo(1) end,
    "A two-minute tour of every feature with a made-up account. Nothing is sent or saved.")
  tour:SetPoint("BOTTOMLEFT", 16, 14)
  local close = ns.Button(f, "Close", 120, function() f:Hide() end)
  close:SetPoint("BOTTOMRIGHT", -16, 14)
  f:SetScript("OnHide", function() if f.onClose then f.onClose() end end)
  if f.TitleText then f.TitleText:SetText("Progress Report " .. (ns.RunningVersion() or "")) end
  return f
end

-- kind: "welcome" or "whatsnew". onClose runs once when it closes (saves lastSeenVersion).
function ns.ShowWhatsNew(kind, lines, more, onClose)
  popup = popup or Build()
  if kind == "welcome" then
    popup.heading:SetText("Welcome to Progress Report")
    popup.body:SetText("Your week in review: levels, first clears, raid kills, gold and skill-ups on every "
      .. "character. It's already recording.\n\nType |cffffd100/progress|r for your recap; it also pops up "
      .. "once a week. New here? Take the two-minute tour.")
  else
    local out, last = {}, nil
    for _, l in ipairs(lines) do
      if l.v ~= last then out[#out + 1] = "|cffffd100" .. l.v .. "|r"; last = l.v end
      out[#out + 1] = "- " .. l.text
    end
    if more then out[#out + 1] = "|cff888888and more: see the changelog|r" end
    if #out == 0 then out[1] = "Nothing new to show for this version." end
    popup.heading:SetText("What's new")
    popup.body:SetText(table.concat(out, "\n"))
  end
  popup.onClose = function()
    popup.onClose = nil
    if onClose then onClose() end
  end
  ns.lastWhatsNew = kind
  popup:Show()
end

-- /progress whatsnew: the latest highlights, up to this version.
function ns.WhatsNewCommand()
  local lines, more = ns.WhatsNewSince("0.0.0", ns.RunningVersion())
  ns.ShowWhatsNew("whatsnew", lines, more)
end
ns.commands.whatsnew = { ns.WhatsNewCommand, "whatsnew - what's new in this version", 6 }

-- At login: Welcome on a fresh install, What's new after an upgrade with highlights, else nothing.
-- lastSeenVersion goes straight into ProgressReportDB, never into the demo tour's made-up data.
local waiting
function ns.MaybeWhatsNew()
  if ns.demo or (popup and popup:IsShown()) then return end
  if ProgressReportFrame and ProgressReportFrame:IsShown() then -- the weekly recap first, then this
    if not waiting then
      waiting = true
      ProgressReportFrame:HookScript("OnHide", function()
        if waiting then waiting = false; C_Timer.After(1, ns.MaybeWhatsNew) end
      end)
    end
    return
  end
  local running = ns.RunningVersion()
  local db = ProgressReportDB
  if not running or not db then return end
  local last = db.lastSeenVersion
  local function Seen() db.lastSeenVersion = running end
  if ns.freshInstall then
    ns.freshInstall = nil
    return ns.ShowWhatsNew("welcome", {}, false, Seen)
  end
  if not ns.VersionNewer(running, last) then return end
  local lines, more = ns.WhatsNewSince(last or "0.0.0", running)
  if #lines == 0 then return Seen() end
  ns.ShowWhatsNew("whatsnew", lines, more, Seen)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(self, event)
  self:UnregisterEvent(event)
  if event == "PLAYER_ENTERING_WORLD" then
    C_Timer.After(8, function() -- after the weekly recap's own 6-second wait
      if InCombatLockdown() then ns.RegisterEvents(self, { "PLAYER_REGEN_ENABLED" }) else ns.MaybeWhatsNew() end
    end)
  else
    ns.MaybeWhatsNew()
  end
end)
