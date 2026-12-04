local A,clock,events,offers,whispers={},1000,{},{},{}
function time() return clock end
function UnitFullName(u) return u=='player' and 'Host' or 'Guest','Realm' end
function GetNormalizedRealmName() return 'Realm' end
function UnitIsPlayer() return true end
function UnitIsUnit() return false end
function CheckInteractDistance() return true end
function strsplit(_,s) local t={}; for v in (s..'|'):gmatch('(.-)%|') do t[#t+1]=v end; return (table.unpack or unpack)(t) end
function CreateFrame() return {RegisterEvent=function() end,SetScript=function(_,k,v) events[k]=v end} end
C_ChatInfo={RegisterAddonMessagePrefix=function() end,SendAddonMessage=function() end,SendChatMessage=function(m,c,_,n) assert(c=='WHISPER'); whispers[#whispers+1]={m,n} end}
assert(loadfile('Core.lua'))('CampfireDice',A)
events.OnEvent(nil,'PLAYER_LOGIN')
A.offerWhisper=function(n,id) offers[n]=id end
A.dismissWhisper=function(n) offers[n]=nil end
local n='Guest-Realm'
A.create(0,50); A.invite(); local id=A.game.id
A.confirmWhisper(n,id); assert(#whispers==0)
clock=1004; A.checkInvites(); assert(not offers[n])
clock=1005; A.checkInvites(); assert(offers[n]==id and #whispers==0)
A.receive(n,'ACK|'..id); assert(not offers[n]); A.confirmWhisper(n,id); assert(#whispers==0)
clock=1061; A.invite(); clock=1066; A.checkInvites(); A.confirmWhisper(n,id); assert(#whispers==1 and whispers[1][1]:find('CurseForge',1,true) and whispers[1][1]:find('50 S',1,true))
assert(whispers[1][1]:find('https://www.curseforge.com/wow/addons/campfiredice',1,true))
assert(not whispers[1][1]:find('sobald',1,true) and #whispers[1][1]<=255)
A.confirmWhisper(n,id); assert(#whispers==1)
clock=1122; offers[n]=nil; A.invite(); clock=1127; A.checkInvites(); assert(not offers[n])
clock=1400; A.invite(); clock=1405; A.checkInvites(); assert(offers[n]==id); A.cancel(); A.confirmWhisper(n,id); assert(#whispers==1)
clock=1500; A.create(0,0); A.invite(); clock=1505; A.checkInvites(); A.confirmWhisper(n,A.game.id); assert(#whispers==2 and whispers[2][1]:find('Kostenlos',1,true))
A.cancel(); clock=1900; A.create(100000,99); A.invite(); clock=1905; A.checkInvites(); A.confirmWhisper(n,A.game.id); assert(#whispers==3 and #whispers[3][1]<=255 and whispers[3][1]:find('100000 G 99 S',1,true))
print('PASS invitation checks')
A.cancel()
clock=2300
assert(A.recommendTarget()==n)
A.recommendPlayer('Other-Realm')
assert(#whispers==3)
A.recommendPlayer(n)
assert(#whispers==4 and whispers[4][1]:find('/camproll',1,true) and not A.game)
A.recommendPlayer(n)
assert(#whispers==4)
print('PASS targeted recommendation and shared cooldown')
