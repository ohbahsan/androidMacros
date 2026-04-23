local SLEEP_MINUTES = 10
local SLEEP_NOTIFICATION_PERIOD = 15
local SLEEP_NOTIFICATION_DURATION = 1
local gemBomb = Point(87, 687)
local cherryBomb = Point(138, 687)
local batteryBomb = Point(192, 687)
local d20Bomb = Point(249, 687)
local chainBomb = Point(138, 743)
local infinityBomb = Point(356, 743)
local fireAllButton = Point(400, 850)
local storeButton = Point(460, 905)
local taskbarCloseButton = Point(330, 903)
local androidHomeButton = Point(270, 953)
local offlineConfirmButton = Point(274, 896)
local lootBugPopupCloseButton = Point(448, 129)

local function randomizeDelay(base, variance)
    return base + math.random(-variance, variance)
end

local function hideToolbar()
  Screen:click('minimizeToolbar.jpg', ClickParams():setScore(0.9))
end

-- Helper function to click a point with random offsets
local function idleClick(p)
    local rx = p:getX() + math.random(-3, 3)
    local ry = p:getY() + math.random(-3, 3)
    local randomizedPoint = Point(rx, ry)

    local delay = randomizeDelay(100, 20)
    local duration = randomizeDelay(80, 10)

    Screen:click(randomizedPoint, ClickParams():setDelay(delay):setDuration(duration))
end

local function midPause()
    Utils:sleep(randomizeDelay(3000, 1000))
end

local function specialExistClick(targetImage)
    local match = Screen:find(targetImage, FinderParams():setScore(0.8))

    if match then
        idleClick(match)
        return true
    end

    return false
end

local function triggerBomb(b)
    idleClick(b)
    Utils:sleep(randomizeDelay(650, 450))
    idleClick(fireAllButton)
    Utils:sleep(randomizeDelay(100, 20))
    idleClick(fireAllButton)
    Utils:sleep(randomizeDelay(650, 450))
end

local function cherryLoop()
    triggerBomb(cherryBomb)
    triggerBomb(batteryBomb)
    triggerBomb(d20Bomb)
    midPause()
end

local function pauseGame()
    idleClick(androidHomeButton)
    Utils:sleep(3000)
    if not Screen:find("gameLauncherIcon.jpg", FinderParams():setScore(0.9)) then
        error("going home failed")
        return
    end
    if Screen:find("offlineScreen.jpg", FinderParams():setScore(0.9)) then
        error("game is offline")
        return
    end
end

local function launchGame()
    specialExistClick("gameLauncherIcon.jpg")
end

local function gemInfinityLoop()
    local targets = {gemBomb, infinityBomb, chainBomb}

    -- Perform an in-place Fisher-Yates shuffle to randomize the array order
    for i = #targets, 2, -1 do
        local j = math.random(1, i)
        targets[i], targets[j] = targets[j], targets[i]
    end

    for i = 1, #targets do
        triggerBomb(targets[i])
    end

    midPause()
end

local function bombLoop()
    idleClick(taskbarCloseButton)
    midPause()
    specialExistClick("openBombButton.jpg")
    midPause()

    if not Screen:exist("closeBombButton.jpg") then
        error("'closeBombButton.jpg' undetected after clicking 'openBombButton.jpg'.")
        return
    end
    for i = 1, math.random(1, 3) do
        cherryLoop()
    end
    gemInfinityLoop()
end

local function closeLootBugPopup()
    Utils:toast("closing popup", 100)
    idleClick(lootBugPopupCloseButton)
    local flipFlop = true
    local x = lootBugPopupCloseButton:getX()
    local y = lootBugPopupCloseButton:getY()
    local i = 0
    while Screen:find('xButton.jpg') do
        i = i + 1
        local randomPoint = Point(randomizeDelay(x, 10), randomizeDelay(y, 10))
        idleClick(randomPoint)
        Utils:toast("closing popup retry #" .. i, 200)
        Utils:sleep(200)
    end
end

local function confirmClick(p, noErrorOnClickFailure)
    noErrorOnClickFailure = noErrorOnClickFailure or false
    local match = Screen:find(p, FinderParams():setScore(0.8))
    if not match then
        return false
    end

    local matchPoint = Point(match:getX(), match:getY())
    local matchMidPoint = Point(match:getMiddleX(), match:getMiddleY())

    idleClick(matchMidPoint)

    local i = 1
    repeat
        if Screen:find(p, FinderParams():setScore(0.8)) then
            idleClick(matchMidPoint)
            i = i + 1
        else
            i = 20
        end
    until i > 8

    if i < 20 then
        if noErrorOnClickFailure then
            return -1
        end
        error(string.format(p .. " x: %d y: %d mx: %d my: %d", matchPoint:getX(), matchPoint:getY(), matchMidPoint:getX(), matchMidPoint:getY()))
    end
    return true
