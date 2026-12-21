-- An update installed while the game runs, then /reload: the game still reads the old .toc file list
-- until it restarts, so files new in this version don't load. The older files must still work.
local NEW = { ["LagLensReports.lua"] = true, ["AttuneLink.lua"] = true }
for i = #ADDON_FILES, 1, -1 do
  if NEW[ADDON_FILES[i].name] then table.remove(ADDON_FILES, i) end
end
LOGIN()
RUN_TIMERS()
local ns = ProgressReport
EXPECT("loads without the new files", ns ~= nil and ns.myChar ~= nil)
FIRE("PLAYER_TARGET_CHANGED")
FIRE("SKILL_LINES_CHANGED")
RUN_TIMERS()
ns.AddLog(ns.myChar, { k = "lvl", v = 20 })
FIRE("PLAYER_LEVEL_UP", 20)
EXPECT("tracking still runs", ns.myChar.log[#ns.myChar.log] ~= nil)
