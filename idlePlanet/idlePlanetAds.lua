function exitApp()
  while (true) do
    System:back()
    Utils:sleep(1000)
    if Screen:existClick('yesButton.jpg', ClickParams():setDetectionType("IMAGE")) then
      break
    end
  end
end

function longSleep(i)
  local longSleepTime = 6 * 60 * 1000 -- 6 minutes in milliseconds
  Utils:toast('Ads collected: ' .. i .. '. Long sleeping', 5000)
  Utils:sleep(longSleepTime)
end  

local intervalSleepTime = 5000
local runsBeforeExit = 4
local adsCollected = 0

while (true) do
  if Screen:existClick('adIcon.jpg', ClickParams():setDetectionType("IMAGE")) then
    Screen:click('claimButton.jpg', ClickParams():setDetectionType("IMAGE"))
    adsCollected = adsCollected + 1
    if math.fmod(adsCollected, runsBeforeExit) == 0 then
      exitApp()
    else
      longSleep(adsCollected)
    end
  elseif Screen:existClick('idlePlanetAppIcon.jpg', ClickParams():setDetectionType("IMAGE")) then
    longSleep(adsCollected)
  else
    Utils:toast('interval sleeping', 3000)
    Utils:sleep(intervalSleepTime)
  end
end
