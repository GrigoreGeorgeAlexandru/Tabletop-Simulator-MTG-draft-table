zoneTransforms = {}
players = {
        {
            color = "Yellow",
            hand = "447b48",
            stackLine = -4,
            orientation = {0.00, 180.00, 180.00},
            checkboxPos = {22.1, 0, 81.73},
            labelPos = {23.1, 0, 81.73},
            passPos = {15.6, 0, 81.73},
            
           
            buttonRot = {0, 90, 0},
            zones = {'955896','c873ca','6c66e0','4aa04b','aad9a1','b88f2a','8f26bf','b31f4a'},
            points = {25.5, 28.5, 31.5, 34.5, 37.5, 40.5, 43.5, 46.5},
            packs = {'08388e','6c2307','eaab1c'}
        },
        {
            color = "Orange",
            hand = "563d1e",
            stackLine = -4,
            orientation = {0.00, 180.00, 180.00},
            checkboxPos = {22.1, 0, 57.72},
            labelPos = {23.1, 0, 57.72},
            passPos = {15.6, 0, 57.72},
            
           
            buttonRot = {0, 90, 0},
            zones = {'814af5','416524','196c26','3266aa','5fd29a','8ac47c','3eaaa4','0a480f'},
            points = {1.5, 4.5, 7.5, 10.5, 13.4, 16.5, 19.5, 22.5},
            packs = {'222a34','99545c','d44315'}
        },
        {
            color = "Green",
            hand = "ce11a0",
            stackLine = -4,
            orientation = {0.00, 180.00, 180.00},
            checkboxPos = {22.1, 0, 33.71},
            labelPos = {23.1, 0, 33.71},
            passPos = {15.6, 0, 33.71},
            
          
            buttonRot = {0, 90, 0},
            zones = {'0cdbbc','0b8e81','6b4863','4363dc','d27761','b5fcc9','5129ee','01e1e1'},
            points = {-22.5, -19.5, -16.5, -13.5, -10.5, -7.5, -4.5, -1.5},
            packs = {'75a9dd','8fdb1e','1ff3a3'}
        },
        {
            color = "Red",
            hand = "7454b2",
            stackLine = -4,
            orientation = {0.00, 180.00, 180.00},
            checkboxPos = {22.1, 0, 9.69},
            labelPos = {23.1, 0, 9.69},
            passPos = {15.6, 0, 9.69},
            
          
            buttonRot = {0, 90, 0},
            zones = {'6c9dfc','c1adf8','721353','1a3924','e7de98','c3ca1b','c43381','112dd0'},
            points = {-46.5, -43.5, -40.5, -37.5, -34.5, -31.5, -28.5, -25.5},
            packs = {'d27e9f','006cec','7051b8'}
        },
        {
            color = "Blue",
            hand = "0d35e3",
            stackLine = 4,
            orientation = {0.00, 0.00, 180.00},
            checkboxPos = {29.9, 0, 30.24},
            labelPos = {28.9, 0, 30.24},
            passPos = {36.4, 0, 30.24},
            
            
            buttonRot = {0, 270, 0},
            zones = {'a0d5af','40bbce','630ecb','a52a56','bff411','57d3c9','4bd629','ea07a4'},
            points = {-25.5, -28.5, -31.5, -34.5, -37.5, -40.5, -43.5, -46.5},
            packs = {'25e12a','9cb996','d1ee2d'}
        },
        {
            color = "White",
            hand = "2516cf",
            stackLine = 4,
            orientation = {0.00, 0.00, 180.00},
            checkboxPos = {29.9, 0, 54.26},
            labelPos = {28.9, 0, 54.26},
            passPos = {36.4, 0, 54.26},
            
           
            buttonRot = {0, 270, 0},
            zones = {'3fb970','8fc9ec','dbf343','deafdf','0469b0','45df57','b76353','15a331'},
            points = {-1.5, -4.5, -7.5, -10.5, -13.4, -16.5, -19.5, -22.5},
            packs = {'10ed5b','99a7a8','9d06b9'}
        },
        {
            color = "Purple",
            hand = "9257be",
            stackLine = 4,
            orientation = {0.00, 0.00, 180.00},
            checkboxPos = {29.9, 0, 78.28},
            labelPos = {28.9, 0, 78.28},
            passPos = {36.4, 0, 78.28},
            
            
            buttonRot = {0, 270, 0},
            zones = {'05ca7e','aac0d0','91143f','517ba0','beefe2','db90bb','6dda99','c96c4b'},
            points = {22.5, 19.5, 16.5, 13.5, 10.5, 7.5, 4.5, 1.5},
            packs = {'922ca6','db4483','314cce'}
        },
        {
            color = "Pink",
            hand = "84665e",
            stackLine = 4,
            orientation = {0.00, 0.00, 180.00},
            checkboxPos = {29.9, 0, 102.31},
            labelPos = {28.9, 0, 102.31},
            passPos = {36.4, 0, 102.31},
           
           
            buttonRot = {0, 270, 0},
            zones = {'634a05','484615','69326e','71d5f3','cc0bff','cb3b5a','47a30a','fba1f1'},
            points = {46.5, 43.5, 40.5, 37.5, 34.5, 31.5, 28.5, 25.5},
            packs = {'a56b53','cc2fe0','04ab19'}
        }
    }