end

local function sanityCheck()
    idleClick(taskbarCloseButton)
    if not specialExistClick("storeIcon.jpg") then
        error("'storeIcon.jpg' undetected")
    end
    if not Screen:find("freebieClaimButton.jpg") then
        error("Sanity check failed, freebIeClaimButton not found")
    end
    idleClick(taskbarCloseButton)
end

local function collectFreebie()
    if not specialExistClick("storeIcon.jpg") then
        local i = 0
        Utils:toast("store icon not found, point clicking instead", 500)
        while Screen:find("storeIcon.jpg") do
            idleClick(storeButton)
            i = i + 1
            Utils:toast("store click retry #" .. i, 100)
            Utils:Sleep(randomizeDelay(500, 100))
        end
    end

    Utils:toast("going to store", 500)
    midPause()

    confirmClick("freebieClaimButton.jpg")
    midPause()

    idleClick(taskbarCloseButton)
end

local function dismissNotes()
    local dismissNotePoint = Point(35, 491)
    local colorSamplePoint = Point(160, 464)

    local i = 0
    while true do
        local colorHex = Screen:getColor(colorSamplePoint):getHex()
        if colorHex == "#101019" or colorHex == "#101419" then
            i = i + 1
            idleClick(dismissNotePoint)
            Utils:toast("dismissing note try #" .. i, 400)
            Utils:sleep(500)
        else
            break
        end
        if i > 10 then
            Utils:toast("too many note dismiss attempts, exiting", 1000)
            return
        end
    end
    Utils:toast(i .. " notes dismissed", 800)
    Utils:sleep(1000)
end

local function clickLootbug(p)
    local lootBugResult = confirmClick(p, true)
    if lootBugResult == -1 then
        Utils:toast(p .. " click failed, starting retry", 1000)
        Utils:sleep(1200)
        for i = 1, 5 do
            if confirmClick("founderLoot.jpg", true) then
                i = 100
            end
            midPause()
        end
        lootBugResult = confirmClick(p, true)
        if lootBugResult == -1 then
            -- give up if we still can't click it
            Utils:toast(p .. " click failed, giving up", 1000)
            Utils:sleep(1200)
            return false
        end
    end

    return lootBugResult
end

local sleepNotificationPeriodInMs = SLEEP_NOTIFICATION_PERIOD * 1000
local sleepNotificationDurationInMs = SLEEP_NOTIFICATION_DURATION * 1000
Utils:sleep(3000)
sanityCheck()
Utils:sleep(1000)

while true do
    dismissNotes()
    idleClick(taskbarCloseButton)

    for i = 1, 3 do
        if not confirmClick("founderLoot.jpg", true) then
            Utils:toast("no founderLoot", 500)
            Utils:sleep(600)
        else
            midPause()
            break
        end
    end


    if clickLootbug("lootBug.jpg") or clickLootbug("goldenLootBug.jpg") then
        Utils:sleep(randomizeDelay(5000, 500))  -- longer pause
        closeLootBugPopup()
    else
        Utils:toast("no lootBug", 100)
    end
    midPause()

    bombLoop()
    Utils:toast("bombs triggered", 500)
    midPause()
    collectFreebie()

    local finalSleepMs = randomizeDelay((SLEEP_MINUTES * 60000), 60000 * 3)
    local remainingMs = finalSleepMs

    while remainingMs > 0 do
        local totalSeconds = math.floor(remainingMs / 1000)
        local minutes = math.floor(totalSeconds / 60)
        local seconds = totalSeconds % 60

        local toastDurationMs = remainingMs
        if toastDurationMs > sleepNotificationDurationInMs then
            toastDurationMs = sleepNotificationDurationInMs
        end

        Utils:toast(string.format("Waking up in %02d:%02d", minutes, seconds), toastDurationMs)

        if remainingMs >= sleepNotificationPeriodInMs then
            Utils:sleep(sleepNotificationPeriodInMs)
            remainingMs = remainingMs - sleepNotificationPeriodInMs
        else
            Utils:sleep(remainingMs)
            remainingMs = 0
        end
    end
end

::ending::