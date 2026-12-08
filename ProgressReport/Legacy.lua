-- Legacy Points: Forever's account-wide Legacy challenges, one point each. Every completed challenge is a
-- win for the character who completed it, logged with the account's new total. Recaps name the
-- challenges when a period has 1 or 2 (each one matters once points are rare), and count them when
-- there are more; either way they add "for a total of X LP" so the total is seen going up.
local _, ns = ...

ns.ICONS.legacy = "Interface\\Icons\\INV_Misc_Book_11"

-- A challenge completed: key is its stable id, name what the Legacy window calls it, total the account's
-- Legacy Points after it (nil when unknown).
function ns.LegacyGain(key, name, total)
  local c = ns.char
  if not c or not key then return end
  local id = "lp:" .. tostring(key)
  if c.ms[id] then return end
  local text = total and ("Legacy challenge: %s (+1 LP, for a total of %d LP)"):format(name, total)
    or ("Legacy challenge: %s (+1 LP)"):format(name)
  ns.Milestone(id, text, ns.ICONS.legacy, false, "lp")
  local e = c.log[#c.log]
  if e and e.kind == "lp" then e.n, e.v = name, total end
  if total then ns.db.legacyTotal = total end
end

-- The period's Legacy gains from a summary's wins: count, names (oldest first) and the latest total.
function ns.LegacySummary(s)
  local list = {}
  for _, w in ipairs(s.wins) do
    if w.kind == "lp" then list[#list + 1] = w end
  end
  table.sort(list, function(x, y) return x.t < y.t end)
  local names, total = {}, nil
  for _, w in ipairs(list) do
    names[#names + 1] = w.n or "?"
    if w.v and (not total or w.v > total) then total = w.v end
  end
  return #list, names, total
end

-- "+1 LP: Name, for a total of 38 LP", "+2 LP: A and B, ...", or "+5 Legacy Points, ...". nil for none.
function ns.LegacyText(s)
  local n, names, total = ns.LegacySummary(s)
  if n == 0 then return nil end
  local head
  if n <= 2 then
    head = ("+%d LP: %s"):format(n, table.concat(names, " and "))
  else
    head = ("+%d Legacy Points"):format(n)
  end
  return total and (head .. (", for a total of %d LP"):format(total)) or head
end

-- What the client offers for Legacy, saved once a session to ProgressReportDB.legacyProbe so the
-- reader can be matched to the real API: global names containing "Legacy", and the functions of any
-- C_ namespace among them. Names only, nothing about the player.
local function Probe()
  local found = {}
  for k, v in pairs(_G) do
    if type(k) == "string" and k:find("Legacy", 1, true) and not k:find("^ProgressReport") then
      local t = type(v)
      if t == "table" and k:find("^C_") then
        local fns = {}
        for fk, fv in pairs(v) do
          if type(fv) == "function" then fns[#fns + 1] = fk end
        end
        table.sort(fns)
        found[#found + 1] = k .. ": " .. table.concat(fns, ", ")
      elseif t == "function" or t == "table" or t == "string" or t == "number" then
        found[#found + 1] = k .. " (" .. t .. ")"
      end
    end
  end
  table.sort(found)
  local CI = rawget(_G, "C_CurrencyInfo")
  local cur = CI and CI.GetCurrencyInfo and CI.GetCurrencyInfo(3485)
  ns.db.legacyProbe = { at = time(), globals = found,
    rank = type(cur) == "table" and { name = cur.name, quantity = cur.quantity, max = cur.maxQuantity } or nil }
  ns.Log("verbose", "Legacy probe: %d globals", #found)
end

ns.OnLogin(function()
  C_Timer.After(5, function()
    local ok, err = pcall(Probe)
    if not ok then ns.Log("verbose", "Legacy probe failed: %s", tostring(err)) end
  end)
end)
