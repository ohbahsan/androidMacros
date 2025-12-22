local recruitAgainButton = Point(1177, 802)
local confirmButton = Point(996, 543)
local nextPageButton = Point(1330, 800)
local cancelButton = Point(582, 545)
local iterations = 0

while (true) do
  if Screen:exist('recruitAgainButton.jpg') then
    if Screen:find('Celeste', FinderParams():setDetectionType("TEXT")) and Screen:find('Joyce', FinderParams():setDetectionType("TEXT")) then
        Utils:alert('found both!')
        return
    else
        iterations = iterations + 1
        Utils:toast('not found on try #' .. iterations .. ', trying again', 3000)
        Utils:sleep(1000)
        Screen:click(recruitAgainButton)
        for i = 1, 7 do
            Screen:click(confirmButton)
            Utils:sleep(100)
        end
        for i = 1, 30 do
            Screen:click(nextPageButton)
        end
        Screen:click(cancelButton)
        Screen:click(cancelButton)
    end
  end
end
