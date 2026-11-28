--------------------------------------------------
-- MTG LAND TRACKER
-- Minimal Version v1.0
--------------------------------------------------

mod_name, version = "MTG Land Tracker", 1.0
self.setName(mod_name)

--------------------------------------------------
-- SETTINGS
--------------------------------------------------
local opponentMap = {
    Pink   = "Yellow",
    Yellow = "Pink",
    Purple = "Orange",
    Orange = "Purple",
    White  = "Green",
    Green  = "White",
    Blue   = "Red",
    Red    = "Blue"
}
TRACK_LAND_PLAYS = true
DEBUG = false

PREFIX = "[b][Land][/b] "

--------------------------------------------------
-- TABLES
--------------------------------------------------
PENDING_LANDS = {}     -- Card GUID -> Battlefield Zone GUID
PLAYER_ZONES = {}      -- Player Color -> Battlefield Zone GUID
ZONE_COLORS = {}       -- Battlefield Zone GUID -> BBCode Color

LANDS_PLAYED = {}      -- Battlefield Zone GUID -> Lands Played This Turn
TRACKED_LANDS = {}     -- Card GUID -> Battlefield Zone GUID

--------------------------------------------------
-- STARTUP
--------------------------------------------------

function onLoad()

    SetupPlayerTables()
    InitializeCounters()

    self.addContextMenuItem(
        "Toggle Land Tracking",
        ToggleLandTracking
    )

  

end

--------------------------------------------------
-- SETUP
--------------------------------------------------

function SetupPlayerTables()

    local data = Global.getTable("data")

    if not data then
        printToAll(
            PREFIX .. "Couldn't find Global data table.",
            "Red"
        )
        return
    end

    for _, color in ipairs(Player.getAvailableColors()) do

        if data[color] and data[color]["landZone"] then

            local zoneGUID = data[color]["landZone"].guid

            PLAYER_ZONES[color] = zoneGUID

            ZONE_COLORS[zoneGUID] =
                "[" ..
                colorToHex(stringColorToRGB(color))
                .. "]"

        end

    end

end

--------------------------------------------------

function InitializeCounters()

    TRACKED_LANDS = {}
PENDING_LANDS = {}

for _, zoneGUID in pairs(PLAYER_ZONES) do
    LANDS_PLAYED[zoneGUID] = 0
    TRACKED_LANDS[zoneGUID] = {}
end

end

function PrintToPlayerPair(zoneGUID, message)

    local ownerColor = nil

    for color, guid in pairs(PLAYER_ZONES) do
        if guid == zoneGUID then
            ownerColor = color
            break
        end
    end

    if not ownerColor then
        return
    end
if ownerColor and Player[ownerColor].seated then
    printToColor(message, ownerColor, ownerColor)
end
    local opponent = opponentMap[ownerColor]

    if opponent and Player[opponent].seated then
        printToColor(message, opponent, ownerColor)
    end
--print("ownerColor =", ownerColor, " type =", type(ownerColor))
--print("opponent =", opponent, " type =", type(opponent))
--print("Player exists =", Player[ownerColor], " type =", type(Player[ownerColor]))
--print("Player seated =", Player[ownerColor].seated, " type =", type(Player[ownerColor].seated))
--print("Player exists =", Player[opponent], " type =", type(Player[opponent]))
--print("opponent seated =", Player[opponent].seated, " type =", type(Player[opponent].seated))
end
--------------------------------------------------
-- LAND ENTERS BATTLEFIELD
--------------------------------------------------

local function CountLand(zone, obj)
  --  print("CountLand", obj.getName())
    if obj.tag ~= "Card" then
       --  print("Return: not card")
    return
end
    
    local zoneGUID = zone.guid
    local guid = obj.getGUID()

    if TRACKED_LANDS[zoneGUID][guid] then
      --   print("Return: already tracked")
        return
    end

    if not IsLand(obj) then
        -- print("Return: not land")
        return
    end

    TRACKED_LANDS[zoneGUID][guid] = true
    LANDS_PLAYED[zoneGUID] = LANDS_PLAYED[zoneGUID] + 1
    local warning = ""

if LANDS_PLAYED[zoneGUID] > 1 then
    warning = " [FF4444](Extra land)[-]"
end


 PrintToPlayerPair(
    zoneGUID,
    ZONE_COLORS[zoneGUID]
    .. PREFIX
    .. CleanCardName(obj.getName())
    .. " (Land #"
    .. LANDS_PLAYED[zoneGUID]
    .. ")"
    .. warning
)
end

function onObjectEnterZone(zone, obj)

    if not TRACK_LAND_PLAYS then return end
    if obj == nil or obj.tag ~= "Card" then return end
   
    local zoneGUID = zone.guid
    --print("ENTER", obj.getName(), zone.guid)
    -- Ignore non-battlefield zones
    if not ZONE_COLORS[zoneGUID] then
        return
    end

    -- Ignore non-lands
    if not IsLand(obj) then
        return
    end

    -- Remember which battlefield zone the card entered.
    PENDING_LANDS[obj.getGUID()] = zoneGUID
    --print("PENDING SET", obj.getGUID(), zoneGUID)
end


function onObjectDrop(playerColor, obj)

    if not TRACK_LAND_PLAYS then return end
    if obj == nil or obj.tag ~= "Card" then return end

    local guid = obj.getGUID()
    local zoneGUID = PENDING_LANDS[guid]
  
    if not zoneGUID then
        return
    end
 -- print("DROP", guid)
