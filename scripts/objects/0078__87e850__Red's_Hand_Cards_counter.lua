

local scriptingZone = nil
local tes = "56ac72"
local objectCount = 0
local handObjects = ""
local watchedColor = "White"
	local f_color = {1,1,1,255}
	local bg_color = {0,0,0,0}
local timerID = ""
local buttonScale = {x =1, y =1, z =1}
local allColors = {"White","Brown","Red","Orange","Yellow","Green","Teal","Blue","Purple","Pink"}

--saves the color of the player to count the cards of
function safeHandTransform(color)
    local ok, hand = pcall(function()
        return Player[color].getHandTransform(1)
    end)

    if ok then
        return hand
    end

    return nil
end


function onLoad(save_state)
    --vvv reload the color of the player to count the cards of. vvv
    local saved_data = JSON.decode(save_state)

    if saved_data and saved_data.color then
        watchedColor = saved_data.color
    end

    --vvv error check. If matching hand zone doesn't exist, print that error message with fix in chat
    local hand = safeHandTransform(watchedColor)

if hand == nil then
        Wait.time(function()
            broadcastToAll("!! The Hand Cards counter couldn't find a "..watchedColor.." hand zone !! \nSee the chat.", "Red")
            print("Delete the counter without a number, create a "..watchedColor.." hand zone, then reimport the counter.")
            print("After that, you can change the color the counter is watching (right-click it), and remove the "..watchedColor.." hand zone you just created.")
        end, 2, 0)
        return true
    end

    local handTransform = hand
    
    destroyPreviousScriptingZonesOnHands(handTransform)

    local data = {
        click_function = "null", function_owner = self,
        label = "0", 
        position = {0, 0.12, -0.1}, scale = buttonScale,
        width = 0, height = 0, font_size = 1100,
        color = {1,1,1,0},
        font_color = {255,255,255,255},
    }
    self.createButton(data)

    --vvv adding all the context menu buttons
    self.addContextMenuItem("INCREASE size", increaseScale, true)
    self.addContextMenuItem("[cccccc]decrease[-] size", decreaseScale, true)
    --vvv check that that hand zone exists before creating the matching context menu button
    if safeHandTransform("White") ~= nil then
        self.addContextMenuItem("Count White's Hand", watchWhite, false) end
    if safeHandTransform("Brown") ~= nil then
        self.addContextMenuItem("Count [703A16]Brown's[-] Hand", watchBrown, false) end
    if safeHandTransform("Red") ~= nil then
        self.addContextMenuItem("Count [DA1917]Red's[-] Hand", watchRed, false) end
    if safeHandTransform("Orange") ~= nil then
        self.addContextMenuItem("Count [F3631C]Orange's[-] Hand", watchOrange, false) end
    if safeHandTransform("Yellow") ~= nil then
        self.addContextMenuItem("Count [E6E42B]Yellow's[-] Hand", watchYellow, false) end
    if safeHandTransform("Green") ~= nil then
        self.addContextMenuItem("Count [30B22A]Green's[-] Hand", watchGreen, false) end
    if safeHandTransform("Teal") ~= nil then
        self.addContextMenuItem("Count [20B09A]Teal's[-] Hand", watchTeal, false) end
    if safeHandTransform("Blue") ~= nil then
        self.addContextMenuItem("Count [1E87FF]Blue's[-] Hand", watchBlue, false) end
    if safeHandTransform("Purple") ~= nil then
        self.addContextMenuItem("Count [9F1FEF]Purple's[-] Hand", watchPurple, false) end
    if safeHandTransform("Pink") ~= nil then
        self.addContextMenuItem("Count [F46FCD]Pink's[-] Hand", watchPink, false) end

    scriptingZone = spawnObject({
        type              = "ScriptingTrigger",
        position          = handTransform.position,
        rotation          = handTransform.rotation,
        scale             = handTransform.scale,
    })
end

--get every objects/zones, and destroy any scripting zone in (approximately) the same spot as a hand zone. used to prevent extra build up of an ever-growing number of scripting zones
function destroyPreviousScriptingZonesOnHands(handTransform)
    if not handTransform then return end
    local allHandPos = {}
    --vvv build a table of all (first) hand positions vvv
    for i, color in ipairs(allColors) do
        local handTrans = safeHandTransform(color)
        if handTrans ~= nil then
            table.insert(allHandPos, handTrans.position)
        end
    end


    local allObjects = getAllObjects() --every object/zones BEFORE the card counter creates their scripting zones
    local timerrID = ""
    if Global.getVar("timerrID") == nil then --this check is to make sure that another card counter tool isn't also trying to destroy previously-existing zones
        timerrID = Wait.time(function()
    for _, obj in ipairs(allObjects) do
        pcall(function()
            if obj == nil or obj.isDestroyed() or obj.tag ~= "Scripting" then
                return
            end

            local pos = obj.getPosition()

            for _, handPos in ipairs(allHandPos) do
                if pos.x < handPos.x + 1
                and pos.x > handPos.x - 1
                and pos.z < handPos.z + 1
                and pos.z > handPos.z - 1 then
                    obj.destruct()
                    break
                end
            end
        end)
    end
end, 10, 0)

        Global.setVar("timerrID", timerrID) --set timerrID to make sure that zones are destroyed only once
    end
