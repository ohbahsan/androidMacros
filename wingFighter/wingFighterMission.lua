local chestTab = Point(108, 166)
local chestScreen = Point(72, 1211)
local iteration = 1
local buffChoice
local critActivated = false

function chooseBuffOption()
  local match = nil
  local buffPriority = {'Maingun', 'Missile', 'Magnet', 'Attack', 'HP'}
  for i = 1, #buffPriority do
    match = Region(12,383,694,77):find(buffPriority[i], FinderParams():setDetectionType("TEXT"))
    if match then 
      Utils:toast('Buff found:' .. buffPriority[i], 6000)
      return match
    end
  end
  if not critActivated then
    match = Region(12,383,694,77):find('Crit', FinderParams():setDetectionType("TEXT"))
    if match then critActivated = true end
  end
  return match
end

function getMacroIdFromName(name)
  local macros = Macro:getList()
  for i = 1, #macros do
    if macros[i]:getName() == name then
      return macros[i]:getId()
    end
  end
  return nil
end

function hideToolbar()
  Screen:click('minimizeToolbar.jpg', ClickParams():setScore(0.9))
end

function scrollToBottom()
  for  i = 1, 3 do
    Screen:swipe({ SwipePoint(360,1058, 5, 1000),SwipePoint(360,10, 5, 100)})
  end
end

function scrollDownOnceForTask()
  Screen:swipe({ SwipePoint(351, 899, 50, 1000),SwipePoint(351, 328, 50, 1000)})
end

function scrollToTop()
  for  i = 1, 3 do
    Screen:swipe({ SwipePoint(351, 328, 5, 2000),SwipePoint(351, 1199, 5, 200)})
  end
end

function goToBattleScreen()
  local battleScreen = Point(363, 1213)

  while Screen:existClick((Screen:find('backButton.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams()) do
    Utils:sleep(1000)
  end
  Screen:click(battleScreen)
  Utils:sleep(1000)
end

function checkForFreeGift()
  goToBattleScreen()

  if Region(78,1150,58,58):exist('alertIcon.jpg', FinderParams():setDetectionType("IMAGE")) then
    Screen:click(chestScreen)
    Screen:click(chestTab)
    scrollToBottom()
    Utils:sleep(1000)
    if Screen:exist('freeButton.jpg', FinderParams():setDetectionType("IMAGE")) then
      Screen:click((Screen:find('freeButton.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
      Utils:sleep(5000)
      goToBattleScreen()
    end
  end
end

function runFighterMission(startMidRun)
  local middleChoice = Point(360,639)
  local confirmPoint = Point(460,1167)
  local bypassEnergyCheck = startMidRun

  if not bypassEnergyCheck then
    bypassEnergyCheck = false
    local energyText = Region(139, 89, 99, 40):getText()
    if energyText == nil or string.len(energyText) == 0 then
      Utils:toast('No energy text found, exiting', 5000)
      return false
    end

    local remainingEnergy = tonumber(string.sub(energyText, 1, string.find(energyText, '/') - 1))
    if remainingEnergy < 5 then
      return false
    end

    Utils:toast('Iteration: ' .. iteration .. ', Remaining Energy: ' .. remainingEnergy, 10000)

    -- start Mission
    goToBattleScreen()
    Screen:click((Screen:find('startMission.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())

    -- wait for weapon choice
    Screen:wait('chooseYourSkill.jpg', 30000, FinderParams():setDetectionType("IMAGE"))
    Screen:click(middleChoice)
    Utils:sleep(500)
    Screen:click(confirmPoint)
    Utils:sleep(500)
    -- start mission
    Screen:click(confirmPoint)
  end

  -- main loop
  while (true) do
    Utils:sleep(500)
    if Screen:exist('battleSkills.jpg', FinderParams():setDetectionType("IMAGE")) then
      buffChoice = chooseBuffOption()
      if not buffChoice then
        buffChoice = middleChoice
      end
      Screen:click(buffChoice, ClickParams():setOffset(35, 100))
      Utils:sleep(500)
      Screen:click(confirmPoint)
      Utils:sleep(500)
      if Screen:exist('battleSkills.jpg') then
        Utils:alert('Confirm button not found ' .. buffChoice:getMiddlePoint():getX() .. ',' .. buffChoice:getMiddlePoint():getY())
        return false
      end
      if Screen:exist('doubleUpgrade.jpg', FinderParams():setDetectionType("IMAGE")) then
        Screen:click(366,1053)
      end
    elseif Screen:exist('parkedInsideMothership.jpg', FinderParams():setDetectionType("IMAGE")) then
      Screen:click(193,603)
      Utils:sleep(500)
      Screen:click(218,945)
    elseif Screen:exist('watchAd.jpg', FinderParams():setDetectionType("IMAGE")) then
      Screen:click((Screen:find('watchAd.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
    elseif Screen:exist('backFinished.jpg', FinderParams():setDetectionType("IMAGE")) then
      Screen:click((Screen:find('backFinished.jpg', FinderParams():setDetectionType("IMAGE"))), ClickParams())
      break
    end
  end
end

Dialog:init()
Dialog:setTitle("Run options")
Dialog:add(Row())
Dialog:add(CheckBox(1, "Run missions"))
Dialog:add(EditText(4, "Number of Runs"))
Dialog:add(Column())
Dialog:add(CheckBox(6, "Start mid-run "))
Dialog:add(CheckBox(2, "Check for Diamonds"))
Dialog:add(CheckBox(3, "Run Tasks"))
Dialog:add(EditText(5, "Pause between runs (seconds)"))
Dialog:show()
local doRunMissions = Dialog:getValueById(1)
local doCheckDiamonds = Dialog:getValueById(2)
local doRunTasks = Dialog:getValueById(3)
local maxIterations = Dialog:getValueById(4)
local pauseBetweenRuns = Dialog:getValueById(5)
local startMidRun = Dialog:getValueById(6)

if string.len(maxIterations) == 0 then
  maxIterations = 0
else
  maxIterations = tonumber(maxIterations)
end
if string.len(pauseBetweenRuns) == 0 then
  pauseBetweenRuns = 30000 -- pause for 30 seconds by default
else
  pauseBetweenRuns = tonumber(pauseBetweenRuns) * 1000
end

if not (doRunMissions or doCheckDiamonds or doRunTasks) then
  Utils:alert('No tasks selected, exiting script')
  return
end

hideToolbar()

while true do
  --Macro(getMacroIdFromName("checkDiamonds")):executeCode()
  if doRunMissions and (maxIterations == 0 or iteration <= maxIterations) then
    runFighterMission(startMidRun)
    if startMidRun then
      startMidRun = false
      iteration = 1
    end
    iteration = iteration + 1
  end
  Utils:sleep(pauseBetweenRuns)
end
