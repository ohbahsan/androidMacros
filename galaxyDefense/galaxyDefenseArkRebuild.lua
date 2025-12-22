local options = {
  { -- tesla, lightning, drone
    ['electric enhancement'] = 5,
    ['swarm assault'] = 3,
    ['electro acceleration'] = 4,
    ['field suppression'] = 5,
    ['field expansion'] = 1,
    ['energy surge'] = 5,
    ['projectile fission'] = 3,
    ['electro-wasps'] = 3,
    ['electro boost'] = 3,
    ['chain expansion'] = 4,
  },
  { -- laser, lightning, drone
    ['swarm assault'] = 3,
    ['field suppression'] = 5,
    ['field expansion'] = 1,
    ['energy surge'] = 5,
    ['projectile fission'] = 2,
    ['damage increase'] = 4,
    ['stacking damage'] = 4,
    ['refraction pull'] = 4
  },
  { -- fire only
    ['flame trail'] = 3,
    ['mini drones'] = 3,
    ['duration extension'] = 3,
    ['blazing trail'] = 3,
    ['chain expansion'] = 1,
    ['lightning trail'] = 2
  },
  { -- electric only
    ['electric enhancement'] = 9,
    ['electro acceleration'] = 4,
    ['cooperative beam'] = 1,
    ['projectile fission'] = 3,
    ['enhanced matrix'] = 3,
    ['electro boost'] = 3,
    ['chain expansion'] = 4,
    ['lightning boost'] = 2,
    -- hive-speficic
    ['electro-wasps'] = 3,
    ['swarm echo'] = 1,
    ['rapid barrage'] = 1,
    ['contact pulse'] = 2,
    ['amplified pulse'] = 5,
    -- laser-speficic
    ['damage increase'] = 1
  },
  { -- wheeel + aeroblast
    ['flame trail'] = 3,
    ['mini drones'] = 3,
    ['duration extension'] = 3,
    ['blazing trail'] = 3
  }
}

local mustHaveCards = {
  ['life erosion'] = 99,
  ['teleport damage'] = 99,
  ['random disturbance'] = 99,
  ['lightning paralysis'] = 99,
  ['swarm fury'] = 99,
  ['extra barrage'] = 99,
  ['trap matrix'] = 99
}

function waitClick(templateName, sleepTime, maxLoops)
    sleepTime = sleepTime or 500
    local infiniteLoopBreaker = 0
    local sleepTimeInSeconds = sleepTime / 1000

    maxLoops = maxLoops or 10
    while infiniteLoopBreaker < maxLoops do
        if Screen:existClick(templateName, ClickParams():setScore(0.9)) then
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

function isBannedCard(text)
  local banList = {'impact bullet', 'charge expansion',
    'random disturbance', 'refraction pull', 'impact enhancement'}
  for _, cardName in ipairs(banList) do
    if text == cardName then
      return true
    end
  end
  return false
end

function prettifyText(text)
    if text == nil then
        return ""
    end
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "%s+", " ") -- normalize spaces
    text = string.lower(text)
    return text
end

function getAllOptions()
  local o = {}

  o[1] = prettifyText(Region(29, 524, 198, 42):getText())
  o[2] = prettifyText(Region(261, 524, 198, 42):getText())
  o[3] = prettifyText(Region(492, 524, 198, 42):getText())
  return o
end

function pickCard(cardList, mustHaveList)
  local i = 1
  local bestChoiceRank = 0
  local bestChoice = 0
  local availableOptions

  while (i <= 3) do
    if i == 1 then
      Utils:sleep(500)
      availableOptions = getAllOptions()
    end

    local optionName = availableOptions[i]

    if optionName == nil or optionName == '' then
      Utils:alert('NOT FOUND OPTION')
      return -1

    elseif mustHaveList[optionName] ~= nil then
      bestChoiceRank = mustHaveList[optionName]
      bestChoice = i
    elseif (cardList[optionName] ~= nil and cardList[optionName] > bestChoiceRank) then
      bestChoiceRank = cardList[optionName]
      bestChoice = i
    end
    if (i == 3) then
      if bestChoice > 0 then
        Screen:click(129 + (232 * (bestChoice - 1)), 636)
        Utils:toast('Choosing must-have option: ' .. bestChoice, 5000)
        Utils:sleep(2000)
        return bestChoice
      elseif Screen:existClick('refreshButton.jpg', ClickParams()) then
        i = 1
        bestChoiceRank = 0
        bestChoice = 0
      else
        -- if nothing to choose, just pick the first non-banned card
        local j = 1
        while (j <= 2) do
          if not isBannedCard(availableOptions[j]) then
            break
          end
          j = j + 1
        end
        Screen:click(123 + (232 * (j - 1)), 636, ClickParams())
        Utils:toast('Nothing found for "' .. availableOptions[1] .. '","' .. availableOptions[2] .. '","' .. availableOptions[3] .. '" choose option ' .. j, 5000)
        return 0
      end
    else
      i = i + 1
    end
  end
  return 0
end

function hideToolbar()
  Screen:click('minimizeToolbar.jpg', ClickParams():setScore(0.9))
end

function restartGame()
  Utils:sleep(4000)
  Screen:click(57, 60)
  waitClick('quitButton.jpg')
  waitClick('confirmButton.jpg')
end

local iterations = 0
local gameStart = false

hideToolbar()

Dialog:init()
Dialog:setTitle("Run options")
Dialog:add(Row())
Dialog:add(CheckBox(1, "Must have cards required"))
Dialog:show()
local doMustHave = Dialog:getValueById(1)

while (true) do
  if Screen:existClick('retryButton.jpg', ClickParams():setScore(0.9)) or Screen:existClick('nextButton.jpg', ClickParams():setScore(0.9)) then
    iterations = iterations + 1
    gameStart = true
    Utils:toast('Iteration #' .. iterations, 5000)
  elseif Screen:find('selectTemporaryCard.jpg', FinderParams()) then
    if gameStart and doMustHave then
      gameStart = false
      if pickCard({}, mustHaveCards) == 0 then
        restartGame()
      end
    else
      pickCard(options[1], mustHaveCards)
    end
  else
    Utils:toast('nothing, sleeping')
  end
  Utils:sleep(5000)
end
