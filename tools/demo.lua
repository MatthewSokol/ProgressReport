-- The demo tour: made-up data in the real windows, every step, and the guard. Nothing may reach chat,
-- the disk (screenshots) or ProgressReportDB while it runs, and ending it puts the real data back.
local function dump(v, seen)
  if type(v) ~= "table" then return tostring(v) end
  local keys = {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  local out = {}
  for _, k in ipairs(keys) do out[#out + 1] = tostring(k) .. "=" .. dump(v[k]) end
  return "{" .. table.concat(out, ",") .. "}"
end

ProgressReportDB = { chatLog = "basic", chars = {} }
LOGIN()
local ns = ProgressReport
local db = ProgressReportDB
local realChar = ns.char
ns.Show() -- the recap is open before the tour: it stays open after
RUN_TIMERS()
local before = dump(db)
STUB_GUILD = true

SLASH("demo")
EXPECT("demo on", ns.demo ~= nil)
EXPECT("windows read made-up data", ns.db ~= db and ns.char ~= realChar and ns.char.name == "Demo Paladin")
EXPECT("tour panel shown", ProgressReportTour and ProgressReportTour:IsShown())
EXPECT("step text in chat", LAST_CHAT:find("Tour:", 1, true) ~= nil, LAST_CHAT)
EXPECT("DEMO marker shown on the recap", ns.demoMarks[1] ~= nil)
EXPECT("chat logging copied, not moved", ns.ChatLevel() == "basic")

-- Every step runs without errors, and the panel steps through.
for i = 2, #ns.DEMO_STEPS do SLASH("demo next") end
EXPECT("last step reached", ProgressReportTour.count:GetText() == #ns.DEMO_STEPS .. "/" .. #ns.DEMO_STEPS)
SLASH("demo snaps")
EXPECT("snapshots step opens the gallery", ProgressReportSnapsFrame and ProgressReportSnapsFrame:IsShown())
-- Demo gear never reaches the game's item tooltip (other addons add your data to it): no item: links,
-- and hovering one builds our own tooltip.
local realLinks, demoLinks = 0, 0
for _, s in ipairs(ns.db.snaps) do
  for _, link in ipairs(s.gear or {}) do
    if link:find("|Hitem:", 1, true) then realLinks = realLinks + 1 end
    if link:find("|Hprdemoitem:", 1, true) then demoLinks = demoLinks + 1 end
  end
end
EXPECT("demo gear uses demo links only", realLinks == 0 and demoLinks > 0, realLinks .. " real, " .. demoLinks .. " demo")
local setLink, tipText = 0, nil
rawset(GameTooltip, "SetHyperlink", function() setLink = setLink + 1 end)
rawset(GameTooltip, "SetItemByID", function() setLink = setLink + 1 end)
rawset(GameTooltip, "SetText", function(_, text) tipText = text end)
ns.feedPane:GetScript("OnHyperlinkEnter")(ns.feedPane, "prdemoitem:12784")
EXPECT("demo item tooltip built by hand", setLink == 0 and tipText and tipText:find("Arcanite Reaper", 1, true) ~= nil, tipText)
SLASH("demo firsts")
EXPECT("account column rolls up first clears", PANE_TEXT(ns.feedPane):find("First clear: Molten Core", 1, true) ~= nil)
SLASH("demo bogus")
EXPECT("unknown step answers", LAST_CHAT:find("a step:", 1, true) ~= nil, LAST_CHAT)

-- The guard: nothing is sent, no screenshot, nothing saved.
local sent = #STUB_SENT
ns.ShareTo("GUILD", "hello")
SLASH("share guild")
ns.ShareTo("WHISPER", "hello", "Brisa")
EXPECT("guard: no chat sent in the demo", #STUB_SENT == sent, #STUB_SENT)
ns.ShareTo("GUILD", { "line one", "line two" })
EXPECT("guard: a list of lines isn't sent either", #STUB_SENT == sent, #STUB_SENT)
EXPECT("guard says why", LAST_CHAT:find("during the demo tour", 1, true) ~= nil, LAST_CHAT)
local shots = STUB_SHOTS
ns.TakeSnapshot("Demo moment")
RUN_TIMERS()
EXPECT("guard: no screenshot in the demo", STUB_SHOTS == shots, STUB_SHOTS)
EXPECT("demo snapshot kept in made-up data only", #ns.db.snaps == 4 and #db.snaps == 0)
ns.cfg.popup = "never"
SLASH("log verbose")
ns.Milestone("demo-test", "A real milestone during the tour", "x", true, "level")
RUN_TIMERS()
EXPECT("tracking still writes the real character", realChar.ms["demo-test"] ~= nil)
realChar.ms["demo-test"] = nil
realChar.log[#realChar.log] = nil
EXPECT("automatic snapshots pause", #db.snaps == 0 and #ns.db.snaps == 4)
EXPECT("saved data untouched during the tour", dump(db) == before)

SLASH("demo shots")
EXPECT("screenshot mode in dev builds", ns.demoShots == true and LAST_CHAT:find("markers hidden", 1, true) ~= nil, LAST_CHAT)
SLASH("demo shots")
EXPECT("screenshot mode off again", not ns.demoShots)

-- Ending it puts the real data back.
SLASH("demo off")
EXPECT("demo off", ns.demo == nil and ns.db == db and ns.char == realChar and ns.cfg == db.settings)
EXPECT("settings changed in the tour are not kept", db.settings.popup == "weekly" and db.chatLog == "basic")
EXPECT("tour panel hidden", not ProgressReportTour:IsShown())
EXPECT("recap stays open", ProgressReportFrame:IsShown())
EXPECT("saved data untouched after the tour", dump(db) == before)
ns.ShareTo("GUILD", "hello")
EXPECT("sharing works again", #STUB_SENT == sent + 1)
SLASH("help")
