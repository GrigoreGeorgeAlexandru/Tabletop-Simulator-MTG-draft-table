function onLoad()
    local zoneGUID = "1cf7b5"

    zone = getObjectFromGUID(zoneGUID)
    if not zone then
        print("Couldn't find zone: " .. zoneGUID)
        return
    end

    self.setPosition({0, 0.05, 0})
    self.setRotation({0, 0, 0})
    self.setInvisibleTo({"White", "Yellow", "Blue", "Green", "Orange", "Purple", "Pink"})
    self.setColorTint({1,1,1,0})
    self.setLock(true)
    self.setScale({1,1,1})
    self.interactable = false

    self.createButton({
        label = "",
        click_function = "updateCardCount",
        function_owner = self,
        position = {36,-1,-33.5},
        rotation = {0,180,0},
        width = 0,
        height = 0,
        font_size = 1000,
        font_color = {1,1,1,1},
    })

    Wait.time(updateCardCount, 0.15, -1)
end

function updateCardCount()
    local ncards = 0

    for _, obj in ipairs(zone.getObjects()) do
        if obj.tag == "Card" then
            ncards = ncards + 1
        elseif obj.tag == "Deck" then
            ncards = ncards + obj.getQuantity()
        end
    end

    local label = ""
    if ncards > 0 then
        label = ncards .. (ncards == 1 and " card" or " cards")
    end

    self.editButton({
        index = 0,
        label = label
    })
end