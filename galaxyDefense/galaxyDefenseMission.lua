local levelUpOptions
local extraChanceOptions
local optionToChoose = 0
local currentOptionValue = 0
local availableOptions = {}
local allChoices = {}
-- Disruption Drone
allChoices['disruption drone'] = 20
allChoices['field amplification'] = 5
allChoices['field expansion'] = 5
allChoices['field duration'] = 10
allChoices['random disturbance'] = 1
allChoices['stasis field'] = 7
allChoices['disruption force'] = 7
allChoices['final blast'] = 3
allChoices['disruption burst'] = 5
allChoices['quick cooldown'] = 10
-- Guardian
allChoices['volley shot'] = 3
allChoices['piercing bullet'] = 1
allChoices['bullets boost'] = 3
allChoices['bullet explosion'] = 1
allChoices['splitting bullet'] = 3
allChoices['charge activation'] = 1
allChoices['quick charge'] = 5
allChoices['shotgun evolution'] = 6
allChoices['flame bullet'] = 3
-- Aeroblast
allChoices['aeroblast'] = 20
allChoices['powerful blast'] = 5
allChoices['multiple blast'] = 7
allChoices['impact enhancement'] = 5
allChoices['floating mine'] = 7
allChoices['shotgun barrage'] = 7
allChoices['massive explosion'] = 5
allChoices['central blast'] = 7
-- Sky Guard
allChoices['volley missile'] = 7
allChoices['explosion spread'] = 4
allChoices['impact reinforcement'] = 7
allChoices['ignition'] = 7
allChoices['sky guard boost'] = 5
allChoices['burning area'] = 7
allChoices['chain reaction'] = 7
allChoices['impact multiplier'] = 6
allChoices['missle amplification'] = 7
-- Beam
allChoices['beam'] = 20
allChoices['beam reflection'] = 8
allChoices['stable energy'] = 7
allChoices['high-energy pulse'] = 4
allChoices['beam amplification'] = 5
allChoices['multi-strike'] = 9
allChoices['energy surge'] = 8
allChoices['additional sweep'] = 8
allChoices['small beam'] = 7
allChoices['energy overload'] = 7
allChoices['vulnerable beam'] = 7
allChoices['tear explosion'] = 7
-- Laser
allChoices['laser'] = 0
-- Firewheel Drone
allChoices['firewheel drone'] = 0
-- Thunderbolt
allChoices['thunderbolt'] = 0
allChoices['lightning boost'] = 4
-- Hive
allChoices['hive'] = 0

function prettifyText(text)
    if text == nil then
        return ""
    end
    text = string.gsub(text, "%s+$", "")
    text = string.gsub(text, "%s+", " ") -- normalize spaces
    text = string.lower(text)
    return text
end

while (true) do
    if Screen:existClick('backButton.jpg') then
        break
    end

    levelUpOptions = prettifyText(Region(236,777,117,46):getText())
    extraChanceOptions = prettifyText(Region(241,850,54,38):getText())

    if extraChanceOptions == 'card' then
        Screen:click(124, 448)
        Utils:sleep(500)
        Screen:click(270, 448)
        Utils:sleep(500)
        Screen:click(430, 448)
        Utils:sleep(500)
        Screen:click(197, 699)
        Utils:sleep(500)
        Screen:click(352, 699)
        Utils:sleep(500)
        Screen:click(270, 865)
        Utils:sleep(5500)
    elseif levelUpOptions ~= 'refresh' then
        Utils:toast('Sleeping', 1000)
        goto continue
    end

    availableOptions[1] = prettifyText(Region(23, 392, 148, 32):getText())
    availableOptions[2] = prettifyText(Region(196, 392, 148, 32):getText())
    availableOptions[3] = prettifyText(Region(374, 392, 148, 32):getText())

    for i = 1, 3 do
        local optionName = availableOptions[i]

        if allChoices[optionName] ~= nil then
            if allChoices[optionName] > currentOptionValue then
                optionToChoose = i
                currentOptionValue = allChoices[optionName]
            end
        else
            Utils:alert('option ' .. i .. ':' .. optionName)
            return
        end
    end

    if optionToChoose == 0 then
        optionToChoose = 1
    end

    Screen:click(120 + ((optionToChoose - 1) * 155), 518)
    Utils:toast('Choosing option:' .. availableOptions[optionToChoose] .. ' with a score of ' .. currentOptionValue, 5000)

    optionToChoose = 0
    currentOptionValue = 0

    ::continue::
    Utils:sleep(3000)
end