function SaveZoneTransforms()
    zoneTransforms = {}

    for _, player in ipairs(players) do
        for _, guid in ipairs(player.zones) do
            local zone = getObjectFromGUID(guid)
            if zone then
                zoneTransforms[guid] = {
                    position = zone.getPosition(),
                    rotation = zone.getRotation(),
                    scale    = zone.getScale()
                }
            end
        end
    end
end
function SetDraftZonesVisible(visible)

    for guid,data in pairs(zoneTransforms) do
        local zone = getObjectFromGUID(guid)

        if zone then
            if visible then
                zone.setPosition(data.position)
                zone.setRotation(data.rotation)
                zone.setScale(data.scale)
            else
                zone.setPosition({
                    data.position.x,
                    data.position.y - 50,
                    data.position.z
                })
            end
        end
    end

end
function onload()
    self.interactable = false
    
    
    
    activePlayers = {false, false, false, false, false, false, false, false}
    passLeft = true
    directionButtons={}
    passing = {false, false, false, false, false, false, false, false}
    shifting = {false, false, false, false, false, false, false, false}
    hand = {true, true, true, true, true, true, true, true}
    createStartButton()
    SaveZoneTransforms()
end

function createStartButton()
    self.createButton({
        click_function = 'startButtonClicked',
        function_owner = self,
        label = 'Setup Draft',
        position = {0, 0.8, 0},
        rotation = {0, -45, 0},
        width = 1800,
        height = 600,
        font_size = 300
    })
end

function startButtonClicked(thisObject, thisPlayer)
    self.clearButtons()

    activePlayers = {false, false, false, false, false, false, false, false}

    self.createButton({
        click_function = 'beginButtonClicked',
        function_owner = self,
        label = 'Begin Draft',
        position = {0, 0.8, 0},
        rotation = {0, -45, 0},
        width = 1800,
        height = 600,
        font_size = 300
    })

    for i = 1, #players do
        createCheckboxButton(i)
    end

    for i = 1, #players do
        createCheckboxLabel(i)
    end

    selectSeatedPlayers()
end

function createCheckboxButton(index)
    local p = players[index]

    self.createButton({
        click_function = 'clickCheckbox' .. index,
        function_owner = self,
        label = '',
        position = p.checkboxPos,
        rotation = p.buttonRot,
        width = 600,
        height = 600,
        font_size = 300
    })
end

function createCheckboxLabel(index)
    local p = players[index]

    self.createButton({
        click_function = 'clickCheckbox' .. index,
        function_owner = self,
        label = 'Include Player',
        position = p.labelPos,
        rotation = p.buttonRot,
        width = 1050,
        height = 300,
        font_size = 150
    })
end

function selectSeatedPlayers()
    local seats = getSeatedPlayers()

    for _, seatedColor in ipairs(seats) do
        for i, p in ipairs(players) do
            if seatedColor == p.color then
                activePlayers[i] = true
                self.editButton({index = i, label = string.char(10004)})
            end
        end
    end
end

