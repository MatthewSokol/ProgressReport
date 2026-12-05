-- Another addon already owns /pr: Progress Report must leave it alone.
SLASH_OTHERADDON1 = "/pr"
SlashCmdList.OTHERADDON = function() end
LOGIN()
EXPECT("/pr left to the other addon", rawget(_G, "SLASH_PROGRESSREPORT3") == nil)
EXPECT("/progress still works", SLASH_PROGRESSREPORT1 == "/progress")
-- A fresh install with nothing recorded last week: no pop-up yet.
EXPECT("no pop-up without last week's data", ProgressReport.lastPopup == nil)
-- Forever can give an empty realm name.
EXPECT("empty realm reads Your realm", ProgressReport.RealmName({ realm = "" }) == "Your realm" and ProgressReport.RealmName({ realm = "Testrealm" }) == "Testrealm")
