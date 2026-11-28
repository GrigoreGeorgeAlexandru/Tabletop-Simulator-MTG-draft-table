podGUID = "03e6e2"
thisPlayer = ""

function onLoad()
    self.addTag("Playmat")
    self.interactable = false
    self.setColorTint({1,1,1,0})
    thisPlayer = self.getDescription()
end

function refreshTint(data)

    if data.pod ~= podGUID then
        return
    end

    local pod = getObjectFromGUID(podGUID)
    if not pod then return end
    if not pod.call("isGameActive") then
        self.setColorTint({1,1,1,0})
        return
    end

    local players = pod.call("getTurn")

    local active = false

    for _, p in ipairs(players) do
        if p.color == thisPlayer then
            active = true
            break
        end
    end

    if active then
        local rgb = stringColorToRGB(thisPlayer)
        self.setColorTint({rgb.r, rgb.g, rgb.b, 0.075})
    else
        self.setColorTint({1,1,1,0})
    end
end