end

function null() end

function increaseScale()
    buttonScale = {
        x = buttonScale.x +0.1,
        y = buttonScale.y +0.1,
        z = buttonScale.z +0.1
    }
    self.editButton({index = 0, scale = buttonScale})
end
function decreaseScale()
    buttonScale = {
        x = buttonScale.x -0.1,
        y = buttonScale.y -0.1,
        z = buttonScale.z -0.1,
    }
    self.editButton({index = 0, scale = buttonScale})
end

function watchWhite()
    watchedColor = "White"
    setNameAndTint(255, 255, 255)
    repositionScriptingZone() end
function watchBrown()
    watchedColor = "Brown"
    setNameAndTint(158, 118, 90)
    repositionScriptingZone() end
function watchRed()
    watchedColor = "Red"
    setNameAndTint(240, 115, 115)
    repositionScriptingZone() end
function watchOrange()
    watchedColor = "Orange"
    setNameAndTint(236, 138, 89)
    repositionScriptingZone() end
function watchYellow()
    watchedColor = "Yellow"
    setNameAndTint(210, 209, 104)
    repositionScriptingZone() end
function watchGreen()
    watchedColor = "Green"
    setNameAndTint(109, 165, 107)
    repositionScriptingZone() end
function watchTeal()
    watchedColor = "Teal"
    setNameAndTint(113, 200, 187)
    repositionScriptingZone() end
function watchBlue()
    watchedColor = "Blue"
    setNameAndTint(124, 177, 237)
    repositionScriptingZone() end
function watchPurple()
    watchedColor = "Purple"
    setNameAndTint(196, 100, 255)
    repositionScriptingZone() end
function watchPink()
    watchedColor = "Pink"
    setNameAndTint(255, 146, 223)
    repositionScriptingZone() end

function setNameAndTint(rColor, gColor, bColor)
    self.setName(watchedColor.."'s Hand Cards counter")
    self.setColorTint({rColor/255, gColor/255, bColor/255})
end

--repositions the scripting zone to a new hand's position/rotation/scale.
function repositionScriptingZone()

    if not scriptingZone then
        return
    end

    if scriptingZone == nil then
        return
    end

    local handTransform = safeHandTransform(watchedColor)

    if not handTransform then
        return
    end

    if scriptingZone.isDestroyed() then
        return
    end

  local ok = pcall(function()
    scriptingZone.setPosition(handTransform.position)
    scriptingZone.setRotation(handTransform.rotation)
    scriptingZone.setScale(handTransform.scale)
end)

if not ok then
    return
end

end


function onObjectEnterScriptingZone(zone, enter_object)
    if zone == scriptingZone then
        if timerID ~= "" then --checks so we don't try to stop a non ID and get an error
            Wait.stop(timerID)
        end
        timerID = Wait.time(function()

    if self == nil or self.isDestroyed() then
        return
    end

    countHandCards()

end, 0.15)--Add a timer to prevent errors of cards being counted while still in transit
    end
end
function onObjectLeaveScriptingZone(zone, leave_object)
    if zone == scriptingZone then
        if timerID ~= "" then --checks so we don't try to stop a non ID and get an error
            Wait.stop(timerID)
        end
        timerID = Wait.time(function()

    if self == nil or self.isDestroyed() then
        return
    end

    countHandCards()

end, 0.15) --Add a timer to prevent errors of cards being counted while still in transit
    end
end
function countHandCards()

    if self == nil or self.isDestroyed() then
        return
    end

    local ok, player = pcall(function()
        return Player[watchedColor]
    end)

    if not ok or player == nil then
        return
    end

    local ok2, handObjects = pcall(function()
        return player.getHandObjects(1)
    end)

    if not ok2 or handObjects == nil then
        return
    end
    objectCount = 0 
    for j, obj in ipairs(handObjects) do
        if obj ~= nil and obj.tag == "Card" then
            objectCount = objectCount+1
        end
    end
    if objectCount > 9 then
        self.editButton({
            index = 0,
            label = objectCount,
  color=bg_color,
  font_color=f_color,
            
            width = 0
        })
    else
        self.editButton({
            index = 0,
            label = objectCount,
  color=bg_color,
  font_color=f_color, 
           
            width = 0
        })
    end
end


function onDestroy()
    if timerID ~= "" then
        Wait.stop(timerID)
    end

    if scriptingZone ~= nil then
        pcall(function()
            if not scriptingZone.isDestroyed() then
                scriptingZone.destruct()
            end
        end)
    end
end