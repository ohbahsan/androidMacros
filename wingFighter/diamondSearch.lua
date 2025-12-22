local eventScreen = Point(655,1029)
local opponentTab = Point(211,254)
local foeTab = Point(520,254)
local firstChoice = Point(574,476)
local secondChoice = Point(574,647)
local thirdChoice = Point(574,818)
local refreshTime
local sleepTime
local buttonPressDelay = 2222
local runOnce = false

function scrollToBottom()
    for  i = 1, 3 do
    Screen:swipe({ SwipePoint(360,1058, 5, 1000),SwipePoint(360,10, 5, 100)})
    end
end

function findDiamond ()
    if Screen:existClick('diamond.jpg', ClickParams()) then
        Utils:sleep(buttonPressDelay)
        if not Region(0,258,719,649):find("Diamond", FinderParams():setDetectionType("TEXT")) then
            Utils:toast('False detection!', 5000)
        elseif Screen:existClick('lootButton.jpg', ClickParams()) then
            Utils:sleep(buttonPressDelay)
            Screen:click((Screen:find('autoSelect.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
            Screen:click((Screen:find('confirmButton.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
            Screen:click((Screen:find('diamond.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
            Screen:click((Screen:find('requestScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
            Screen:click((Screen:find('requestConfirm.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
            Utils:alert('Diamond found!', "Found", 3000)
            return true
        else
            Utils:toast('Diamond already taken!', 5000)
        end
    end
    return false
end

function chatSnipe(duration)
    local currentDuration = 0
    local findImage

    if not Screen:existClick('chatIcon.jpg') then
        Utils:alert('Chat icon not found!', 5000)
        return
    end

    while currentDuration < duration do
        findImage = Screen:find('goButton.jpg', FinderParams():setDetectionType('IMAGE'):setDetectionMethod(1):setHighlight(true):setScore(0.9))
        if findImage then
            break
        end
        currentDuration = currentDuration + 1000
        Utils:sleep(1000)
    end
    if findImage then
        Screen:click(findImage)
        Utils:sleep(200)
        Screen:click('autoSelect.jpg')
        Utils:sleep(200)
        Screen:existClick('goButton.jpg', FinderParams():setDetectionType('IMAGE'):setDetectionMethod(1):setHighlight(true):setScore(0.9))
    end
    goToBattleScreen()
end

function cycleThroughFoes (doBottomHalf)
    Screen:click(foeTab)
    Utils:sleep(buttonPressDelay)
    local buttonCount = 4
    local startY = 476
    local startX = 572

    if doBottomHalf then
        buttonCount = 5
        startY = 400
        Utils:toast('Doing bottom half', 4000)
    end

    for i = 1, buttonCount do
        Utils:toast('Checking foe #' .. i .. ' of ' .. buttonCount, 4000)
        if doBottomHalf then
            scrollToBottom()
            Utils:sleep(buttonPressDelay)
        end
        Screen:click(startX, startY)
        startY = startY + 171
        Utils:sleep(buttonPressDelay)
        if findDiamond() then
            return true
        end
        Screen:click((Screen:find('lootScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
        Utils:sleep(buttonPressDelay)
    end
end

function cycleThroughOpponents ()
    Screen:click(opponentTab)
    Utils:sleep(buttonPressDelay)
    Screen:click(firstChoice)
    Utils:sleep(buttonPressDelay)
    if findDiamond() then
        return true
    else
        Screen:click((Screen:find('lootScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
        Utils:sleep(buttonPressDelay)
    end
    Screen:click(secondChoice)
    Utils:sleep(buttonPressDelay)
    if findDiamond() then
        return true
    else
        Screen:click((Screen:find('lootScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
        Utils:sleep(buttonPressDelay)
    end
    Screen:click(thirdChoice)
    Utils:sleep(buttonPressDelay)
    if findDiamond() then
        return true
    else
        Screen:click((Screen:find('lootScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
        Utils:sleep(buttonPressDelay)
    end
    return false
end

function goToBattleScreen()
    local battleScreen = Point(363, 1213)

    while Screen:existClick('backButton.jpg', ClickParams()) do
        Utils:sleep(1000)
    end
    Screen:click(battleScreen)
    Utils:sleep(1000)
end

while (true) do

    Screen:click(eventScreen)

    Screen:click((Screen:find('collectionCenter.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
    Utils:sleep(buttonPressDelay)
    if Region(218,461,272,149):exist('Rewards', FinderParams():setDetectionType("TEXT")) then
        Screen:click(opponentTab)  -- click random place to dismiss
    end

    Screen:wait('lootScreen.jpg', 30000, FinderParams():setDetectionType("IMAGE"))

    if findDiamond() then
        return
    end

    Screen:click((Screen:find('lootScreen.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
    if cycleThroughOpponents() then
        return
    end
    if Screen:existClick('refreshOpponent.jpg', ClickParams()) then
        if cycleThroughOpponents() then
            return
        elseif cycleThroughFoes (false) then
            return
        elseif cycleThroughFoes (true) then
            return
        else
            Screen:click(opponentTab)  -- click random place to dismiss
        end
    end

    if not runOnce then
        refreshTime = Region(401, 1025, 67, 32):getText()
        Utils:toast("Refresh time: " .. refreshTime, 5000)
        if string.len(refreshTime) > 0 then
            sleepTime = tonumber(string.sub(refreshTime, 1, 2)) * 60 + tonumber(string.sub(refreshTime, 4, 5))
        else
            sleepTime = 0
            Utils:alert('No refresh time found!', "Error", 5000)
        end
    end

    Screen:click((Screen:find('closeWindow.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
    goToBattleScreen()

    if runOnce then
        return
    end

    sleepTime = (sleepTime * 1000) - (buttonPressDelay * 3) -- account for the back button press delays
    sleepTime = sleepTime - (buttonPressDelay * 7) -- account for the delays in cyleThroughOpponents()
    sleepTime = sleepTime + 10000 -- add 10 seconds because of wonky timer

    if sleepTime > 0 then
        Utils:toast('Sleeping for ' .. (sleepTime / 1000) .. ' second(s)', 10000)
        chatSnipe(sleepTime)
    end
end
