-- Auto mine: taps the rock, uses the red and blue abilities, and sleeps in between.
--
-- Before starting: open the Mining tab (Manual Mining Hub) with no pop-ups showing.
--
-- What it does, until you stop it:
--   * Stamina at START_AT or more: taps the rock until it is down to STOP_AT.
--   * Red ready: taps red, waits for ACTIVATED, then taps the rock.
--   * Blue ready: taps blue.
--   * Nothing to do: shows what it is waiting for, then sleeps until the earliest of
--     those is due, with a countdown.
--
-- It stops and says why if the mining screen isn't showing or can't be read.

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------

local START_AT = 0.95       -- start tapping at this share of max stamina
local STOP_AT = 0.85        -- stop tapping at this share of max stamina
local TAPS_PER_CHECK = 10   -- most taps between two stamina readings
local TOAST_MS = 2000       -- how often the countdown is updated
local NEXT_MS = 3000        -- how long the next action is shown before the countdown

-- After every action, the macro checks every POLL_MS for what should come next,
-- and gives up after about 5 seconds.
local POLL_MS = 500
local POLLS = 10
local STUCK_MS = 3000       -- a "1 sec" that lasts longer than this is stuck
local RETRY_MS = 30000      -- wait before retrying an ability that didn't respond

---------------------------------------------------------------------------
-- Screen
---------------------------------------------------------------------------

-- Every position below was measured on a 540x960 screen.
local SCALE = math.min(Screen:width(), Screen:height()) / 540

local function px(v) return math.floor(v * SCALE + 0.5) end

local function clock() return DateTime:now():valueOf() end

-- Without this, every run could tap the same spots in the same order.
math.randomseed(math.floor(clock() % 1000000))

-- Ends the run. The message is shown in the summary.
local function stop(reason) error({ reason = reason }) end

-- Shows a message at the bottom center. A toast is placed by its left edge, so its
-- width is estimated from the length of the text. If it is off center, change
-- LETTER_WIDTH: higher moves it left, lower moves it right.
local TEXT_SIZE, LETTER_WIDTH = 14, 0.55
local DENSITY = System:getDpi() / 160

