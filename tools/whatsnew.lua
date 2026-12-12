-- What's new: an upgrade from 1.0.0 shows the new highlights once, after the weekly recap closes; the
-- highlights table checks itself; Take the tour starts the demo; /progress whatsnew shows it again.
local DAY = 86400
local LASTSAT = STUB_TIME - 5 * DAY
STUB_VERSION = "1.1.0"
ProgressReportDB = { settings = {}, chars = {
  ["Brisa-Testrealm"] = { name = "Brisa", realm = "Testrealm", faction = "Alliance", class = "PRIEST", level = 24,
    daily = {}, log = { { t = LASTSAT, k = "lvl", v = 24 } }, skills = {}, ms = {}, firsts = { clears = {}, bosses = {} } },
} }
STUB_COMBAT = true
LOGIN()
local ns = ProgressReport
local db = ProgressReportDB
EXPECT("weekly recap shows first", ProgressReportFrame:IsShown() and ns.lastPopup == "lastweek")
EXPECT("no popup in combat", ns.lastWhatsNew == nil)
STUB_COMBAT = false
FIRE("PLAYER_REGEN_ENABLED")
RUN_TIMERS()
EXPECT("not over the weekly recap", ns.lastWhatsNew == nil)
ProgressReportFrame:Hide()
RUN_TIMERS()
EXPECT("What's new after the recap closes", ns.lastWhatsNew == "whatsnew" and ProgressReportWhatsNew:IsShown())
EXPECT("it lists 1.1.0", ProgressReportWhatsNew.body:GetText():find("1.1.0", 1, true) ~= nil, ProgressReportWhatsNew.body:GetText())
EXPECT("not seen until closed", db.lastSeenVersion == nil)
ProgressReportWhatsNew:Hide()
EXPECT("closing saves lastSeenVersion", db.lastSeenVersion == "1.1.0", db.lastSeenVersion)
ns.lastWhatsNew = nil
ns.MaybeWhatsNew()
EXPECT("once per version", ns.lastWhatsNew == nil)

-- The highlights table: newest first, valid versions, short lines.
local ok, prev = true, nil
for _, e in ipairs(ns.WhatsNew) do
  if not e.v:match("^%d+%.%d+%.%d+$") or (prev and not ns.VersionNewer(prev, e.v)) then ok = false end
  for _, line in ipairs(e) do if #line > 90 then ok = false end end
  prev = e.v
end
EXPECT("highlights: newest first, X.Y.Z, lines up to 90 characters", ok)
EXPECT("version compare", ns.VersionNewer("1.10.0", "1.9.2") and not ns.VersionNewer("1.0.0", "1.0.0") and ns.VersionNewer("0.1.0", nil))
local lines = ns.WhatsNewSince("1.1.0", "1.1.0")
EXPECT("nothing new since the running version", #lines == 0)
STUB_VERSION = "v1.0.0-3-gabc1234"
EXPECT("dev build previews the newest highlights", ns.RunningVersion() == ns.WhatsNew[1].v, ns.RunningVersion())
STUB_VERSION = "1.1.0"

-- /progress whatsnew, then Take the tour: the tour runs and lastSeenVersion stays in the real data.
SLASH("whatsnew")
EXPECT("/progress whatsnew shows it", ProgressReportWhatsNew:IsShown())
ns.DemoGo(1)
EXPECT("Take the tour starts the demo", ns.demo ~= nil)
ns.lastWhatsNew = nil
ns.MaybeWhatsNew()
EXPECT("no popup during the tour", ns.lastWhatsNew == nil)
SLASH("demo off")
EXPECT("lastSeenVersion kept", db.lastSeenVersion == "1.1.0")
