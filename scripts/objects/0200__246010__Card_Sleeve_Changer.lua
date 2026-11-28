----#include <tts-tools/card-back-changer/Main>
do
local url = ""

function onInput(obj, color, input)
    url = input
end

function updateCustomDeckField(data)
    if not data.CustomDeck then
        error("Object is not a custom card/deck")
    end

    for _,entry in pairs(data.CustomDeck) do
        entry.BackURL = url
    end
end

function updateData(data)
    if data.Name == "Card" or data.Name == "CardCustom" then
        updateCustomDeckField(data)
    elseif data.Name == "Deck" or data.Name == "DeckCustom" then
        updateCustomDeckField(data)

        for _,cardData in pairs(data.ContainedObjects) do
            updateCustomDeckField(cardData)
        end
    else
        error("Invalid object of type " .. tostring(data.Name))
    end
end

function onObjectEnterContainer(container, object)
    if container == self then
        if url == nil or url == "" then
            error("No url set")
        end

        local data = object.getData()
        updateData(data)

        -- Local-space offset from the sleever.
        -- Negative Z = directly in front of the object.
        local pos = self.positionToWorld(Vector(0, 0, -4.5))

        spawnObjectData({
            data = data,
            position = pos,
            rotation = self.getRotation(),
        })
    end
end
function onLoad(save_state)
    url = save_state
    self.createInput({
        function_owner = self,
        input_function = "onInput",
        label = "Enter the URL of your sleeve here",
        value = url or "",
        position = Vector(0, 3, -1.8),
        width = 1800,
        height = 150
    })
end



end
----#include <tts-tools/card-back-changer/Main>