function beginButtonClicked(thisObject, thisPlayer)
    SetDraftZonesVisible(true)
    self.clearButtons()

    self.createButton({
        click_function = 'finishButtonClicked',
        function_owner = self,
        label = 'End Draft',
        position = {0, 0.8, 0},
        rotation = {0, -45, 0},
        width = 1800,
        height = 600,
        font_size = 300
    })

    self.createButton({
        click_function = 'clickDirection',
        function_owner = self,
        label = 'Draft Direction:   LEFT',
        position = {25.75, 1, 5},
        rotation = {0, 0, 0},
        width = 5800,
        height = 800,
        font_size = 600
    })

     self.createButton({
        click_function = 'clickDirection',
        function_owner = self,
        label = 'Draft Direction:   LEFT',
        position = {25.75, 1, 106.8},
        rotation = {0, 180, 0},
        width = 5800,
        height = 800,
        font_size = 600
    })

    for i = 1, #players do
        if activePlayers[i] then
            createPassButton(i)
            
            
        else
            createDudButton()
        end
    end

    passLeft = true
end

function createPassButton(index)
    local p = players[index]

    self.createButton({
        click_function = 'clickPass' .. index,
        function_owner = self,
        label = 'Pass Pack',
        position = p.passPos,
        rotation = p.buttonRot,
        width = 2000,
        height = 600,
        font_size = 300
    })
end






function createDudButton()
    self.createButton({
        click_function = 'clickDirection',
        function_owner = self,
        label = '',
        position = {25.75, -0.2, 10},
        rotation = {0, 0, 0},
        width = 1,
        height = 0,
        font_size = 10
    })
end

function finishButtonClicked(thisObject, thisPlayer)
    SetDraftZonesVisible(false)
    self.clearButtons()
    createStartButton()
end

function clickCheckbox1(thisObject, thisPlayer) clickCheckbox(1) end
function clickCheckbox2(thisObject, thisPlayer) clickCheckbox(2) end
function clickCheckbox3(thisObject, thisPlayer) clickCheckbox(3) end
function clickCheckbox4(thisObject, thisPlayer) clickCheckbox(4) end
function clickCheckbox5(thisObject, thisPlayer) clickCheckbox(5) end
function clickCheckbox6(thisObject, thisPlayer) clickCheckbox(6) end
function clickCheckbox7(thisObject, thisPlayer) clickCheckbox(7) end
function clickCheckbox8(thisObject, thisPlayer) clickCheckbox(8) end

function clickCheckbox(index)
    activePlayers[index] = not activePlayers[index]

    local label = ''
    if activePlayers[index] then
        label = string.char(10004)
    end

    self.editButton({index = index, label = label})
end

function clickPass1(thisObject, thisPlayer) clickPass(1) end
function clickPass2(thisObject, thisPlayer) clickPass(2) end
function clickPass3(thisObject, thisPlayer) clickPass(3) end
function clickPass4(thisObject, thisPlayer) clickPass(4) end
function clickPass5(thisObject, thisPlayer) clickPass(5) end
function clickPass6(thisObject, thisPlayer) clickPass(6) end
function clickPass7(thisObject, thisPlayer) clickPass(7) end
function clickPass8(thisObject, thisPlayer) clickPass(8) end





function clickDirection(thisObject, thisPlayer)
    passLeft = not passLeft

    local label

    if passLeft then
        label = "Draft Direction:   LEFT"
    else
        label = "Draft Direction: RIGHT"
    end

    self.editButton({index = 1, label = label})
    self.editButton({index = 2, label = label})
    hand = {true, true, true, true, true, true, true, true}
    
end



function getNextPlayer(player)
    local step = 1

    if not passLeft then
        step = -1
    end

    local nextPlayer = player

    for i = 1, #players do
        nextPlayer = nextPlayer + step

        if nextPlayer > #players then
            nextPlayer = 1
        elseif nextPlayer < 1 then
            nextPlayer = #players
        end

        if activePlayers[nextPlayer] then
            return nextPlayer
        end
    end

    return player
end

function getDeck(zoneID)
    local zone = getObjectFromGUID(zoneID)

    if zone == nil then
        return -1
    end

    local objects = zone.getObjects()

    for _, obj in ipairs(objects) do
        if obj.tag == 'Deck' or obj.tag == 'Card' then
            return obj
        end
    end

    return -1
end

function Dud(tbl)
    
end

