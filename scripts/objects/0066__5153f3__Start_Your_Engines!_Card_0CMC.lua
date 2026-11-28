-- ═══════════════════════════════════════════════════════════════════
--  Start Your Engines! — Speed Tracker for Tabletop Simulator
--  Adapted from the LTR "The Ring" temptation tracker
-- ═══════════════════════════════════════════════════════════════════
--
--  HOW TO USE
--  ──────────
--  Speed counter (top of card, above the circles)
--    Left-click  → increase speed by 1
--    Right-click → decrease speed by 1
--
--  Speed circles (1 / 2 / 3 in the artwork)
--    Left-click on an unlit circle → jump to that speed
--    Left-click on the active circle → step speed down by 1
--
--  At speed 4 (max) the card flips automatically.
--  Right-click the "4" on the back face to step speed back down.
--  The card flips back when speed drops below 4.
--
--  TUNING
--  ──────
--  If the circle overlays don't align with the printed circles,
--  tweak the Z values in circlePositions:
--    More negative Z → moves overlay toward top of card
--    More positive Z → moves overlay toward bottom of card
--
--  If the "4" button doesn't appear on the back face at max speed,
--  change the back-face button's Y from 0.28 to -0.28.
-- ═══════════════════════════════════════════════════════════════════

function onLoad()
  enc = Global.getVar('Encoder')
  noencode=true
  speed = tonumber(self.memo) or 0

  -- Overlay colours
  colActive   = {0, 0, 0, 0.05}  -- speed reached     : nearly transparent
  colInactive = {0, 0, 0, 0.88}  -- speed not reached : dark overlay

  -- Local positions of the three numbered circles on the card artwork.
  -- Calibrated from the Ring script's known positions (counter at Z=-0.9,
  -- text rows 0.055→1.1). Adjust Z if overlays need repositioning.
  circlePositions = {
    {0, 0.28, -1.16},   -- "1" circle  (top)
    {0, 0.28, -0.68},   -- "2" circle  (middle)
    {0, 0.28,  -0.2},   -- "3" circle  (lower)
  }

  -- Restore correct flip state after a save/load
  if speed >= 4 and not self.is_face_down then
    self.flip()
  elseif speed < 4 and self.is_face_down then
    self.flip()
  end

  createButtons()
end

-- ─── rebuild all interactive buttons to match current speed ─────
function createButtons()
  self.memo = tostring(speed)
  self.clearButtons()

  if not self.is_face_down then
    -------------------------------------------------------------
    -- FRONT FACE: three circle overlays + speed counter
    -------------------------------------------------------------

    -- Speed circles — dark overlay until that speed is reached
    for i = 1, 3 do
      local col = (speed >= i) and colActive or colInactive
      self.createButton({
        click_function = 'pressCircle' .. i,
        function_owner = self,
        label          = '',
        font_size      = 300,
        tooltip        = 'Speed ' .. i,
        position       = circlePositions[i],
        scale          = {0.5, 0.5, 0.5},
        width          = 380,
        height         = 380,
        color          = col,
        hover_color    = col,
      })
    end

    -- Speed counter (upper-centre, above the circles)
    self.createButton({
      click_function = 'changeSpeed',
      function_owner = self,
      label          = tostring(speed),
      font_size      = 550,
      font_color     = {1, 1, 1, 100},
      tooltip        = 'Speed ' .. tostring(speed)
                       .. ' / 4  |  Left-click: +1  |  Right-click: -1',
      position       = {0, 0.28, 0.3},
      scale          = {0.5, 0.5, 0.5},
      width          = 350,
      height         = 350,
      color          = {0, 0, 0, 0},
      hover_color    = {0, 0, 0, 0},
    })

  else
    -------------------------------------------------------------
    -- BACK FACE: max-speed indicator (speed 4)
    -- If this button doesn't appear, change Y: 0.28 → -0.28
    -------------------------------------------------------------
    self.createButton({
      click_function = 'changeSpeed',
      function_owner = self,
      label          = '4',
      font_size      = 700,
      font_color     = {1, 0.8, 0, 100},
      tooltip        = 'MAX SPEED!  |  Right-click to decrease speed',
      position       = {0, 0.28, 0},
      scale          = {0.5, 0.5, 0.5},
      width          = 600,
      height         = 600,
      color          = {0, 0, 0, 0},
      hover_color    = {0, 0, 0, 0},
    })
  end
end

-- ─── clamp speed, flip card at threshold, rebuild buttons ───────
function setSpeed(s)
  speed = math.max(0, math.min(4, s))

  if speed >= 4 and not self.is_face_down then
    self.flip()                   -- flip to back at max speed
  elseif speed < 4 and self.is_face_down then
    self.flip()                   -- flip back to front when speed drops
  end

  createButtons()
end

-- ─── counter button: left-click +1, right-click -1 ──────────────
function changeSpeed(obj, ply, alt)
  setSpeed(alt and speed - 1 or speed + 1)
end

-- ─── circle buttons ──────────────────────────────────────────────
-- Left-clicking an unlit circle jumps to that speed.
-- Left-clicking the currently active circle steps speed down by 1.

function pressCircle1(obj, ply)
  setSpeed(speed == 1 and 0 or 1)
end

function pressCircle2(obj, ply)
  setSpeed(speed == 2 and 1 or 2)
end

function pressCircle3(obj, ply)
  setSpeed(speed == 3 and 2 or 3)
end