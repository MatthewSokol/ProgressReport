-- LagLens (another addon) takes counts, marks and a state table from Progress Report. A stand-in records
-- what arrives: our own keys and numbers only, never names.
local counts, marks, provider = {}, {}, nil
LagLens = {
  Count = function(addon, key, n) counts[addon .. "/" .. key] = (counts[addon .. "/" .. key] or 0) + (n or 1) end,
  Mark = function(addon, text) marks[#marks + 1] = addon .. ": " .. text end,
  Provide = function(addon, fn) provider = { addon = addon, fn = fn } end,
}
GetTimePreciseSec = function() return STUB_NOW end
LOGIN()
RUN_TIMERS()
local ns = ProgressReport
EXPECT("registers a provider at load", provider and provider.addon == "ProgressReport")
EXPECT("counts the skill scan at login", (counts["ProgressReport/skillscan"] or 0) >= 1)
FIRE("PLAYER_TARGET_CHANGED")
EXPECT("counts target checks", (counts["ProgressReport/targetcheck"] or 0) >= 1)
ns.Summarize("char", 0, time() + 60)
EXPECT("counts recap builds", (counts["ProgressReport/summarize"] or 0) >= 1)
ns.TakeSnapshot("A test", false)
EXPECT("marks a snapshot", marks[#marks] == "ProgressReport: snapshot")
local st = provider.fn("api")
EXPECT("state: plain numbers and booleans", type(st.chars) == "number" and type(st.logEntries) == "number"
  and type(st.snapshots) == "number" and st.snapshots >= 1 and type(st.windowOpen) == "boolean")
local again = provider.fn("api")
EXPECT("reading the state changes nothing", again.summarizeWorstMs == st.summarizeWorstMs and again.logEntries == st.logEntries)
local n = 0
for k, v in pairs(st) do n = n + 1; EXPECT("no names in " .. k, type(v) ~= "string") end
EXPECT("under 20 keys", n <= 20)
