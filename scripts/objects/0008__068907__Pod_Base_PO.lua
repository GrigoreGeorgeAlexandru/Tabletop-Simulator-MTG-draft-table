--[[Pod Turn Tracker
by Tipsy Hobbit//STEAM_0:1:13465982
Simple tool for keeping track of multiple games on a single table.
]]
PLAYER_HEX = {
    White  = "#404040",
    Brown  = "#70462C",
    Red    = "#DA1A18",
    Orange = "#F4641D",
    Yellow = "#E7E52C",
    Green  = "#31B32B",
    Teal   = "#1ABC9C",
    Blue   = "#1E87FF",
    Purple = "#A020F0",
    Pink   = "#F570CE",
    Grey   = "#808080",
    Black  = "#222222"
}
flashRed = false
-- Match timer warning threshold, in seconds.
-- 3000 seconds = 50 minutes.
MATCH_WARNING_TIME = 3000
-- Set this temporarily to 5 when testing the timeout behavior.
function hexToRGB(hex)
    hex = hex:gsub("#","")
    return {
        r = tonumber(hex:sub(1,2),16),
        g = tonumber(hex:sub(3,4),16),
        b = tonumber(hex:sub(5,6),16)
    }
end

function rgbToHex(rgb)
    return string.format("#%02X%02X%02X",
        math.floor(rgb.r + 0.5),
        math.floor(rgb.g + 0.5),
        math.floor(rgb.b + 0.5)
    )
end

function shade(hex, factor)
    local c = hexToRGB(hex)

    c.r = math.max(0, math.min(255, c.r * factor))
    c.g = math.max(0, math.min(255, c.g * factor))
    c.b = math.max(0, math.min(255, c.b * factor))

    return rgbToHex(c)
end

XML_ID = "PTT_"

max_time = 0
turn_order = {}

cur_time = 0
total_time = 0
cycles = 0
first_player = ""
game_active = false
validColors = {}
validColorString = ""
turn_order = {}

match_time = 0
match_active = false
match_timer = nil
matchTimerButtonIndex = nil
matchFlashRed = false
matchTimeoutActive = false
timeoutTurnCount = 0
MAX_TIMEOUT_TURNS = 5

-- One timeout counter is shared by each match pairing.
TIMEOUT_COUNTER_GUIDS = {
  Yellow = "808d36",
  Pink = "808d36",
  Orange = "3d41e8",
  Purple = "3d41e8",
  Green = "3ce2e9",
  White = "3ce2e9",
  Red = "52c60d",
  Blue = "52c60d"
}

-- Existing Global-script playmat zones.
PLAYMAT_GUIDS = {
  White = "cbacb5",
  Red = "d91867",
  Yellow = "e82972",
  Green = "87bd3d",
  Blue = "eefde1",
  Purple = "dea370",
  Orange = "29f841",
  Pink = "32a082"
}

TIMEOUT_COUNTER_DROP_HEIGHT = 0.8
TIMEOUT_COUNTER_FIELD_GAP = 0.2
TIMEOUT_COUNTER_HIDDEN_Y = -5
TIMEOUT_COUNTER_GUID_LIST = {
  "808d36",
  "3d41e8",
  "3ce2e9",
  "52c60d"
}

locked = false
tag = "Player_Marker"
timer = nil
platform_bounds = {0,0,0}
uiCol={}

function onload()
  
  local pb = Global.getTable("TurnTrackers")
  if pb == nil then
    pb = {}
  end
  table.insert(pb,self.guid)
  Global.setTable("TurnTrackers",pb)

  XML_ID = "PTT_"..self.getName()
  
  platform_bounds = self.getBoundsNormalized().size+vector(0,0.09,0)
  uiCol.base = Color(40/255,40/255,40/255)
  uiCol.hover = Color(255/255,141/255,21/255)
  uiCol.click = Color(142/255,142/255,142/255)
  uiCol.font = Color(240/255,240/255,240/255)
  
  
  self.addTag("Pod_Base")
  self.setSnapPoints({{position=Vector(0,1,0)*platform_bounds.y,tags={tag}}}) --*self.getBoundsNormalized()
  
  self.addContextMenuItem("Update Pod Name",updatePodName)
  self.addContextMenuItem("Register Turn Order",getTurnOrder)
  self.addContextMenuItem("Lock Pod",togglePodEdit)
  self.addContextMenuItem("Reverse Order",reverseTurnOrder)
  
  Wait.frames(generatePlayerMarks,10)
  Wait.frames(hideAllTimeoutCounters,1)
  
  
  if XML_ID == "PTT_Pod Base" then
    print("Rename the Pod Base to your desired designator. \nThen click Update Pod Name in the context menu.")
  else
    buildUI()
    buildButtons()

    -- Register pucks that were already resting on the pod when the table loaded.
    Wait.frames(function()
      if not game_active then
        getTurnOrder()
      end
    end, 30)
  end
