local speedToggle = Point(98,699)
local boxLootCollectAll = Point(367, 1028)
local boxLootWatchAd = Point(359, 859)
local autoApplyButton = Point(363, 724)
local extendBonusButton = Point(346, 699)
local exitBonusIcon = Point(560, 400)

function waitClick(templateName, sleepTime, maxLoops)
    sleepTime = sleepTime or 1000
    local infiniteLoopBreaker = 0
    local sleepTimeInSeconds = sleepTime / 1000

    maxLoops = maxLoops or 10
    while infiniteLoopBreaker < maxLoops do
        if Screen:existClick(templateName, ClickParams()) then
            return true
        end
        infiniteLoopBreaker = infiniteLoopBreaker + 1
        if sleepTime > 3000 then
            Utils:toast('Waiting ' .. sleepTimeInSeconds .. 's ' .. ' (' .. infiniteLoopBreaker .. '/' .. maxLoops .. ')', 3000)
        end
        Utils:sleep(sleepTime)
    end
    return false
end

function processOneChest(x, y)
    Screen:click(Point(x, y))
    Utils:sleep(1000)
    if Screen:find('tapToOpenBox.jpg') then
        Screen:click(Point(x, y))
        Utils:sleep(1000)
        Screen:click(boxLootCollectAll)
        Utils:sleep(1000)
        Screen:click(Point(x, y))
        Utils:sleep(1000)
        Screen:click(boxLootWatchAd)
        Utils:sleep(1000)
    else
        Screen:click(Point(x, y))
        Utils:sleep(1000)
    end
end

function checkChests()
    Screen:existClick('bonusIcon.jpg')
    Utils:sleep(500)
    Screen:click(extendBonusButton)
    Screen:click(exitBonusIcon)
    processOneChest(70, 800)
    processOneChest(70, 923)
    processOneChest(70, 1048)
    processOneChest(635, 800)
    processOneChest(635, 923)
    processOneChest(635, 1048)
end

function sleepUntilNextChest()
    local minimumTimer = 99999
    local thisTimer = minimumTimer
    for x = 45, 615, 570 do
        for y = 820, 1070, 125 do
            local timerText = Region(x, y, 92, 40):getText()
            if string.len(timerText) < 8 then
                minimumTimer = -1
                goto breakDoubleForLoop
            end
            thisTimer = tonumber(string.sub(timerText, 1, 2)) * 60 * 60 + tonumber(string.sub(timerText, 4, 5)) * 60 + tonumber(string.sub(timerText, 7, 8))
            if thisTimer < minimumTimer then
                minimumTimer = thisTimer
            end
        end
    end

    ::breakDoubleForLoop::

    if minimumTimer > 0 then
        minimumTimer = minimumTimer + 5  -- add 5 seconds to be sure
        local msg = 'Sleeping for '
        if minimumTimer > 3600 then
            msg = msg .. string.format("%2i", minimumTimer / 3600) .. ':'
        end
        Utils:toast(msg .. string.format("%2i", math.fmod(minimumTimer, 3600) / 60) .. ':' .. string.format("%2i", math.fmod(minimumTimer, 60)), 10000)
        Utils:sleep(minimumTimer * 1000)
    else
        Utils:toast('a chest was found with no timer, not sleeping', 10000)
    end
end

Dialog:init()
Dialog:setTitle("Run options")
Dialog:add(CheckBox(1, "Use ticket"))
Dialog:add(CheckBox(2, "Run mission"))
Dialog:show()
local useTicket = Dialog:getValueById(1)
local runMission = Dialog:getValueById(2)

while true do
    if not runMission then
        sleepUntilNextChest()
    elseif Screen:existClick('playButton.jpg', ClickParams()) then
        if useTicket then
            Screen:existClick('useTicket.jpg', ClickParams())
        else
            Screen:existClick('startFromButton.jpg', ClickParams())
        end
        if not waitClick('autoToggle.jpg') then
            Utils:alert('Auto toggle not found, exiting...')
            break
        end
        Screen:click(autoApplyButton)
        Screen:click(speedToggle)
        Screen:click(speedToggle)

        if useTicket then
            Utils:sleep(10000)
            Screen:click('useTicketPlayButton.jpg')
        end

        if not waitClick('gameEndedButton.jpg', 15000, 80) then
            Utils:alert('Game did not end in 20 minutes, exiting...')
            break
        end
        Screen:click(speedToggle)  -- click anywhere to exit run
        Utils:sleep(10000)
    end
    checkChests()
end
