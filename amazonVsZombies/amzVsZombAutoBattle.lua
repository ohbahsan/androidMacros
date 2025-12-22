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
  if not Screen:existClick('number1.jpg') then
    Utils:alert('Image One not found, exiting...')
    return false
  elseif not Screen:existClick('number2.jpg') then
    Utils:alert('Image Two not found, exiting...')
    return false
  elseif not Screen:existClick('number3.jpg') then
    Utils:alert('Image Three not found, exiting...')
    return false
  end
  return true
end

Dialog:init()
Dialog:setTitle("Run options")
Dialog:add(CheckBox(1, "Run Event"))
Dialog:add(CheckBox(2, "Run Brawl"))
Dialog:add(CheckBox(3, "Run Normal"))
Dialog:show()
local runEvent = Dialog:getValueById(1)
local runBrawl = Dialog:getValueById(2)
local runNormal = Dialog:getValueById(3)
local gameHasStarted = false

while true do
    if not gameHasStarted then
        if not Screen:existClick('battleButton.jpg', ClickParams()) then
            Utils:alert('Battle button not found, exiting...')
            break
        elseif not Screen:existClick('battleButton.jpg', ClickParams()) then
            Utils:alert('Second Battle button not found, exiting...')
            break
        else
            gameHasStarted = true
        end
    elseif Screen:exist('number1.jpg', FinderParams()) then
        if not bypassMacroCheck() then
            break
        end
    elseif Screen:existClick('claimButton.jpg', ClickParams()) then
        Utils:sleep(2222)
        gameHasStarted = false
    end
end
