local pendingButtons={}
local function object()
 local o={children={},visible=true}
 return setmetatable(o,{__index=function(self,key)
  if key=='SetScript' then return function(_,evt,callback) self[evt]=callback end end
  if key=='SetText' then return function(_,value) self.value=value end end
  if key=='Hide' then return function() self.visible=false end end
  if key=='IsShown' then return function() return self.visible end end
  if key=='Show' then return function() self.visible=true end end
  if key=='Enable' then return function() self.disabled=false end end
  if key=='Disable' then return function() self.disabled=true end end
  if key=='CreateTexture' or key=='CreateFontString' then return function()
   local child=object(); self.children[#self.children+1]=child; return child
  end end
  if key=='GetFrameLevel' then return function() return 1 end end
  return function() end
 end})
end
local named={}
function CreateFrame(kind,name,parent)
 local f=object()
 if name then named[name]=f end
 if parent then parent.children[#parent.children+1]=f end
 if kind=='Button' then pendingButtons[#pendingButtons+1]=f end
 return f
end
StaticPopupDialogs,SlashCmdList={},{}
Minimap=object()
local clock=1000
function time() return clock end
local own='Host-Realm'
local withdrawn
local A={curseForgeURL='https://www.curseforge.com/wow/addons/campfiredice',maxPlayers=10,me=function() return own end,
 money=function(s) return string.format('%d G %02d S',math.floor(s/100),s%100) end}
function A.openInvites(g)
 if g.invited['Late-Realm'] then return 1,{'Late-Realm'} end
 return 0,{}
end
function A.withdrawInvite(name) withdrawn=name end
function GetLocale() return 'deDE' end
assert(loadfile('Locale.lua'))('CampfireDice',A)
assert(loadfile('UI.lua'))('CampfireDice',A)
assert(SLASH_CAMPFIREDICE1=='/camproll' and SLASH_CAMPFIREDICE2=='/cdice')
assert(not A.frame:IsShown())
SlashCmdList.CAMPFIREDICE()
assert(A.frame:IsShown())
named.CampfireDiceMinimapButton:OnClick()
assert(not A.frame:IsShown())
named.CampfireDiceMinimapButton:OnClick()
assert(A.frame:IsShown())
local function visible(root,value)
 for _,child in ipairs(root.children) do
  if child.visible and (rawget(child,'value')==value or visible(child,value)) then return true end
 end
end

A.game={id='1',phase='lobby',host='Host-Realm',stake=275,
 players={['Host-Realm']={},['Guest-Realm']={},['Third-Realm']={lobbyReady=true}},invited={['Late-Realm']=1060}}
A.frame:Show()
A.render()
assert(visible(A.frame,'Ich bin bereit') and visible(A.frame,'Nicht bereit'))
assert(visible(A.frame,'2 G 75 S') and visible(A.frame,'1 von 3 bereit'))
assert(visible(A.frame,'Late') and visible(A.frame,'Läuft ab in 60 s'))
clock=1001
A.updateInviteTimers()
assert(visible(A.frame,'Läuft ab in 59 s'))
for _,button in ipairs(pendingButtons) do
 if rawget(button,'invitedName')=='Late-Realm' then
  assert(button.visible)
  button:OnClick()
 end
end
assert(withdrawn=='Late-Realm')
own='Guest-Realm'
A.render()
assert(visible(A.frame,'Late'))
for _,button in ipairs(pendingButtons) do
 if rawget(button,'invitedName')=='Late-Realm' then assert(not button.visible) end
end
A.game.invited={}
A.game.players['Host-Realm'].lobbyReady=true
A.render()
assert(visible(A.frame,'2 von 3 bereit') and not visible(A.frame,'Late'))

A.game.phase='pick'
A.game.deadline=clock+120
A.game.players['Host-Realm'].ready=true
A.render()
assert(visible(A.frame,'Bereit') and visible(A.frame,'Wählt') and not visible(A.frame,'Nicht bereit'))
assert(visible(A.frame,'ZAHLEN BESTÄTIGT') and visible(A.frame,'1 von 3'))
assert(visible(A.frame,'Noch 2:00'))
clock=clock+106
A.updateInviteTimers()
assert(visible(A.frame,'Noch 0:14'))
A.game.phase='roll'
A.game.players['Host-Realm'].rolled=true
A.render()
assert(visible(A.frame,'Gewürfelt') and visible(A.frame,'Würfelt noch'))
assert(visible(A.frame,'WÜRFE BESTÄTIGT') and visible(A.frame,'1 von 3'))
A.game.phase='tie'
A.game.tied={['Host-Realm']=true,['Guest-Realm']=true}
A.game.players['Host-Realm'].tieRolled=true
A.render()
assert(visible(A.frame,'STICHWÜRFE BESTÄTIGT') and visible(A.frame,'1 von 2'))
A.game.phase='done'
A.game.winner='Host-Realm'
A.game.payout=550
A.game.players['Host-Realm'].choice=40
A.game.players['Host-Realm'].roll=42
A.render()
assert(visible(A.frame,'Deine offene Zahlung an Host beträgt 2 G 75 S.\nZahle per Handel.'))
assert(visible(A.frame,'Mit Gewinner handeln') and visible(A.frame,'TEILNEHMER DIESER RUNDE · 3'))
own='Host-Realm'
A.render()
assert(visible(A.frame,'Du erhältst 5 G 50 S von den Mitspielern.\nJeder zahlt dir 2 G 75 S per Handel.'))
assert(visible(A.frame,'Revanche mit derselben Gruppe') and not visible(A.frame,'Mit Gewinner handeln'))
assert(visible(A.frame,'5 G 50 S') and visible(A.frame,'Zahl 40 · Wurf 42'))
assert(not visible(A.frame,'Noch 0:14'))
print('PASS lobby and round UI')
