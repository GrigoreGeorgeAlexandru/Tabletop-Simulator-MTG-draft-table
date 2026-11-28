-- Perfect Shuffle Button
-- Attach this script to any object in TTS (chip, tile, custom object, etc.)
-- Clicking it shuffles the clicking player's library deck using 10 passes of
-- Fisher-Yates with a fresh RNG seed each pass for maximum entropy.
--
-- Searches for a deck near the button's position — no configuration needed.

local PASSES         = 10   -- number of Fisher-Yates passes
local FRAMES_BETWEEN = 3    -- frames to wait between passes for spawnObjectData to settle
local COOLDOWN_SECS  = 3    -- minimum seconds between shuffles
local SEARCH_RADIUS  = 5    -- TTS units to search around the button for a deck

local lastShuffleTime = {}

--------------------------------------------------------------------------------
function onload()
  self.createButton({
    click_function = "onShuffleClick",
    function_owner = self,
    label          = "Perfect\nShuffle",
    position       = {0, 0.1, 0},
    rotation       = {0, 0, 0},
    width          = 1000,
    height         = 700,
    font_size      = 140,
    color          = {0.08, 0.08, 0.08},
    font_color     = {1, 1, 1},
    tooltip        = "Shuffles your library with " .. PASSES .. " Fisher-Yates passes",
  })
end

--------------------------------------------------------------------------------
function onShuffleClick(obj, playerColor, altClick)
  local now = os.time()
  local last = lastShuffleTime[playerColor] or 0
  local elapsed = now - last
  if elapsed < COOLDOWN_SECS then
    local remaining = math.ceil(COOLDOWN_SECS - elapsed)
    Player[playerColor].broadcast("[Perfect Shuffle] On cooldown — wait " .. remaining .. "s.", {1, 0.7, 0.2})
    return
  end

  local deck = getNearbyDeck(self.getPosition())
  if not deck then
    Player[playerColor].broadcast("[Perfect Shuffle] No deck found nearby.", {1, 0.5, 0})
    return
  end

  lastShuffleTime[playerColor] = now
  local deckPos = deck.getPosition()
  Player[playerColor].broadcast("[Perfect Shuffle] Shuffling... (" .. PASSES .. " passes)", {0.5, 0.9, 0.5})
  runPass(playerColor, deckPos, PASSES)
end

--------------------------------------------------------------------------------
-- Recursive shuffle: runs one Fisher-Yates pass, waits for the new deck
-- object to register at the same position, then calls itself for the next pass.
function runPass(playerColor, deckPos, remaining)
  if remaining <= 0 then
    Player[playerColor].broadcast("[Perfect Shuffle] Done!", {0.5, 0.9, 0.5})
    return
  end

  local deck = getNearbyDeck(deckPos)
  if not deck then
    Player[playerColor].broadcast("[Perfect Shuffle] Deck lost during shuffle — stopped at pass " .. (PASSES - remaining + 1), {1, 0.5, 0})
    return
  end

  -- Fresh seed every pass: os.clock() gives sub-second CPU time,
  -- combined with os.time() and the pass counter for uniqueness
  math.randomseed(os.time() * 1000 + math.floor(os.clock() * 100000) + remaining)
  math.random() math.random() math.random()  -- discard first 3 values to avoid LCG bias

  -- Fisher-Yates on both ContainedObjects and DeckIDs in lockstep
  local deckData = deck.getData()
  local cards    = deckData.ContainedObjects
  local ids      = deckData.DeckIDs

  for i = #cards, 2, -1 do
    local j    = math.random(i)
    cards[i], cards[j] = cards[j], cards[i]
    ids[i],   ids[j]   = ids[j],   ids[i]
  end

  -- Capture position/rotation, destroy old deck, instantly respawn shuffled
  local pos = deck.getPosition()
  local rot = deck.getRotation()
  deck.destruct()
  spawnObjectData({ data = deckData, position = pos, rotation = rot })

  -- Wait for spawnObjectData to settle, then run the next pass
  Wait.frames(function()
    runPass(playerColor, deckPos, remaining - 1)
  end, FRAMES_BETWEEN)
end

--------------------------------------------------------------------------------
-- Returns the nearest Deck within SEARCH_RADIUS of a given position, or nil
function getNearbyDeck(pos)
  local nearest = nil
  local nearestDist = math.huge
  for _, obj in pairs(getAllObjects()) do
    if obj.type == "Deck" then
      local op = obj.getPosition()
      local dx = op.x - pos.x
      local dz = op.z - pos.z
      local d = math.sqrt(dx*dx + dz*dz)
      if d < SEARCH_RADIUS and d < nearestDist then
        nearestDist = d
        nearest = obj
      end
    end
  end
  return nearest
end
