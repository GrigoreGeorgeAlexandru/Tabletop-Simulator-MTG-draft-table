----#include <tts-tools/card-back-changer/Main>
do
local url = ""
local debounce = true 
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
function localPos(x, y, z)
    return self.positionToWorld(vector(x, y, z))
end
function getContainer(pos)
    -- TODO: Account for rotation
    local hits = Physics.cast({
        origin = pos,
        direction = {0,1,0},
        size = {1,1,1},
        type = 2,
        max_distance = 0.1
    })
    for _,o in ipairs(hits) do
        if o.hit_object.type == "Deck" or o.hit_object.type == "Card" then
            return o.hit_object
        end
    end

    return nil
end
function sleeveDeck(_, playerColor)
    local deck = getContainer(self.getPosition())

    if deck == nil or (deck.type ~= "Deck" and deck.type ~= "DeckCustom") then
        Player[playerColor].broadcast(
            "Place a deck on the sleever first.",
            {1, 0.2, 0.2}
        )
        return
    end

    -- Get the original deck data first.
    local data = deck.getData()

    if url == nil or url == "" then
        Player[playerColor].broadcast(
            "No sleeve URL set; moving the deck with its existing cardback.",
            {1, 0.6, 0.2}
        )
    else
        local success, errorMessage = pcall(updateData, data)

        if not success then
            print("[Card Sleever] Sleeve update failed: " .. tostring(errorMessage))

            Player[playerColor].broadcast(
                "Sleeving failed; moving the deck with its existing cardback.",
                {1, 0.6, 0.2}
            )

            -- Reload untouched data so partial changes are discarded.
            data = deck.getData()
        end
    end

    destroyObject(deck)

    spawnObjectData({
        data = data,
        position = localPos(0, 0, -4.5),
        rotation = self.getRotation() + Vector(0, 0, 180)
    })
end

function doNothing()
  -- print("do nothing")
end

function onLoad(save_state)

    sScale=self.getScale()
    url = save_state
    self.createInput({
        function_owner = self,
        input_function = "onInput",
        label = "Card Back Image URL",
		alignment = 3,
        value = url or "",
        position={0,-0.02,-2.7},
		scale={0.3/sScale[1],0.4/sScale[2],0.3/sScale[3]},
        color={0.1,0.1,0.1},
        font_color={1,1,1},
        width=2800,
        height=340,
        font_size=305,
    })	
    self.createButton({
	    click_function='doNothing',
        function_owner=self,
        label='',
        position={0,-0.02,-2.7},
        scale={0.3/sScale[1],0.4/sScale[2],0.3/sScale[3]},
        color={0.1,0.1,0.1,0.9},
        font_color={1,1,1},
        width=3000,
        height=750,
        font_size=500,
        tooltip='',
    })

     
    self.createButton({
    click_function = "sleeveDeck",
    function_owner = self,
    label = "Sleeve Deck",
    position={0,-0.02,-3.5},
	scale={0.3/sScale[1],0.4/sScale[2],0.3/sScale[3]},
    color={0.1,0.1,0.1},
    font_color={1,1,1},
    width=0,
    height=0,
    font_size = 500
})
self.createButton({
    click_function = 'sleeveDeck',
    function_owner = self,
    label = '',
    position={0,-0.02,-3.5},
	scale={0.3/sScale[1],0.4/sScale[2],0.3/sScale[3]},
    color={0.1,0.1,0.1,0.9},
    font_color={1,1,1},
    width = 3000,
    height = 750,
    font_size = 500
})
	
  nourl={ click_function='doNothing',
          function_owner=self,
          label='No url set',
          position={0,1.2,0},
          scale={0,0,0},
          color={0.1,0.1,0.1},
          font_color={1,0,0},
          width=0,
          height=0,
          font_size=500,
          tooltip='' }
  self.createButton(nourl)

  nourl2={ click_function='doNothing',
          function_owner=self,
          label='',
          position={0,1.2,0},
          scale={0,0,0},
          color={0.1,0.1,0.1,0.9},
          font_color={1,0,0},
          width=3000,
          height=750,
          font_size=500,
          tooltip='' }
  self.createButton(nourl2)
end



end
----#include <tts-tools/card-back-changer/Main>