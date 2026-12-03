-- Days, weeks, months and the recap periods. A week follows the "A week runs" setting; months are always
-- calendar months. All times are the client's local time (time() / date()).
local _, ns = ...

local DAY, WEEK = 86400, 7 * 86400
ns.DAY, ns.WEEK = DAY, WEEK

-- A local calendar day as a number: 20261203.
function ns.DayKey(t)
  local d = date("*t", t)
  return d.year * 10000 + d.month * 100 + d.day
end

-- Local midnight of t's day, moved by addDays (DST-safe: the calendar does the arithmetic).
function ns.Midnight(t, addDays)
  local d = date("*t", t)
  d.day = d.day + (addDays or 0)
  d.hour, d.min, d.sec, d.isdst = 0, 0, 0, nil
  return time(d)
end

-- Local midnight on the 1st of t's month, moved by addMonths.
function ns.MonthStart(t, addMonths)
  local d = date("*t", t)
  d.month = d.month + (addMonths or 0)
  d.day, d.hour, d.min, d.sec, d.isdst = 1, 0, 0, 0, nil
  return time(d)
end

function ns.MonthKey(t)
  local d = date("*t", t)
  return d.year * 100 + d.month
end

-- The weekly reset that starts t's reset week, from the client's countdown; nil when the client has none.
local function ResetWeekStart(t)
  local f = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset
  local secs = f and f()
  if not secs or secs <= 0 then return nil end
  local nextReset = time() + secs
  return nextReset - WEEK * math.ceil((nextReset - t) / WEEK)
end

ns.WEEK_STARTS = {
  { value = "mon", text = "Monday to Sunday", tip = "Calendar weeks that start on Monday." },
  { value = "sun", text = "Sunday to Saturday", tip = "Calendar weeks that start on Sunday." },
  { value = "reset", text = "Weekly reset to weekly reset", tip = "Raid-lockout weeks: from the server's weekly reset to the next one." },
  { value = "rolling", text = "Rolling 7 days", tip = "No fixed start: a week is always the last 7 days, and the weekly pop-up comes 7 days after the last one." },
}

-- Start of the week containing t, for a fixed week definition (rolling has no fixed start: Monday is used).
function ns.WeekStart(t, def)
  def = def or ns.cfg.weekStart
  if def == "reset" then
    local s = ResetWeekStart(t)
    if s then return s end
  end
  local wday = date("*t", t).wday -- 1 = Sunday
  local back = (def == "sun") and (wday - 1) or ((wday + 5) % 7)
  return ns.Midnight(t, -back)
end

-- The periods the window offers. Hidden ones serve the pop-up.
ns.PERIODS = {
  { id = "thisweek", text = "This week", share = "this week" },
  { id = "lastweek", text = "Last week", share = "last week" },
  { id = "7d", text = "Last 7 days", share = "the last 7 days" },
  { id = "30d", text = "Last 30 days", share = "the last 30 days" },
  { id = "thismonth", text = "This month", share = "this month" },
  { id = "lastmonth", text = "Last month", share = "last month" },
  { id = "all", text = "All time", share = "all time" },
  { id = "last2weeks", text = "Last 2 weeks", share = "the last 2 weeks", hidden = true },
  { id = "14d", text = "Last 14 days", share = "the last 14 days", hidden = true },
}
ns.PERIOD_BY_ID = {}
for _, p in ipairs(ns.PERIODS) do ns.PERIOD_BY_ID[p.id] = p end

-- A period's range [a, b) at `now`. Periods that run until now include this very second.
function ns.Range(id, now)
  now = now or time()
  local stop = now + 1
  local rolling = ns.cfg.weekStart == "rolling"
  if id == "thisweek" then
    if rolling then return now - WEEK, stop end
    return ns.WeekStart(now), stop
  elseif id == "lastweek" or id == "last2weeks" then
    local n = (id == "last2weeks") and 2 or 1
    if rolling then return now - WEEK * (n + 1), now - WEEK end
    local b = ns.WeekStart(now)
    local a = b
    for _ = 1, n do a = ns.WeekStart(a - 1) end
    return a, b
  elseif id == "7d" then return now - WEEK, stop
  elseif id == "14d" then return now - 2 * WEEK, stop
  elseif id == "30d" then return now - 30 * DAY, stop
  elseif id == "thismonth" then return ns.MonthStart(now), stop
  elseif id == "lastmonth" then return ns.MonthStart(now, -1), ns.MonthStart(now)
  end
  return 0, stop -- all
end

local function DayText(t)
  return date("%b ", t) .. tonumber(date("%d", t))
end
ns.DayText = DayText

-- "Nov 24 to Nov 30", "Dec 1 to today", or "All time".
function ns.RangeText(id, now)
  if id == "all" then return "All time" end
  now = now or time()
  local a, b = ns.Range(id, now)
  local last = (b > now) and "today" or DayText(b - 1)
  if DayText(a) == last or (last == "today" and ns.DayKey(a) == ns.DayKey(now)) then return last == "today" and "Today" or last end
  return DayText(a) .. " to " .. last
end
