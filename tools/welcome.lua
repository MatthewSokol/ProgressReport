-- A fresh install: no saved data at all shows the Welcome popup once, with Take the tour.
STUB_VERSION = "1.1.0"
LOGIN()
local ns = ProgressReport
EXPECT("welcome on a fresh install", ns.lastWhatsNew == "welcome" and ProgressReportWhatsNew:IsShown())
EXPECT("welcome names the command", ProgressReportWhatsNew.body:GetText():find("/progress", 1, true) ~= nil)
ProgressReportWhatsNew:Hide()
EXPECT("closing saves lastSeenVersion", ProgressReportDB.lastSeenVersion == "1.1.0")
ns.lastWhatsNew = nil
ns.MaybeWhatsNew()
EXPECT("welcome only once", ns.lastWhatsNew == nil)
