function onLoad(saved_data)

  --Wait.time(function() broadcastToAll('now with playmats (type [i]playmat imageURL[/i] into chat)') end, 3)

  if saved_data and saved_data~='' then
    playmats=JSON.decode(saved_data)
  else
    playmats={}
  end


  deckDirs = Global.getTable('deckDirs')

end

function onChat(message, player)
  ply=player.color
  if message:match('^[Pp]laymat ') then
    local imageURL = message:match('^[Pp]laymat (.*)')
    if imageURL and imageURL:lower()=='none' then
       deletePlaymat(ply)
	   return false
    elseif imageURL and imageURL~='' then
      makePlaymat(ply,imageURL)
    end
    return false
  end
end
function deletePlaymat(ply)

    if not playmats[ply] then
        return
    end

    if type(playmats[ply]) == "string" then
        local obj = getObjectFromGUID(playmats[ply])
        if obj then
            obj.destruct()
        end

    elseif type(playmats[ply]) == "table" then
        for _, guid in pairs(playmats[ply]) do
            local obj = getObjectFromGUID(guid)
            if obj then
                obj.destruct()
            end
        end
    end

    playmats[ply] = nil
    self.script_state = JSON.encode(playmats)

end


function spawnPlaymatObject(json, pos, rot, ply)

   spawnObjectJSON({
    json = json,
    position = pos,
    rotation = rot,
    callback_function = function(obj)

        table.insert(playmats[ply], obj.getGUID())
		

        spawnZoneMarker(obj, ply, exileJSON,     10.27, -2.39)
        spawnZoneMarker(obj, ply, libraryJSON,   10.26,  1.26)
        spawnZoneMarker(obj, ply, graveyardJSON, 10.26,  4.91)

        self.script_state = JSON.encode(playmats)
    end,
})

end


function spawnZoneMarker(playmat, ply, json, rightOffset, forwardOffset)

    local pos =
        playmat.getPosition()
        + playmat.getTransformRight():scale(rightOffset)
        + playmat.getTransformForward():scale(forwardOffset)

    pos.y = 0.77

    spawnObjectJSON({
        json = tintJSON(json, ply),
        position = pos,
        rotation = playmat.getRotation(),
        callback_function = function(obj)
            table.insert(playmats[ply], obj.getGUID())
			
        end
    })

end


function tintJSON(json, ply)

    local data = JSON.decode(json)

    local c = stringColorToRGB(ply)

    data.ColorDiffuse = {
        r = c[1],
        g = c[2],
        b = c[3]
    }

    return JSON.encode(data)

end
function makePlaymat(ply, imageURL)

    Player[ply].broadcast(
        'attempting to set playmat image to [3366CC]' .. imageURL ..
        '\n[999999]type [i]playmat none[/i] to remove it'
    )

    -- Delete previous playmat and markers
  deletePlaymat(ply)
playmats[ply] = {}

    local safeURL = imageURL:gsub("%%", "%%%%")

local json = playmatJSON:gsub(
    '"DiffuseURL": "",',
    '"DiffuseURL": "' .. safeURL .. '",'
)

    local hand = Player[ply].getHandTransform(1)

    local matPos = hand.position
        + hand.right * -1.84 * deckDirs[ply]
        + hand.forward * 15.19
    matPos.y = 0.76

    local matRot = hand.rotation + vector(0,180,0)

    spawnPlaymatObject(json, matPos, matRot, ply)



    self.script_state = JSON.encode(playmats)
end

playmatJSON=[[
{
  "Name": "Custom_Model",
  "Transform": {
    "scaleX": 0.542,
    "scaleY": 0.01,
    "scaleZ": 0.657
  },
  "Nickname": "Art Playmat",
  "ColorDiffuse": {
    "r": 1.0,
    "g": 1.0,
    "b": 1.0
  },
  "Locked": true,
  "CustomMesh": {
     "MeshURL": "https://steamusercontent-a.akamaihd.net/ugc/1836915629434005463/4A116D90A14B8CA9CC50E2C4098B4C13E17E3557/",
    "DiffuseURL": "",
    
    "MaterialIndex": 3,
    "TypeIndex": 4,
    "CustomShader": {
      "SpecularColor": {
        "r": 0.0,
        "g": 0.0,
        "b": 0.0
      },
      "SpecularIntensity": 10.0,
      "SpecularSharpness": 2.0,
      "FresnelStrength": 0.0,
    },
  },
  "LuaScript": "function onload() self.interactable=false end",
}
]]


zoneBaseJSON=[[
{
  "Name":"Custom_Model",
  "Transform":{
    "scaleX":1.25,
    "scaleY":1.25,
    "scaleZ":1.25
  },
  "ColorDiffuse": {
    "r": 1.0,
    "g": 1.0,
    "b": 1.0
  },
  "Locked":true,
  "CastShadows":true,
  "CustomMesh":{
    "MeshURL":"https://steamusercontent-a.akamaihd.net/ugc/1646593864316002009/B0582AB1A0AB0FEAF9FE1F53B3840D95399AF0E7/",
    "DiffuseURL":"",
    "MaterialIndex":3,
    "TypeIndex":4,
    "CustomShader":{
      "SpecularColor":{"r":0,"g":0,"b":0},
      "SpecularIntensity":10,
      "SpecularSharpness":2,
      "FresnelStrength":0
    }
  },
  "LuaScript":"function onload() self.interactable=false end"
}
]]


exileJSON = zoneBaseJSON:gsub(
    '"DiffuseURL":""',
    '"DiffuseURL":"https://steamusercontent-a.akamaihd.net/ugc/2055372754489370096/89EB2A4310596BB310882DE6E3C31DA6558C25A9/"'
)

libraryJSON = zoneBaseJSON:gsub(
    '"DiffuseURL":""',
    '"DiffuseURL":"https://steamusercontent-a.akamaihd.net/ugc/2055372754489370016/639BC1D5136D67091A483C61C338281B199B1F7C/"'
)

graveyardJSON = zoneBaseJSON:gsub(
    '"DiffuseURL":""',
    '"DiffuseURL":"https://steamusercontent-a.akamaihd.net/ugc/2055372754489370055/58A5BEF010A013321050070455321BD50BFF736D/"'
)