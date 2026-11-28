-- Made by Barbedpilot / Butcherd By Hellhorde

-- Helper variables
count = 0
seconds = 0
minutes = 0
active = false

-- Modifiable settings
baseName = "[949494][b] Trash Can[-][/b]" -- Item name without timer
timerMax = 30 -- Timer's max time in SECONDS
randomVariant = false -- False: Deletes all items at the end of timer | True: Deletes random item at the end of timer
updateVariant = true -- False: Doesn't update timer when an item is added | True: Updates timer when an item is added




-- Code (Lacking comments due to me typing all of this and then accidentally forgetting to save) :)
-- Pretty easily understandable if you know what you're doing. If not, sorry.

function onLoad()
  reset()
end

function onFixedUpdate()
  if active then
    count = count + 1
    if count >= 90 then
      count = 0
      seconds = seconds - 1
      if seconds < 0 then
        seconds = 59
        if minutes <= 0 then
          reset()
          return
        else
          minutes = minutes - 1
        end
      end
      self.setName(baseName..timerString())
    end
  end
end

function reset()
  active = false
  self.setName(baseName)
  if randomVariant then
    if #self.getObjects() > 0 then
      self.takeObject(self.getObjects()[math.random(#self.getObjects())]).destruct()
    end
  else
    for k, obj in ipairs(self.getObjects()) do
      self.takeObject(obj).destruct()
    end
  end
  resetTimer()
  if #self.getObjects() > 0 then
    self.setName(baseName..timerString())
    active = true
  end
end

function resetTimer()
  count = 0
  minutes = math.floor(timerMax/60)
  seconds = timerMax%60
end

function timerString()
  str = " ["..minutes..":"
  if seconds <= 9 then
    str = str.."0"..seconds
  else
    str = str..seconds
  end
  return str.."]"
end

function tryObjectEnter(enter_object)
  if not active then
    active = true
  else
    if updateVariant then
      resetTimer()
    end
  end
  self.setName(baseName..timerString())
  return true
end

function onObjectLeaveContainer(container, leave_object)
  if #self.getObjects() == 0 then
    reset()
  end
end
