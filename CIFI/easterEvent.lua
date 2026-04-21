function hideToolbar()
  Screen:click('minimizeToolbar.jpg', ClickParams():setScore(0.9))
end

local eggs = {'ap', 'mp','shards','cells','ap','rp'}
hideToolbar()

while true do
    local clicked = 0
    for index, value in ipairs(eggs) do
        if Screen:existClick(value .. 'Egg.jpg', ClickParams()) then
            clicked = clicked + 1
        end
    end
    Utils:toast('sleeping, clicked ' .. clicked)
    Utils:sleep(1000)
end
