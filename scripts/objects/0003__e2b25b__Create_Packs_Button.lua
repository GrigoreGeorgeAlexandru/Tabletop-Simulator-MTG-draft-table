function onload()
    self.interactable = false;
  math.randomseed(os.time())

  local cube_parameters = {
      click_function='cubeButtonClicked', function_owner=self, label='Cube',
      position={0,0.8,0}, rotation={0,0,0}, width=800, height=600, font_size=300
  }
  self.createButton(cube_parameters)

  local box_parameters = {
      click_function='boxButtonClicked', function_owner=self, label='Box',
      position={0,0.8,2}, rotation={0,0,0}, width=800, height=600, font_size=300
  }
  self.createButton(box_parameters)
end

function cubeButtonClicked(thisObject, thisPlayer)
    startLuaCoroutine(self, 'createCube')
end
function boxButtonClicked(thisObject, thisPlayer)
    startLuaCoroutine(self, 'createBox')
end

function findDeck(index)
    result = 0
    zone = getObjectFromGUID(index)
    if zone ~= nil then
        deck = zone.getObjects()
    else
        result = -1
    end

    if result == 0 then
        if #deck == 1 then
            if (deck[1]).tag == "Deck" then
                 result = deck[1]
            else
                result = -1
            end
        else
            result = -1
        end
    end

    return result
end

function getQuantity(index)
	    counter = getObjectFromGUID(index)
    if counter ~= nil then
        return counter.getValue()
    else
        return 0
    end
end

function fetchPairs()
    deck_zones={'36be9e','033a7c','283721','85975c','9fe087','50a437','af3888','e21e9f','4b6892','f5ebfe','0c28b4','d684fa','8dfc86','43c8af','f130f4'}
 deck_counters={'6bfc1c','0a3dee','972372','3abeaa','28c8fb','f996ff','4ead6b','cd25b6','47fa36','a8275f','a034df','ffd6a7','e2e2a6','5fa745','17e20b'}
     deckPairs={}

    for i=1,#deck_zones,1 do
        thisDeck = findDeck(deck_zones[i])
        thisValue = getQuantity(deck_counters[i])
		
        if thisDeck == -1 then
        else
            if thisValue == 0 then
			
			else
				table.insert(deckPairs,{thisDeck,thisValue})
			end
        end
    end

    return deckPairs	
end

function createCube()
    packPoints={{-73,  -15},{-68.5,  -15},{-64,  -15},
                {-73,-12.5},{-68.5,-12.5},{-64,-12.5},
                {-73,  -10},{-68.5,  -10},{-64,  -10},
                {-73, -7.5},{-68.5, -7.5},{-64, -7.5},
                {-73,   -5},{-68.5,   -5},{-64,   -5},
                {-73, -2.5},{-68.5, -2.5},{-64, -2.5},
                {-73,  2.5},{-68.5,  2.5},{-64,  2.5},
                {-73,    5},{-68.5,    5},{-64,    5},
                {-73,  7.5},{-68.5,  7.5},{-64,  7.5},
                {-73,   10},{-68.5,   10},{-64,   10},
                {-73, 12.5},{-68.5, 12.5},{-64, 12.5},
                {-73,   15},{-68.5,   15},{-64,   15}}

    deckPairs = fetchPairs()
    
    params = {}

    maximumPacks = #(deckPairs[1][1].getObjects()) / deckPairs[1][2]
    localMaximum = 999
    for i=1,#deckPairs,1 do
        localMaximum = math.floor(#(deckPairs[i][1].getObjects()) / deckPairs[i][2])
        if (localMaximum < maximumPacks) then 
            maximumPacks = localMaximum
        end
    end

    for i=1,#deckPairs,1 do
        if (deckPairs[i][1].is_face_down == false) then 
            deckPairs[i][1].flip()
        end
        deckPairs[i][1].shuffle()
    end
    for i=1,#deckPairs,1 do
        while (deckPairs[i][1].resting == false) do
            coroutine.yield(0)
        end
    end
    for i=1,#deckPairs,1 do
        if (deckPairs[i][1].getLock() == false) then 
            deckPairs[i][1].setLock(true)
        end
    end

    startingPackPosition = 1
    if (maximumPacks <= 30) then
        startingPackPosition = 4
    end    
    if (maximumPacks <= 24) then
        startingPackPosition = 7
    end    
    if (maximumPacks <= 18) then
        startingPackPosition = 10
    end     
    if (maximumPacks <= 12) then
        startingPackPosition = 13
    end    
    if (maximumPacks <= 6) then
        startingPackPosition = 16
    end    


    for i=1,#deckPairs,1 do
        for j=startingPackPosition,#packPoints,1 do
            if (j > (maximumPacks + startingPackPosition - 1)) then
            else
                for l=1,deckPairs[i][2],1 do
                    params.position = {packPoints[j][1], 3, packPoints[j][2]}
                    deckPairs[i][1].takeObject(params)
                    coroutine.yield(0)
                end
            end
        end
    end

    for i=1,#deckPairs,1 do
        deckPairs[i][1].setLock(false)
    end

    return 1
end


function createBox()
    packPoints={{-73,  -15},{-68.5,  -15},{-64,  -15},
                {-73,-12.5},{-68.5,-12.5},{-64,-12.5},
                {-73,  -10},{-68.5,  -10},{-64,  -10},
                {-73, -7.5},{-68.5, -7.5},{-64, -7.5},
                {-73,   -5},{-68.5,   -5},{-64,   -5},
                {-73, -2.5},{-68.5, -2.5},{-64, -2.5},
                {-73,  2.5},{-68.5,  2.5},{-64,  2.5},
                {-73,    5},{-68.5,    5},{-64,    5},
                {-73,  7.5},{-68.5,  7.5},{-64,  7.5},
                {-73,   10},{-68.5,   10},{-64,   10},
                {-73, 12.5},{-68.5, 12.5},{-64, 12.5},
                {-73,   15},{-68.5,   15},{-64,   15}}

    deckPairs = fetchPairs()
    
    params = {}

    for i=1,#deckPairs,1 do
        if (deckPairs[i][1].is_face_down == false) then 
            deckPairs[i][1].flip()
        end
    end
    for i=1,#deckPairs,1 do
        while (deckPairs[i][1].resting == false) do
            coroutine.yield(0)
        end
    end
    for i=1,#deckPairs,1 do
        if (deckPairs[i][1].getLock() == false) then 
            deckPairs[i][1].setLock(true)
        end
    end
    coroutine.yield(0)

    for i=1,#deckPairs,1 do
        for j=1,#packPoints,1 do
			            tempDeck = deckPairs[i][1].clone({})
            			tempDeck.shuffle()
						            tempDeck.setPosition(deckPairs[i][1].getPosition())
            for l=1,deckPairs[i][2],1 do
                params.position = {packPoints[j][1], 3, packPoints[j][2]}
                tempDeck.takeObject(params)
                coroutine.yield(0)
            end
            tempDeck.	destruct()
        end
    end
    			tempDeck = nil

    for i=1,#deckPairs,1 do
        deckPairs[i][1].setLock(false)
    end

    return 1
end