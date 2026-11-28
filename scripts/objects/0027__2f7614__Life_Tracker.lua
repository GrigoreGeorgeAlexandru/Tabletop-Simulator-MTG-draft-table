--By Amuzet
--polished/updated by π

mod_name,version='LifeTracker',1
author='76561198045776458'
local opponentMap = {
  Pink="Yellow", Yellow="Pink",
  Purple="Orange", Orange="Purple",
  White="Green", Green="White",
  Blue="Red", Red="Blue"
}


function wait(t)
  local s=os.time()
  repeat coroutine.yield(0) until os.time()>s+t
end

function sL(l,n)
    plus=''
    if n~=nil then
      if n>0 then plus='+' end
      if n==0 then
        n=nil
      end
    end
	self.editButton({index=ind,label=''..plus..(n or'')..'\n'..l..'\n'})
    if slID~=nil then
      Wait.stop(slID)
    end
    slID=Wait.time(function() self.editButton({index=ind,label='\n'..l..'\n'}) end, 3)
end

function option(o,c,a)
  local n=1
  if a then
    n=-n
  end
  click_changeValue(o,c,n)
end

function click_changeValue(obj, color, val)
  -- if color==owner or Player[color].admin then    -- let anyone click?
    local C3=count
    count=count+val
    local C1=count
    function clickCoroutine()
      if not C2 then
        C2=C3
      end
      sL(count,(count-C2))
      wait(1)
      if C2 and C1==count then
        local gl='lost'
        if C1>C2 then
          gl='gained'
        end
        if C1~=C2 then
          sL(count)
          local t=txt:format(gl,math.abs(count-C2),count)
          printToPlayers(t,ownerRGB)
          log(t)
        end
        C2=nil
      end
    return 1
    end
    startLuaCoroutine(self,'clickCoroutine')
   
  -- end
end

local lCheck={
  ['extort_']=function(n,c)
    if c==owner then
      nseated=0
      for _,p in pairs(Player.getPlayers()) do
        if opponentMap[p.color] == owner then
          nseated=nseated+1
          count=count+n
        end
      end
      return count,'extorted opponent for',n*nseated
    elseif opponentMap[c] == owner then
      return count-n,false,n
    end
  end,
  ['drain_']=function(n,c)
    if c==owner then
      return count+n,'drained opponent for',n
    elseif opponentMap[c] == owner then
      return count-n,false,-1*n
    end
  end,
  ['opp_loses_']=function(n,c)
    if c==owner then
      return count,'opponent lost',nil
    elseif opponentMap[c] == owner then
      return count-n,false,-1*n
    end
  end,
  ['we_lose_']=function(n,c)
    if opponentMap[c] == owner or c == owner then
      return count-n,'made both players lose',-1*n
    end
  end,
  ['double_life_']=function(n,c)
    if c==owner then
      return count*2^n,'doubled their life this many times:',nil
    end
  end,
  ['reset_life_']=function(n,c)
    if c==owner then
      return n,'reset both life totals to',nil
    else 
      return n,false,nil
    end
   
  end,
  ['set_life_']=function(n,c)
    if c==owner then
      return n,'life total changed by '..math.abs(n-count)..'. Setting it to',nil
    end
  end,
  -- ['test_']=function(n,c)return count end,
}

function onChat(msg,player)
  if msg:find('[ _]%-?%d+') then
    local m=msg:lower():gsub(' ','_')
    local a,sl,t,n=false,false,'',tonumber(m:match('%-?%d+'))
    for k,f in pairs(lCheck) do
      if m:find(k..'%-?%d+') then
        a,t,nn=f(n,player.color)
        if a then
          count=a
          sL(count,nn)
        break
        else
          return msg
        end
      end
    end
   
    if t and t~='' then
      broadcastToPlayers(player.color..'[999999] '..t..' [-]'..n,ownerRGB)
      -- sL(count,count-JSON.decode(self.script_state).c)
      return false
    end
  end
end




function onload(s)
  --Loads the tracking for if the game has started yet
  owner=self.getDescription()
  ownerRGB=Color.fromString(owner)
  ref_type="life"
  txt=owner..' [888888]%s %s '..ref_type..'.[-] |%s|'
  local clr={100,100,100}
  self.setColorTint(stringColorToRGB(owner))
  if s~=''then local ld=JSON.decode(s);count=ld.c else count=20 end
  self.createButton({tooltip='Left-click to +1\nRight-click to -1',click_function='option',function_owner=self,position={0,y,z},scale={0.9,1,0.9},height=750,width=950,font_size=1000,label='\n'..count..'\n',color=g,font_color={100,100,100}})
  for i,v in ipairs({
      {n=2,l='+2',p={x,y,z+0.2}},
      {n=4,l='+4',p={-x,y,z+0.2}},
      {n=3,l='+3',p={x+0.1,y,z-0.3}},
      {n=5,l='+5',p={-x-0.1,y,z-0.3}}})do
    local fn='valueChange'..i
    self.setVar(fn,function(o,c,a)local b=1 if a then b=-1 end click_changeValue(o,c,v.n*b)end)
    self.createButton({tooltip='Left-click for +'..v.n..'\nRight-click for -'..v.n,label=v.l,position=v.p,click_function=fn,function_owner=self,height=800,width=800,font_size=700,color={0,0,0},scale={0.3,1,0.3},font_color={100,100,100}})
  end

	self.createButton({
		label='[Ṟ]',
		click_function='resetLife',
		tooltip='reset life',
		function_owner=self,
		position={0,0.2,0.5},
		height=800,
		width=800,
		alignment = 3,
		scale={0.3,1,0.3},
		font_size=700,
		font_color={100,100,100,0.5},
		color={0,0,0},
	})
end

function resetLife(obj,color)
	sL(20,0)
	count=20
	printToPlayers(owner..'[999999] reset their life to [-]|'..count..'|',ownerRGB)

end

self.max_typed_number=999
function onNumberTyped(col,int)
  local n=int-count
  sL(int,n)
  if tID~=nil then Wait.stop(tID) end
  tID=Wait.time(function()
    if int~=count then
      count=int
      local tx=' lost '
      if n>0 then tx=' gained ' end
      printToPlayers(owner..'[999999]'..tx..math.abs(n)..' life [-]|'..count..'|',ownerRGB)
	  
    end
  end, 3)
end

function null()
end

mode,ref_type,owner,x,y,z,g,C2='','','',1.1,0.11,-0.3,{0,0,0},nil


function broadcastToPlayers(msg)
  if owner and Player[owner].seated then
    broadcastToColor(msg, owner, ownerRGB)
  end
    local opponent = opponentMap[owner]
    if opponent and Player[opponent].seated then
        broadcastToColor(msg, opponent, ownerRGB)
    end
end


function printToPlayers(msg)
  if owner and Player[owner].seated then
    printToColor(msg, owner, ownerRGB)
  end
    local opponent = opponentMap[owner]
    if opponent and Player[opponent].seated then
        printToColor(msg, opponent, ownerRGB)
    end
end