end

function buildButtons()
  self.clearButtons()
  self.clearInputs()
  matchTimerButtonIndex = nil

  self.createButton({
    label="", click_function='buttonEdit', function_owner=self,
    position={-1.16,0.08,-1.13}, height=50, width=50, font_size=10,
    rotation={0,0,0}, tooltip="Locks and Unlocks Pod Editing",color={r=1,g=0,b=0,a=1}
  })

  if #turn_order > 1 then
    local offset = platform_bounds.y+(turn_order[1].getBoundsNormalized().size.y-0.11)*(#turn_order)-0.1

    if game_active then
      self.createButton({
        label="Round: "..cycles, click_function='donothing', function_owner=self,
        position={0,offset,-1}, height=300, width=1000, font_size=200,
        rotation={0,0,0}, tooltip="Current turn cycle.",color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
      })

      -- Button index 2 (zero-based) while a game is active.
      matchTimerButtonIndex = 2
      self.createButton({
        label=SecondsToClock(match_time), click_function='donothing', function_owner=self,
        position={0,offset,-0.5}, height=300, width=1000, font_size=200,
        rotation={0,0,0}, tooltip="Elapsed match time.",color = match_time >= MATCH_WARNING_TIME and matchFlashRed and {1,0,0} or uiCol.base,
font_color = uiCol.font
      })

      self.createButton({
        label="End Game", click_function='startGame', function_owner=self,
        position={0,offset,0}, height=300, width=1200, font_size=200,
        rotation={0,0,0}, tooltip="End the current game but keep the match timer running.",color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
      })

      self.createButton({
        label="End Match", click_function='endMatch', function_owner=self,
        position={0,offset,0.5}, height=300, width=1200, font_size=200,
        rotation={0,0,0}, tooltip="End the match and reset all timers.",color={r=0.55,g=0.08,b=0.08},
hover_color={r=0.75,g=0.12,b=0.12},
press_color={r=0.35,g=0.04,b=0.04},
font_color=uiCol.font
      })

      if max_time > 0 then
        if timer ~= nil then
          self.createButton({
            label="Pause Timer", click_function='pauseUITimer', function_owner=self,
            position={0,offset,1}, height=300, width=1200, font_size=200,
            rotation={0,0,0}, tooltip="Pause the current turn timer at: "..cur_time,color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
          })
        else
          self.createButton({
            label="Continue Timer", click_function='continueUITimer', function_owner=self,
            position={0,offset,1}, height=300, width=1200, font_size=200,
            rotation={0,0,0}, tooltip="Time remaining: "..(max_time-cur_time),color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
          })
        end
      end

      self.createButton({
        label="Pass Turn", click_function='buttonPassTurn', function_owner=self,
        position={0,offset,1.2}, height=300, width=1200, font_size=200,
        rotation={0,0,0}, tooltip="Only Host or Black can click this button.",
        color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
      })

    else
      local buttonZ = 0

     if match_active then
    -- Button index 1 (zero-based) between games.
    matchTimerButtonIndex = 1
    self.createButton({
        label=SecondsToClock(match_time), click_function='donothing', function_owner=self,
        position={0,offset,-0.5}, height=300, width=1000, font_size=200,
        rotation={0,0,0}, tooltip="Elapsed match time.",color=uiCol.base,font_color=uiCol.font
    })
    buttonZ = 0
end

      self.createButton({
        label="Start Game", click_function='startGame', function_owner=self,
        position={0,offset,buttonZ}, height=300, width=1200, font_size=200,
        rotation={0,0,0}, tooltip="Player to go first should click this.",color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font
      })

      if match_active then
        self.createButton({
          label="End Match", click_function='endMatch', function_owner=self,
          position={0,offset,0.5}, height=300, width=1200, font_size=200,
          rotation={0,0,0}, tooltip="End the match and reset all timers.",color={r=0.55,g=0.08,b=0.08},
hover_color={r=0.75,g=0.12,b=0.12},
press_color={r=0.35,g=0.04,b=0.04},
font_color=uiCol.font
        })
      end

      self.createInput({
        label="Time Limit", input_function='set_time_limit', function_owner=self,
        position={0,offset,match_active and 1.2 or 0.7}, height=250, width=1000, font_size=180,
        rotation={0,0,0}, color=uiCol.base,hover_color=uiCol.hover,press_color=uiCol.click,font_color=uiCol.font,
        validation=2,value=max_time,alignment=3,tooltip="Time limit for turns. 0 for no time limit."
      })
    end
  end
end

  
function onDestroy()
  if timer ~= nil then
    Wait.stop(timer)
  end
  if match_timer ~= nil then
    Wait.stop(match_timer)
  end
  x = UI.getXmlTable()
  --Check if the xml for your code already exists on the table.
  for j,k in pairs(x) do
    if k.tag == "Panel" and k.attributes~= nil then
      if k.attributes.id == XML_ID then
        x[j] = nil
      end
    end
  end
  if #x == 0 then
    UI.setXml('')
  else
    UI.setXmlTable(x)
  end
end

function onPlayerChangeColor(c)
  if c~="Grey" and Player[c].seated then
    generatePlayerMarks()
  end
end
function generatePlayerMarks()
  colors = Player.getAvailableColors()
  existing_marks = getObjectsByTag(tag)
  
  --Remove colors for which a marker already exists.
  while #existing_marks > 0 do
    c = table.remove(existing_marks).getDescription()
    for i=1,#colors do
      if colors[i] == c then
        table.remove(colors,i)
        break
      end
    end
  end
  
  --Create Marker for each color that is missing one.
  for k,v in pairs(colors) do
    hand = Player[v].getHandTransform(1)
    local c = v
    obj = spawnObject({
      type="reversi_chip",
      position = hand.position+(hand.scale*hand.right*-1.1),
      rotation = hand.rotation,
      scale = {1.75,1.75,1.75},
      sound=false,
      callback_function=function(obj) 
        obj.setColorTint(c)
        obj.setName(c)
        obj.setDescription(c)
        obj.addTag(tag)
        obj.setSnapPoints({{position=Vector(0,0.2,0)*obj.getBoundsNormalized().size.y,tags={tag}}})
        obj.resting=true
        obj.use_gravity=true
        obj.use_grid=false
        --avatarSearch(obj,c)
      end
    })
  end
  --getTurnOrder()
end
function getObjectsByTag(t)
  local obj = {}
  for k,v in pairs(getObjects()) do
    if v.hasTag(t) then
      table.insert(obj,v)
    end
  end
  return obj
end
function onObjectDropped(ply,obj)
  if obj.hasTag(tag) and obj.getPosition():distance(self.getPosition()) < (#turn_order+2)*platform_bounds.x and game_active == false then
    Wait.condition(getTurnOrder,function() return obj.resting end, 10, function() print("???") end)
  end
end


function buttonPassTurn(obj,col,alt)
  if string.find(turn_order[1].getDescription(),col) or Player[col].host or col == "Black" then
    if #turn_order > 1 then
      passTurn()
    end
  else
    print("Already passing the turn.")
  end
end

function buttonEdit(obj,col)
  togglePodEdit(col)
end
function donothing()
  
end
--Context Function: Updates the xml.
function updatePodName(ply)
  if Player[ply].host then
    buildUI()
  end
end
--Context Function: Locks the pod.
function togglePodEdit(ply)
  if Player[ply].host then
    locked = not(locked)
    self.interactable = not(locked)
    self.locked = locked
    for i=1,#turn_order do
      turn_order[i].interactable = not(locked)
      turn_order[i].locked = locked
    end
    self.setColorTint(locked and "Black" or "White")
  end
end

--Button function for starting the game.
function startGame(obj,col,alt)
  toggleGame(col)
end
--Button function for the time limit input.
function set_time_limit(obj,col,val,selected)
  if not selected then
    max_time = tonumber(val)
  end
end

--Runs a physcast ray up from the base to collect player marker information.
--Runs whenever a Player_Marker is dropped while game is inactive.
--Runs once on game start to finalize active player list.
function getTurnOrder()
  pos = self.getPosition()
  up = self.getTransformUp()
  if game_active == false then
    validColors = {}
    validColorString = ""
    self.locked = true
    local hits =Physics.cast({
      origin=pos,
      direction=up,
      type=3,
      size=platform_bounds,
      orientation=self.getRotation(),
      max_distance=10,
      debug=nil
    })
    local final = {}
    local unique = {}
    while #hits > 0 do
      local hit = table.remove(hits,#hits).hit_object
      if hit.hasTag("Extra_Turn") then
        hit.destruct()
      elseif hit.hasTag(tag) then
        table.insert(final,hit)
       local color = hit.getDescription()

validColors[color] = hit.guid

if validColorString ~= "" then
    validColorString = validColorString .. "|" .. color
else
    validColorString = color
end
      end
    end
    turn_order = final
  end
  
  if #turn_order <= 1 and game_active then
    broadcastToAll("The turn queue is empty for game "..self.getname()..".",uiCol.font)
    toggleGame()
  else
    buildTower()
    updateUI()
    buildButtons()
    updatePlaymats()
  end
end
function isGameActive()
    return game_active
end
function updatePlaymats()
    for _, obj in ipairs(getAllObjects()) do
        if obj.hasTag("Playmat") then
            obj.call("refreshTint", {pod = self.getGUID()})
        end
    end
end
function rotateToCurrentPlayer()

    if #turn_order == 0 then
        return
    end

    local color = turn_order[1].getDescription()

    local hand = Player[color].getHandTransform()

    if not hand then
        return
    end

    local rot = self.getRotation()

    self.setRotationSmooth({
        rot.x,
        hand.rotation.y+180,
        rot.z
    }, false, true)

end
--Starts the game, or ends it.
function toggleGame(col)
  
  getTurnOrder()
  --print(validColorString)
  if game_active == false and colorInGame(col) then
    setToColor(col)
    rotateToCurrentPlayer()
    game_active = true
    first_player = col
    cycles = 1
    total_time = 0
    cur_time = 0

     -- A match spans multiple games. Only the first game starts its clock.
    if not match_active then
      match_active = true
      matchTimeoutActive = false
      timeoutTurnCount = 0
      setTimeoutCounterValue(0)
      startMatchTimer()
    end

    
    UI.setAttribute(XML_ID,"Visibility","No_One|"..validColorString)
    for k,v in pairs(Player.getAvailableColors()) do
      if validColors[v] then
        UI.setAttribute(XML_ID.."_"..v.."_Pass","Visibility","No_One|"..v)
      else
        UI.setAttribute(XML_ID.."_"..v.."_Pass","Visibility","No_One")
      end
    end
    
    startUITimer()
    
    for i=1,#turn_order do
      turn_order[i].locked = true
    end
    
    c = getMarkerName(1)
    broadcastToGame("The Game is starting with "..c..".",turn_order[1].getColorTint())
    
    if max_time > 0 then
      broadcastToGame("There is a time limit of "..max_time.." seconds per turn.",uiCol.font)
      UI.setAttribute(XML_ID.."Timer","Visibility","No_One|"..validColorString)
    else
      UI.setAttribute(XML_ID.."Timer","Visibility","No_One")
    end
  else
    endGame()
  end
  updateUI()
  buildButtons()
  updatePlaymats()
end
--Cleans up the game data.
function endGame()
  
  broadcastToGame("GAME ENDED after "..SecondsToClock(total_time).." and "..cycles.." rounds.",uiCol.font)
  local landTracker = getObjectFromGUID("8ccf56")

if landTracker then
    for _, marker in ipairs(turn_order) do
        landTracker.call("ResetPlayerLandCount2", {
            color = marker.getDescription()
        })
    end
end
  if timer~= nil then
    Wait.stop(timer)
    timer = nil
  end
  for i=1,#turn_order do
    turn_order[i].locked = false
  end
  UI.setAttribute(XML_ID,"Visibility","No_One")
  UI.setAttribute(XML_ID.."Timer","Visibility","No_One")
  cur_time = 0
  total_time = 0
  cycles = 1
  first_player = ""
  game_active = false
  -- Reset land tracker for every player in this pod
 
  validColors = {}
  --turn_order = {}
  
end

function getTimeoutCounter()
  if #turn_order == 0 or turn_order[1] == nil then
    return nil
  end

  local color = turn_order[1].getDescription()
  local counterGuid = TIMEOUT_COUNTER_GUIDS[color]
  if counterGuid == nil then
    return nil
  end

  return getObjectFromGUID(counterGuid)
end

function setTimeoutCounterValue(value)
  local counter = getTimeoutCounter()
  if counter == nil then
    return
  end

  counter.call("setCounterValue", { value = value })
end

function moveTimeoutCounterToCurrentPlayer()
  if #turn_order == 0 or turn_order[1] == nil then
    return
  end

  local color = turn_order[1].getDescription()
  local playmatGuid = PLAYMAT_GUIDS[color]
  if playmatGuid == nil then
    return
  end

  local counter = getTimeoutCounter()
  local playmat = getObjectFromGUID(playmatGuid)
  if counter == nil or playmat == nil then
    return
  end

  local matPosition = playmat.getPosition()
  local matSize = playmat.getBoundsNormalized().size
  local counterSize = counter.getBoundsNormalized().size
  -- Put the counter on the same relative side of both facing fields:
  -- toward the table center rather than always using world +Z.
  local towardCenter = matPosition.z > 0 and -1 or 1
  local position = Vector(
    matPosition.x,
    TIMEOUT_COUNTER_DROP_HEIGHT,
    matPosition.z + towardCenter * (matSize.z / 2 + counterSize.z / 2 + TIMEOUT_COUNTER_FIELD_GAP)
  )

  local rotation = playmat.getRotation()
  counter.setLock(false)
  counter.use_gravity = true
  counter.interactable = true
  counter.tooltip = true
  counter.call("setCounterControlsVisible", { visible = true })
  counter.setColorTint(turn_order[1].getColorTint())
  counter.setRotationSmooth({0, rotation.y, 0}, false, true)
  counter.setPositionSmooth(position, false, true)
end

function hideTimeoutCounter(counter)
  if counter == nil then
    return
  end

  local position = counter.getPosition()
  position.y = TIMEOUT_COUNTER_HIDDEN_Y

  counter.setLock(true)
  counter.use_gravity = false
  counter.interactable = false
  counter.tooltip = false
  counter.call("setCounterControlsVisible", { visible = false })
  counter.setPosition(position)
end

function hideAllTimeoutCounters()
  for _, guid in ipairs(TIMEOUT_COUNTER_GUID_LIST) do
    hideTimeoutCounter(getObjectFromGUID(guid))
  end
end

function endMatch()
  if game_active then
    endGame()
  end

  if match_timer ~= nil then
    Wait.stop(match_timer)
    match_timer = nil
  end

  match_time = 0
  match_active = false
  cur_time = 0
  total_time = 0
  matchFlashRed = false
  matchTimeoutActive = false
  timeoutTurnCount = 0
  setTimeoutCounterValue(0)
  hideTimeoutCounter(getTimeoutCounter())
  cycles = 1
  first_player = ""
  
  updateUI()
  buildButtons()
  updatePlaymats()
end

function startMatchTimer()
  if match_timer ~= nil then
    Wait.stop(match_timer)
  end

  match_timer = Wait.time(updateMatchTimer,1,-1)
end

function updateMatchTimer()
  if not match_active then
    return
  end

  match_time = match_time + 1

  if match_time >= MATCH_WARNING_TIME and not matchTimeoutActive then
    -- A match cannot continue to another game once time expires between games.
    if not game_active then
      endMatch()
      return
    end

    matchTimeoutActive = true
    timeoutTurnCount = 0
    setTimeoutCounterValue(timeoutTurnCount)
    moveTimeoutCounterToCurrentPlayer()
  end

  -- Flash red after 50 minutes (3000 seconds).
    if match_time >= MATCH_WARNING_TIME then
        matchFlashRed = not matchFlashRed
    else
        matchFlashRed = false
    end


  if matchTimerButtonIndex ~= nil then
    self.editButton({
      index = matchTimerButtonIndex,
      label = SecondsToClock(match_time),
      
    })
  end

  

    for i = 0, #self.getButtons() - 1 do
    local button = self.getButtons()[i + 1]

    local buttonColor

    if button.click_function == "endMatch" then
        buttonColor = matchFlashRed
            and {r=1,g=0,b=0}
            or {r=0.55,g=0.08,b=0.08}
    else
        buttonColor = matchFlashRed
            and {r=1,g=0,b=0}
            or uiCol.base
    end

    self.editButton({
        index = i,
        color = buttonColor
    })
end


end

--Aligns the tower and moves markers to correct positions.
function buildTower()
  pos = self.getPosition()+self.getTransformUp()*(platform_bounds.y+0.01)
  for i=1,#turn_order do
    p = turn_order[i]
    p.setPositionSmooth(pos+self.getTransformUp()*(p.getBoundsNormalized().size.y+0.005)*(#turn_order-i),false,true)
    p.setRotationSmooth(self.getRotation()+(p.is_face_down and Vector(180,0,0) or Vector(0,0,0)),false,true)
  end
end
--Inserts an extra turn into turn_order[2]
function insert_ExtraTurn(col)
  local i = colorInGame(col)
  if i then
    --print(turn_order[i].getName())
    local o = turn_order[i].clone()
    table.insert(turn_order,2,o)
    o.addTag("Extra_turn")
    Wait.condition(buildTower,function() return o.spawning end, 10)
    buildButtons()
  end
end
--Adds a new player to the game.
function insert_Player(col)
  for o in Player[col].getHoldingObjects() do
    if o.hasTag(tag) then
      table.insert(turn_order,o)
      for k in string.gmatch(o.getDescription(),"([^|]+)") do
        validColors[k] = hit.guid
      end
    end
  end
  buildTower()
  buildButtons()
end

--Calls passTurn(1,0)
function nextTurn()
  passTurn(1,0)
end
--Calls passTurn(-1,0)
function prevTurn()
  passTurn(-1,0)
end
--Moves through the turn order until col is in position 1.
function setToColor(col)
  local c = colorInGame(col)
  if c then
    --local skipped = {}
    for i=2,c do
      obj = table.remove(turn_order,1)
      table.insert(turn_order,obj)
      --table.insert(skipped,obj)
    end   
    buildTower()
  end
end
--Reverses the turn order, while keeping current player in same spot.
function reverseTurnOrder()
  local t = {}
  table.insert(t,turn_order[1])
  for k=2,#turn_order do
    table.insert(t,2,turn_order[k])
  end
  turn_order = t
  buildTower()
end


--Returns a list of all players active turn n.

function getTurnNum(n)
    if n < 1 or n > #turn_order then
        return {}
    end

    local color = turn_order[n].getDescription()

    if Player[color].seated then
        return { Player[color] }
    end

    return {}
end

--Calls getTurnNum(2)
function getNextTurn()
  return getTurnNum(2)
end
--Calls getTurnNum(1)
function getTurn()
  return getTurnNum(1)
end
--Calls getTurnNum(#turn_order)
function getPrevTurn()
  return getTurnNum(#turn_order)
end
--Calls getTurnNum(2->#turn_order) and concats them where hasTag("Extra_Turn") is false.
function getOpponents()
  t = {}
  for i=2, #turn_order do
    if turn_order[i].hasTag("Extra_turn") == false then
      table.concat(t,getTurnNum(i))
    end
  end
  return t
end

--Passes the turn in the given direction.
--Dir takes an int. Negative means reverse.
--Int is used to keep track how many turns where skipped and stop
--    if the amount is greater then #turn_order. Since that would
--    be everyones turns.
function passTurn(dir,int)
  dir = dir == nil and 1 or dir
  int = int == nil and 0 or int
  if #turn_order > 1 then
    if matchTimeoutActive and timeoutTurnCount >= MAX_TIMEOUT_TURNS then
      endMatch()
      return
    end
    
    if dir >= 0 then
      local obj = table.remove(turn_order,1)
      if obj.hasTag("Extra_turn") then
        obj.destruct()
      else
        table.insert(turn_order,obj)
      end
    else
      if turn_order[1].hasTag("Extra_turn") then
        table.remove(turn_order,1).destruct()
      end
      table.insert(turn_order,1,table.remove(turn_order,#turn_order))
    end
    
    buildTower()
    rotateToCurrentPlayer()

    if matchTimeoutActive then
      timeoutTurnCount = timeoutTurnCount + 1
      setTimeoutCounterValue(timeoutTurnCount)
      moveTimeoutCounterToCurrentPlayer()
    end
    
    c = getMarkerName(1)
    --print(c)
    --Increase the round count if first player is seen.
    if string.find(turn_order[1].getDescription(),first_player) ~= nil and turn_order[1].hasTag("Extra_turn") == false then
      cycles = cycles+1
    end
    
    --If face down, skipp that player, but wait until the
    if turn_order[1].is_face_down and int < #turn_order then
      broadcastToGame("Skipping " .. c .. "'s turn.", turn_order[1].getColorTint())
      passTurn(dir,int+1)
    else
      if turn_order[1].hasTag("Extra_turn") then
        broadcastToGame(c .. " is taking an extra turn.", turn_order[1].getColorTint())
      else
        broadcastToGame("It is " .. c .. "'s turn.", turn_order[1].getColorTint())
      end
      updateUI()
      startUITimer()
      buildButtons()
      updatePlaymats()
    end
  end
  local landTracker = getObjectFromGUID("8ccf56")

if landTracker then
    landTracker.call("ResetPlayerLandCount", {
        color = turn_order[1].getDescription()
    })
end
end

--Returns the marker name for a given turn.
--Either a steam name or marker name.
function getMarkerName(t)
    local color = turn_order[t].getDescription()

    local p = Player[color]
    if p and p.steam_name and p.steam_name ~= "" then
        return p.steam_name
    end

    return turn_order[t].getName()
end

--Checks if the color is in this game. Returns the first instance found or nil.
function colorInGame(col)
    for i = 1, #turn_order do
        if turn_order[i].getDescription() == col then
            return i
        end
    end
    return nil
end
--Broadcast only to players in the current game. Similar to broadcastToAll.
function broadcastToGame(txt,col)
  for i,k in pairs(validColors) do
    if Player[i].seated then
      broadcastToColor(txt,i,col)
    end
  end
end


--Some Timer Functions.
--Total time is the game time.
--Cur time is the turn time.
function getCurTime()
  return cur_time
end
function getCurTimeFancy()
  return SecondsToClock(cur_time)
end
function getTotalTime()
  return total_time
end
function getTotalTimeFancy()
  return SecondsToClock(total_time)
end

--UI FUNCTIONS
function buildUI()
  XML_OLD = XML_ID
  XML_ID = "PTT_"..self.getName()
  xml=[[<Panel id="]]..XML_ID..[[" version="1" visibility="No_One">]]
  for k,v in pairs(Player.getAvailableColors()) do --ToggleButtons are used for teams. That way each player clicks when ready and when the last player clicks, its passes turn.
    xml=xml..[[<Button id="]]..XML_ID..[[_]]..v..[[_Pass" 
            onClick="]]..self.getGUID()..[[/xmlPassTurn" 
            width="295" height="49" 
            rectAlignment="UpperCenter" 
            offsetXY="0 -77"
            colors="#282828|#E18D15|#8E8E8E|#F0F0F0"
            textColor="#F0F0F0"          
            fontStyle="Bold"
            fontSize="30"
            text="Pass Turn"
            visibility="No_One|]]..v..[["
            />]]
  end
  xml=xml..[[
    <Button id="]]..XML_ID..[[_Extra" 
          onClick="]]..self.getGUID()..[[/xmlExtraTurn" 
          width="49" height="49" 
          rectAlignment="UpperCenter" 
          offsetXY="170 -77"
          textColor="#F0F0F0"          
          colors="#282828|#E18D15|#8E8E8E|#F0F0F0"
          fontStyle="Bold"
          fontSize="30"
          text="+"
          tooltip="Extra Turn"
          />
    <Button id="]]..XML_ID..[[_Prev" 
          onClick="]]..self.getGUID()..[[/xmlPrevTurn" 
          width="49" height="49" 
          rectAlignment="UpperCenter" 
          offsetXY="-170 -77"
          textColor="#F0F0F0"          
          colors="#282828|#E18D15|#8E8E8E|#F0F0F0"
          fontStyle="Bold"
          fontSize="30"
          text="◀"
          tooltip="Previous Turn"
          />]]
  xml=xml..[[<ProgressBar id="]]..XML_ID..[[Timer"
    width="290" height="8" 
    rectAlignment="UpperCenter" 
    offsetXY="0 -125"
    color="#282828"
    fillImageColor="#E18D15"
    percentage="0"
    showPercentageText="False"
  />
  </Panel>]]
  x = UI.getXmlTable()
  --Check if the xml for your code already exists on the table.
  for j,k in pairs(x) do
    if k.tag == "Panel" and k.attributes~= nil then
      if k.attributes.id == XML_OLD then
        x[j] = nil
      end
    end
  end
  if #x == 0 then
    UI.setXml('')
  else
    UI.setXmlTable(x)
  end
  Wait.condition(function() UI.setXml(UI.getXml()..xml) end,function() return UI.loading == false end,10,function() print("Error loading ui.") end)
end

function xmlPassTurn(player, value, id)
    if turn_order[1].getDescription() == player.color then
        nextTurn()
    end
end
function xmlExtraTurn(ply,val,id)
  insert_ExtraTurn(ply.color)
end
function xmlPrevTurn(ply,val,id)
  prevTurn()
end

--Some toggles for .call(func)
function UIToggleExtraTurnButton()
  UIToggleVisibility(XML_ID.."_Extra",validColorString)
end
function UITogglePrevTurnButton()
  UIToggleVisibility(XML_ID.."_Prev",validColorString)
end


function UIToggleVisibility(id,col)
  if UI.getAttribute(id,"Visibility") == "No_One" then
    UI.setAttribute(id,"Visibility","No_One|"..col)
  else
    UI.setAttribute(id,"Visibility","No_One")
  end
end

function updateUI()
    if #turn_order > 0 and game_active then
        local current = turn_order[1].getDescription()

        for k,v in pairs(validColors) do
            local t = {}

            local j = (turn_order[1].getDescription() == k)
            if j then
                -- This player's turn
                local base = PLAYER_HEX[k]
                local text = "#FFFFFF"
                

                
                t = {
                    interactable = "true",
                    text = "Pass Turn",
                    textColor = text,
                    colors = table.concat({
                        base,
                        shade(base,0.85),
                        shade(base,0.70),
                        shade(base,0.70)
                    },"|")
                }
            else
                -- Waiting
                t = {
                  interactable = "false",
                  text = "Waiting on "..getMarkerName(1),
                  textColor = "#000000",
                  colors = "#FFFFFF|#EEEEEE|#DDDDDD|#FFFFFF"
              }
            end

            UI.setAttributes(XML_ID.."_"..k.."_Pass", t)
        end
    end
end

function startUITimer()
  if timer ~= nil then
    Wait.stop(timer)
    timer = nil
  end
  if #turn_order > 1 and game_active then
    cur_time = 0
    if max_time > 0 then
      UI.setAttribute(XML_ID.."Timer","Percentage",0)
      timer = Wait.time(updateUITimer,1,max_time)
    else
      timer = Wait.time(updateUITimer,1,-1)
    end
  end
end
function updateUITimer()
  cur_time = cur_time + 1
  total_time = total_time + 1


  if max_time > 0 then
    UI.setAttribute(XML_ID.."Timer","Percentage",tostring(cur_time*100/max_time))

    if max_time-cur_time < max_time*0.2 then
      UI.setAttribute(XML_ID.."Timer","fillImageColor","#B70000")
    else
      UI.setAttribute(XML_ID.."Timer","fillImageColor","#E18D15")
    end

    if cur_time >= max_time then
      UI.setAttribute(XML_ID.."Timer","Percentage",0)
      passTurn()
    end
  end
end

function pauseUITimer()
  if timer ~= nil then
    Wait.stop(timer)
    timer = nil
  end
  buildButtons()
end
function continueUITimer()
  timer = Wait.time(updateUITimer,1,max_time-cur_time)
  buildButtons()
end

function SecondsToClock(seconds)
  local seconds = tonumber(seconds)

  if seconds <= 0 then
    return "00:00:00";
  else
    hours = math.floor(seconds/3600)
    mins = math.floor(seconds/60 - tonumber(hours)*60)
    secs = math.floor(seconds - tonumber(hours)*3600 - tonumber(mins)*60)
    return string.format("%02d:%02d:%02d",hours,mins,secs)
  end
end


--[[
  How to call from outside,
  pods = {}
  for k in getObjects() do
    if k.hasTag("Pod_Base") then
    k.call("apiToggleGame",{col=color})
  end
]]
function apiToggleGame(t)
  toggleGame(t.col)
end