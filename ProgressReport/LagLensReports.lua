-- LagLens (a separate addon) records what was running when the game hitched. This file tells it what
-- Progress Report does and holds (LagLens's API.md). Without LagLens every helper does nothing. No names,
-- no chat text and no game strings go to LagLens: only our own constant keys and numbers.
local _, ns = ...
local LL = rawget(_G, "LagLens")
local ADDON = "ProgressReport"
local clock = rawget(_G, "GetTimePreciseSec") -- never debugprofilestart(): it resets every addon's timer

function ns.LagCount(key, n) if LL and LL.Count then LL.Count(ADDON, key, n) end end
function ns.LagMark(text) if LL and LL.Mark then LL.Mark(ADDON, text) end end

-- A slow recent recap build, with its age: a build at least as slow replaces it, and so does the next build
-- once it's over a minute old. Reading it changes nothing.
local worstMs, worstAt = 0, 0

if LL and ns.Summarize then
  local Summarize = ns.Summarize
  ns.Summarize = function(...)
    ns.LagCount("summarize")
    if not clock then return Summarize(...) end
    local t0 = clock()
    local s = Summarize(...)
    local ms = (clock() - t0) * 1000
    local now = GetTime()
    if ms >= worstMs or now - worstAt > 60 then worstMs, worstAt = ms, now end
    return s
  end
end

if LL and ns.TakeSnapshot then
  local TakeSnapshot = ns.TakeSnapshot
  ns.TakeSnapshot = function(label, auto)
    ns.LagMark(auto and "auto snapshot" or "snapshot")
    return TakeSnapshot(label, auto)
  end
end

-- State, read at LagLens snapshots and by /laglens api: counts we already keep, nothing scanned.
if LL and LL.Provide then
  LL.Provide(ADDON, function()
    local c, db = ns.myChar, ns.db
    local chars = 0
    if db and db.chars then for _ in pairs(db.chars) do chars = chars + 1 end end
    local age = worstAt > 0 and math.floor(GetTime() - worstAt) or -1
    return {
      chars = chars,
      logEntries = c and c.log and #c.log or 0,
      snapshots = db and db.snaps and #db.snaps or 0,
      summarizeWorstMs = math.floor(worstMs * 10 + 0.5) / 10,
      summarizeWorstAgeSec = age,
      windowOpen = (ProgressReportFrame and ProgressReportFrame:IsShown()) or false,
      demo = ns.demo and true or false,
    }
  end)
end
