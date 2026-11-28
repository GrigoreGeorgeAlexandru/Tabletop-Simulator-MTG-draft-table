local OUTPUT_OFFSET = {0, 0, -4.5}

function localPos(x, y, z)
    return self.positionToWorld(vector(x, y, z))
end

function getContainer(pos)
    local hits = Physics.cast({
        origin = pos,
        direction = {0,1,0},
        size = {1,1,1},
        type = 2,
        max_distance = 0.1
    })

    for _, hit in ipairs(hits) do
        local obj = hit.hit_object
        if obj.type == "Deck" or obj.type == "Card" then
            return obj
        end
    end

    return nil
end

local function copyBackToFace(customDeck)
    if not customDeck then return end

    for _, entry in pairs(customDeck) do
        if entry.BackURL and entry.BackURL ~= "" then
            entry.FaceURL = entry.BackURL
        end
    end
end

function convertDeck(_, playerColor)

    local deck = getContainer(self.getPosition())

    if deck == nil then
        Player[playerColor].broadcast("Place a deck on the object first.", {1,0.2,0.2})
        return
    end

    if deck.type ~= "Deck" and deck.type ~= "Card" then
        Player[playerColor].broadcast("Only custom decks/cards are supported.", {1,0.2,0.2})
        return
    end

    local data = deck.getData()

    if data.Name == "Deck" then

        copyBackToFace(data.CustomDeck)

        for _, card in ipairs(data.ContainedObjects or {}) do
            copyBackToFace(card.CustomDeck)
        end

    elseif data.Name == "Card" or data.Name == "CardCustom" then

        copyBackToFace(data.CustomDeck)

    else
        Player[playerColor].broadcast("This isn't a custom deck.", {1,0.2,0.2})
        return
    end

    destroyObject(deck)

    spawnObjectData({
        data = data,
        position = localPos(
            OUTPUT_OFFSET[1],
            OUTPUT_OFFSET[2],
            OUTPUT_OFFSET[3]
        ),
        rotation = self.getRotation() + Vector(0,0,180)
    })
end

function onLoad()

    local s = self.getScale()

    self.createButton({
        click_function = "convertDeck",
        function_owner = self,
        label = "Copy Backs\n→ Faces",
        position = {0,-0.02,-2.7},
        scale = {0.3/s.x,0.4/s.y,0.3/s.z},
        width = 3000,
        height = 750,
        font_size = 420,
        color = {0.1,0.1,0.1},
        font_color = {1,1,1}
    })

end