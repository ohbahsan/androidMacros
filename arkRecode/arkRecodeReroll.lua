function waitClick(templateName, sleepTime, maxLoops)
    sleepTime = sleepTime or 500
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


while (true) do
  if Region(1482,25,84,81):existClick('fastForward.jpg') then
    waitClick('confirmButton.jpg')
  elseif Screen:existClick('selectTeam.jpg') then
    waitClick('startBattle.jpg')
  elseif Screen:exist('stageClear.jpg') then
    Utils:sleep(1000)
    Screen:click('stageClear.jpg')
    Utils:sleep(1000)
    if Screen:exist('upgradeText.jpg') then
        Screen:click('upgradeText.jpg')
        waitClick('tapToClose.jpg', 500, 2)
    else
        waitClick('tapToClose.jpg')
        Utils:sleep(1000)
        Screen:click(Point(1398, 799))
    end
  else
    Screen:existClick('skipTutorial.jpg')
  end
  Utils:sleep(2000)
end