--print("Pending =", PENDING_LANDS[guid])
    -- No longer pending
    PENDING_LANDS[guid] = nil
   
    -- Make sure the card is still inside the battlefield zone.
    local zone = getObjectFromGUID(zoneGUID)
    if not zone then
        return
    end

    local found = false

    for _, card in ipairs(zone.getObjects()) do
        if card.getGUID() == obj.getGUID() then
            found = true
            break
        end
    end

    if not found then
        return
    end
    --print("Calling CountLand")
    CountLand(zone, obj)

  
end




 

--------------------------------------------------
-- LAND DETECTION
--------------------------------------------------

function IsLand(card)

    if not card then
        return false
    end
    if card.is_face_down then
        return false
    end

    local name =
        string.lower(card.getName() or "")

    local desc =
        string.lower(card.getDescription() or "")

    -- Another script appends the typeline to the
    -- name field, so checking both catches every land.
    local text = name .. "\n" .. desc

    return text:find("land", 1, true) ~= nil

end

--------------------------------------------------
-- CLEAN CARD NAME
--------------------------------------------------

function CleanCardName(name)

    if not name then
        return "Unknown Card"
    end

    local newline = name:find("\n")

    if newline then
        return name:sub(1, newline - 1)
    end

    return name

end



--------------------------------------------------
-- TURN CHANGE
--------------------------------------------------

function ResetPlayerLandCount(params)

    local color = params.color
    local zoneGUID = PLAYER_ZONES[color]

    if not zoneGUID then
        return
    end

    LANDS_PLAYED[zoneGUID] = 0

    TRACKED_LANDS[zoneGUID] = {}

    PENDING_LANDS = {}
    


end


function ResetPlayerLandCount2(params)

    local color = params.color
    local zoneGUID = PLAYER_ZONES[color]

    if not zoneGUID then
        return
    end

    LANDS_PLAYED[zoneGUID] = 0

    TRACKED_LANDS[zoneGUID] = {}

    PENDING_LANDS = {}

end


--------------------------------------------------
-- CHAT COMMANDS
--------------------------------------------------

function onChat(message, sender)

    local zoneGUID = PLAYER_ZONES[sender.color]

    if not zoneGUID then
        return true
    end

    --------------------------------------------------
    -- land+X
    --------------------------------------------------
    if message == "land?" then
Wait.frames(function()
    PrintToPlayerPair(
        zoneGUID,
        ZONE_COLORS[zoneGUID]
        .. PREFIX
        .. "Current land count: "
        .. LANDS_PLAYED[zoneGUID]
    )end, 1)

    return false
end
    local add = message:match("^land%+(%d+)$")

    if add then

        add = tonumber(add)

        LANDS_PLAYED[zoneGUID] =
            LANDS_PLAYED[zoneGUID] + add
Wait.frames(function()
       PrintToPlayerPair(
    zoneGUID,
    ZONE_COLORS[zoneGUID]
    .. PREFIX
    .. "Manual +"
    .. add
    .." ( Total land count: "
    .. LANDS_PLAYED[zoneGUID]
    ..")"
)end, 1)

        return false

    end

    --------------------------------------------------
    -- land-X
    --------------------------------------------------

    local sub = message:match("^land%-(%d+)$")

    if sub then

        sub = tonumber(sub)

        LANDS_PLAYED[zoneGUID] =
            math.max(
                0,
                LANDS_PLAYED[zoneGUID] - sub
            )
Wait.frames(function()
      PrintToPlayerPair(
    zoneGUID,
    ZONE_COLORS[zoneGUID]
    .. PREFIX
    .. "Manual -"
    .. sub
    .. " ( Total land count: "
    .. LANDS_PLAYED[zoneGUID]
    .. ")"
)end, 1)

        return false

    end

    return true

end

--------------------------------------------------
-- CONTEXT MENU
--------------------------------------------------

function ToggleLandTracking(playerColor)

    TRACK_LAND_PLAYS = not TRACK_LAND_PLAYS

    if TRACK_LAND_PLAYS then

        printToAll(
            PREFIX .. "Enabled",
            "White"
        )

    else

        printToAll(
            PREFIX .. "Disabled",
            "White"
        )

    end

end



--------------------------------------------------
-- UTILITIES
--------------------------------------------------

function colorToHex(color)

    local r = math.floor(color.r * 255 + 0.5)
    local g = math.floor(color.g * 255 + 0.5)
    local b = math.floor(color.b * 255 + 0.5)

    return string.format(
        "%02X%02X%02X",
        r,
        g,
        b
    )

end

--------------------------------------------------

function DebugPrint(message)

    if not DEBUG then
        return
    end

    printToAll(
        "[DEBUG] " .. tostring(message),
        "White"
    )

end

--------------------------------------------------
-- OPTIONAL COMMANDS
--------------------------------------------------

function ResetAllCounters()

    for zoneGUID, _ in pairs(LANDS_PLAYED) do
        LANDS_PLAYED[zoneGUID] = 0
    end

    for zoneGUID, _ in pairs(LANDS_PLAYED) do
    LANDS_PLAYED[zoneGUID] = 0
    TRACKED_LANDS[zoneGUID] = {}
end

    printToAll(
        PREFIX .. "All counters reset.",
        "White"
    )

end

--------------------------------------------------

function PrintCurrentCounts()

    for color, zoneGUID in pairs(PLAYER_ZONES) do

        printToAll(

            ZONE_COLORS[zoneGUID]
            .. color
            .. ": "
            .. LANDS_PLAYED[zoneGUID],

            "White"

        )

    end

end


--------------------------------------------------
-- END OF SCRIPT
--------------------------------------------------