function clickPass(index)

    -- Prevent double clicking while this player is already passing
    if passing[index] then
        return
    end

    passing[index] = true


    --broadcastToAll("1 passing")
    local nextPlayer = getNextPlayer(index)
    
        passHand({index, nextPlayer}) 
        --broadcastToAll("2 passing")
        finishDrawing({index})
        if clickTake(index) == 0 then
            finishDrawing({index})
        end
        Wait.frames( function()shift({nextPlayer})
            finishShifting({nextPlayer})
            --broadcastToAll("3 passing")
            Wait.frames( function()
                
                clickTake(nextPlayer)
                finishPassing({index})
               -- broadcastToAll("finish passing")
                    
                        
                    
                
             end,10)
            
        
        
        end,10)
    
    

    
    --CreateOneshotTimer('shift', 0.0, {nextPlayer})
    --CreateOneshotTimer('passHand', 0.1, {index, nextPlayer})
    --CreateOneshotTimer('shift', 0.3, {nextPlayer})
    
    --CreateOneshotTimer('finishPassing', 0.5, {index})
end

function clickTake(index)

    --broadcastToAll("1 taking")
    

    
    if  drawNext({index}) == 1 then
        --broadcastToAll("good finish taking")
        Wait.frames(function()shift({index})   
        finishShifting({index})end,10)
        return 1
    end
    
    --broadcastToAll("bad finish taking") 
    return 0
    --CreateOneshotTimer('shift', 0.2, {index})
    --CreateOneshotTimer('drawNext', 0.1, {index})
    --CreateOneshotTimer('shift', 0.2, {index})
end



function CreateOneshotTimer(fcnName, delay, tbl)
    Timer.create({
        identifier = fcnName .. tostring(Time.time) .. tostring(math.random()),
        function_name = fcnName,
        parameters = tbl,
        function_owner = self,
        delay = delay,
        repetitions = 1
    })
end


function getStackPosition(playerIndex, slotIndex, height)
    local zone = getObjectFromGUID(players[playerIndex].zones[slotIndex])

    if zone == nil then
        return nil
    end

    local pos = zone.getPosition()

    return {
        x = pos.x,
        y = height,
        z = pos.z
    }
end


function shift(tbl)

    if shifting[tbl[1]] then
        return 0
    end
    
    shifting[tbl[1]] = true
    --broadcastToAll("START SHIFTING "..tbl[1]) 
    local player = tbl

    if type(player) == 'table' then
        player = player[1]
    end

    local p = players[player]
    local decks = {}

    for i = 1, 8 do
        decks[i] = getDeck(p.zones[i])
    end

    local headPos = 1

    while type(decks[headPos]) ~= 'number' and headPos < 8 do
        headPos = headPos + 1
    end

    local searchPos = headPos

    while searchPos < 8 do
        searchPos = searchPos + 1

        if type(decks[searchPos]) ~= 'number' then
			local targetPos = getStackPosition(player, headPos, 1)

			if targetPos ~= nil then
			decks[searchPos].setPosition(targetPos)
			end

            decks[searchPos].setRotation(p.orientation)

            decks[headPos] = decks[searchPos]
            decks[searchPos] = -1
            headPos = headPos + 1
        end
    end
    
    --broadcastToAll("END SHIFTING "..tbl[1]) 
    return 1
end

function passHand(tbl)
    local index = tbl[1]
    local nextPlayer = tbl[2]
    local nextP = players[nextPlayer]
    local handZone = getObjectFromGUID(players[index].hand)

    if handZone == nil then
        return
    end

    for _, obj in pairs(handZone.getObjects()) do
        if obj.tag == 'Card' then
			local targetPos = getStackPosition(nextPlayer, 8, 1)

			if targetPos ~= nil then
				obj.setPosition(targetPos)
			end

            obj.setRotation(nextP.orientation)
        end
    end
   
    return 1
end

function drawNext(tbl)
    
    if hand[tbl[1]] then
        return 0
    end

    hand[tbl[1]] = true


    local index = tbl[1]
    local p = players[index]
    local deck = getDeck(p.zones[1])

    if type(deck) ~= 'number' then
        local targetPos = getStackPosition(index, 1, 20)

		if targetPos ~= nil then
			deck.setPosition(targetPos)
		end

        if deck.tag == 'Deck' then
            deck.deal(deck.getQuantity(), p.color)
            
        elseif deck.tag == 'Card' then
            deck.deal(1, p.color)
           
        end
    
    else 
        --broadcastToAll("EMPTY DECK")
        return 0

    end
    --broadcastToAll("FULL DECK")
    return 1
end

function finishPassing(tbl)

    local index = tbl[1]

    passing[index] = false

    return 1

end

function finishShifting(tbl)

    local index = tbl[1]

    shifting[index] = false

    return 1

end

function finishDrawing(tbl)

    local index = tbl[1]

    hand[index] = false

    return 1

end