local function toast(message, ms)
  local width = (#message * TEXT_SIZE * LETTER_WIDTH + 24) * DENSITY
  local params = ToastParams()
  params:setDuration(ms or 1500)
  params:setTextSize(TEXT_SIZE)
  params:setPosition(math.max(0, math.floor((Screen:width() - width) / 2)), px(895))
  Utils:toast(message, params)
end

-- Taps a random spot in an area.
local function tapIn(x1, y1, x2, y2)
  local point = Point(px(math.random(x1, x2)), px(math.random(y1, y2)))
  Screen:click(point, ClickParams():setDelay(math.random(80, 120)):setDuration(math.random(50, 80)))
end

-- Anywhere on the rocks to the left of the abilities.
local function tapRock() tapIn(50, 620, 370, 765) end

-- Anywhere inside the target box that shows while red is activated.
local function tapTarget() tapIn(190, 700, 350, 762) end

local function read(x, y, w, h)
  return Region(px(x), px(y), px(w), px(h)):getText(
    FinderParams():setDetectionType("TEXT"):setDetectionMethod(2):setDetectionEngine(2)) or ""
end

-- Runs test(red, green, blue) on every second pixel of an area.
local function scan(x1, y1, x2, y2, test)
  for y = y1, y2, 2 do
    for x = x1, x2, 2 do
      local c = Screen:getColor(px(x), px(y))
      test(c:red(), c:green(), c:blue())
    end
  end
end

-- Checks until the condition is true. Returns false if it takes too long.
local function waitUntil(condition)
  for _ = 1, POLLS do
    if condition() then return true end
    Utils:sleep(POLL_MS)
  end
  return condition()
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------

-- The orange "TAP TO SMACK SOME GEOLOGY" text only shows on the mining screen.
local function onMiningScreen()
  local orange = 0
  scan(172, 376, 368, 387, function(r, g, b)
    if r > 180 and g > 120 and b < 110 then orange = orange + 1 end
  end)
  return orange >= 80
end

local function checkScreen()
  if not waitUntil(onMiningScreen) then
    stop("The mining screen isn't showing, or something is covering it.")
  end
end

-- Current and max stamina. Only accepted when two readings in a row agree, give or
-- take what recharges in between.
local function readStamina()
  local now, max, lastNow, lastMax
  local ok = waitUntil(function()
    for _ = 1, 2 do
      lastNow, lastMax = now, max
      now, max = read(180, 412, 128, 25):match("(%d+)%s*/%s*(%d+)")
      now, max = tonumber(now), tonumber(max)
      if now and lastNow and max > 0 and max == lastMax and math.abs(now - lastNow) <= 3 then
        return true
      end
    end
    return false
  end)
  if not ok then stop("Couldn't read the stamina.") end
  return now, max
end

-- Seconds per stamina, from "2.353s". The s is sometimes read as a 5, so only three
-- decimals are used.
local function readRate(x)
  local rate = tonumber(read(x, 452, 63, 24):match("%d+%.%d%d?%d?"))
  return rate and rate > 0 and rate or nil
end

local red = { name = "Red", y = 612, textY = 619, used = 0, retryAt = 0 }
local blue = { name = "Blue", y = 655, textY = 662, used = 0, retryAt = 0 }

-- The state comes from the color of the text, never from the words.
local function stateOf(ability)
  local count = { READY = 0, COOLDOWN = 0, ACTIVATED = 0, RUNNING = 0 }
  local function add(state) count[state] = count[state] + 1 end
  scan(404, ability.textY, 482, ability.textY + 12, function(r, g, b)
    if g > 180 and r < 120 and b < 190 then add("READY")             -- green
    elseif r > 190 and g > 190 and b > 190 then add("COOLDOWN")      -- white
    elseif r > 180 and g < 90 then add("ACTIVATED")                  -- red
    elseif b > 200 and g > 170 and r < 130 then add("RUNNING") end   -- light blue
  end)
  local best, most = "UNKNOWN", 4
  for state, n in pairs(count) do
    if n > most then best, most = state, n end
  end
  return best
end

-- Seconds left on an ability, from "1:14 min" or "39 sec". Can return nil.
local function readTimer(ability)
  local text = read(402, ability.textY - 2, 82, 17)
  local m, s = text:match("(%d+)%s*:%s*(%d+)")
  if m then return m * 60 + s end
  return tonumber(text:match("(%d+)%s*[sS]"))
end

-- Blue sometimes gets stuck on "1 sec" when it is really ready. That looks the same
-- as an active blue with 1 second left, so this is true for both.
local function looksReady(ability)
  local state = stateOf(ability)
  if state == "RUNNING" then
    local left = readTimer(ability)
    return left ~= nil and left <= 1
  end
  return state == "READY"
end

-- Tells the two apart: only a stuck "1 sec" is still there after a few seconds.
local function blueIsReady()
  if not looksReady(blue) then return false end
  if not readTimer(blue) then return true end
  Utils:sleep(STUCK_MS)
  return looksReady(blue)
end

---------------------------------------------------------------------------
-- Actions
---------------------------------------------------------------------------

-- Taps an ability until it no longer looks ready. Returns false if it never responds.
local function press(ability)
  for _ = 1, 3 do
    checkScreen()
    -- It may have reacted late to the previous tap.
    if looksReady(ability) then tapIn(436, ability.y - 4, 444, ability.y + 4) end
    local responded = waitUntil(function()
      return not looksReady(ability) and stateOf(ability) ~= "UNKNOWN"
    end)
    if responded then return true end
  end
  ability.retryAt = clock() + RETRY_MS
  toast(ability.name .. " didn't respond, trying again later")
  return false
end

-- Red is used up by the next tap on the rock.
local function fireRed()
  for _ = 1, 3 do
    checkScreen()
    if stateOf(red) == "ACTIVATED" then tapTarget() end
    if waitUntil(function()
      local state = stateOf(red)
      return state == "COOLDOWN" or state == "READY"
    end) then
      red.used = red.used + 1
      return
    end
  end
  stop("Red stayed activated after tapping the rock.")
end

local function useAbilities()
  if clock() >= blue.retryAt and blueIsReady() and press(blue) then
    blue.used = blue.used + 1
  end
  if stateOf(red) == "READY" and clock() >= red.retryAt then press(red) end
  if stateOf(red) == "ACTIVATED" then fireRed() end
end

local taps = 0

-- Taps the rock until stamina is down to STOP_AT, using abilities as they get ready.
local function mine()
  local lowest, stuck = math.huge, 0
  while true do
    checkScreen()
    useAbilities()
    local now, max = readStamina()
    local left = now - math.ceil(max * STOP_AT)
    if left <= 0 then return end
    if now < lowest then
      lowest, stuck = now, 0
    else
      stuck = stuck + 1
      if stuck >= 10 then stop("Tapping the rock isn't using any stamina.") end
    end
    toast("Mining: " .. string.format("%d/%d", now, max), 1000)
    -- Fewer taps close to the end, so it doesn't go far below STOP_AT.
    for _ = 1, math.max(1, math.min(TAPS_PER_CHECK, math.floor(left / 2))) do
      tapRock()
      taps = taps + 1
    end
  end
end

-- Seconds until there is something to do, and what that is.
local function nextAction(now, max)
  local wake, action = 60, "check stamina again"
  local function sooner(s, what)
    if s < wake then wake, action = s, what end
  end

  local perSecond = 0
  local rate = readRate(98)
  if rate then perSecond = 1 / rate end
  local blueState = stateOf(blue)
  -- While blue is running, a second recharge rate shows next to the normal one.
  if blueState == "RUNNING" then
    local extra = readRate(200)
    if extra then perSecond = perSecond + 1 / extra end
  end
  -- Without a rate, it just looks again after a minute.
  if perSecond > 0 then
    wake = math.huge
    local startAt = math.ceil(max * START_AT)
    sooner((startAt - now) / perSecond, string.format("mine at %d stamina", startAt))
  end

  for ability, state in pairs({ [red] = stateOf(red), [blue] = blueState }) do
    local name = ability.name:lower()
    if state == "ACTIVATED" or looksReady(ability) then
      sooner((ability.retryAt - clock()) / 1000, "use " .. name)
    elseif state == "COOLDOWN" then
      sooner(readTimer(ability) or 10, "use " .. name)
    else
      -- When blue stops running, its cooldown starts, and this is read again.
      sooner(readTimer(ability) or 10, "check " .. name .. " again")
    end
  end
  return math.max(1, math.ceil(wake) + 1), action
end

local function sleepUntilNext(seconds, action)
  local wakeAt = clock() + seconds * 1000
  local first = math.min(NEXT_MS, seconds * 1000)
  toast("Next: " .. action, first)
  Utils:sleep(first)
  while true do
    local left = wakeAt - clock()
    if left <= 0 then return end
    local s = math.ceil(left / 1000)
    toast(string.format("Waking up in %02d:%02d", math.floor(s / 60), math.floor(s % 60)),
      math.min(TOAST_MS - 200, left))
    Utils:sleep(math.floor(math.min(TOAST_MS, left)))
  end
end

---------------------------------------------------------------------------
-- Main loop
---------------------------------------------------------------------------

local started = clock()
local ok, err = pcall(function()
  while true do
    checkScreen()
    useAbilities()
    local now, max = readStamina()
    if now >= math.ceil(max * START_AT) then
      mine()
      now, max = readStamina()
    end
    sleepUntilNext(nextAction(now, max))
  end
end)

if not ok then
  local reason = type(err) == "table" and err.reason or "Error: " .. tostring(err)
  Utils:alert(table.concat({
    reason,
    string.format("Ran for %d min", math.floor((clock() - started) / 60000)),
    string.format("Rock taps: %d", taps),
    string.format("Red used: %d", red.used),
    string.format("Blue used: %d", blue.used),
  }, "\n"), "Auto mine")
end
