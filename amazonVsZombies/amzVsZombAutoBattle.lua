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

function hideToolbar()
  Screen:click('minimizeToolbar.jpg', ClickParams():setScore(0.9))
end

function bypassMacroCheck()
  for i = 1,3 do
    local clickFailed = true
    local imageName = 'number' .. i .. '.jpg'
    for j = 1,9999 do
        if Screen:existClick(imageName) then
            if not Screen:exist(imageName) then
                clickFailed = false
                break
            end
        end
        Utils:toast('clicking ' .. i .. ' failed #' .. j, 2000)
    end
    if clickFailed then
        Utils:alert('Failed to click number ' .. i .. ', exiting...')
        return false
    end
  end
  return true
end

Dialog:init()
Dialog:setTitle("Run options")
local radioGroup = RadioGroup(1)
radioGroup:add(RadioButton(2, "Normal"))
radioGroup:add(RadioButton(3, "Event"))
radioGroup:add(RadioButton(4, "Brawl"))
Dialog:add(radioGroup)
Dialog:show()
local runNormal = Dialog:getValueOf(radioGroup) == 2
local runEvent = Dialog:getValueOf(radioGroup) == 3
local runBrawl = Dialog:getValueOf(radioGroup) == 4

local gameHasStarted = false

if not (runEvent or runBrawl or runNormal) then
    Utils:alert('No mode selected, exiting...')
    return
end

hideToolbar()

while true do
    if not gameHasStarted then
        if runNormal and not Screen:existClick('battleButton.jpg', ClickParams()) then
            Utils:alert('Battle button not found, exiting...')
            break
        elseif runBrawl and not Screen:existClick('brawlButton.jpg', ClickParams()) then
            Utils:alert('Brawl button not found, exiting...')
            break
        elseif not Screen:existClick('battleButton.jpg', ClickParams()) then
            Utils:alert('Second Battle button not found, exiting...')
            break
        else
            gameHasStarted = true
        end
    elseif Screen:exist('macroCheck.jpg', FinderParams()) then
        if not bypassMacroCheck() then
            break
        end
    elseif Screen:existClick('claimButton.jpg', ClickParams()) then
        Utils:sleep(2222)
        gameHasStarted = false
    else
        Screen:existClick('connectionLostButton.jpg', ClickParams())
        Utils:toast('nothing to do, sleeping', 3000)
        Utils:sleep(5000)
    end
end
