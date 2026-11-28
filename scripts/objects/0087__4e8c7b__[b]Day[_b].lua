local opponentMap = {
  Pink="Yellow", Yellow="Pink",
  Purple="Orange", Orange="Purple",
  White="Green", Green="White",
  Blue="Red", Red="Blue"
}

function onLoad()
  data = Global.getTable('data')
  enc = Global.getVar('Encoder')
  noencode = true
  self.createButton({
    click_function='switchState',
    function_owner=self,
    label='switch to [b]night[/b]',
    position={0,0.28,-0.5},
    scale={0.5,0.5,0.5},
    width=1600,
    height=400,
    font_size=200,
    color={0,0,0,0.7},
    font_color={1,1,1,1/0.7}
  })
end

function switchState(obj, player_color, alt_click)
  Global.setVar('dayNightClickingPlayer', player_color)  -- save before state change!
  self.setState(2)
end

function onStateChange()
    Wait.frames(function()
        local clicker = Global.getVar('dayNightClickingPlayer')
        if not clicker then return end

        local colorsToCheck = {clicker}
        if opponentMap[clicker] then
            table.insert(colorsToCheck, opponentMap[clicker])
        end

        for _,ply in pairs(colorsToCheck) do
            if data[ply] then
            for _,card in pairs(data[ply].playmat.getObjects()) do
                if card~=self and card.getName()~='[b]Day[/b]' and card.type=='Card' and card.getDescription():lower():match('nightbound') then
                local states=card.getStates()
                for _,state in pairs(states) do
                    if state.description:lower():match('daybound') then
                    card=card.setState(state.id)
                    enc.call("APIencodeObject",{obj=card})
                    enc.call("APIrebuildButtons",{obj=card})
                    Wait.time(function() card.highlightOn({1,1,0.5},0.1) end,0.2,5)
                    end
                end
                end
            end
            end
        end
    end, 1)
end