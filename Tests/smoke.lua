local A={}; local clock=1000; local target='Guest'; local events={}; local messages={}; local rolls=0
function time() return clock end
function UnitFullName(u) return u=='player' and 'Host' or target,'Realm' end
function GetNormalizedRealmName() return 'Realm' end
function UnitIsPlayer() return true end
function UnitIsUnit() return false end
function CheckInteractDistance() return true end
function RandomRoll(a,b) assert(a==1 and b==100); rolls=rolls+1 end
function strsplit(sep,s) local t={}; for v in (s..sep):gmatch('(.-)'..'%|') do t[#t+1]=v end; return (table.unpack or unpack)(t) end
function CreateFrame() return {RegisterEvent=function() end,SetScript=function(_,k,v) events[k]=v end} end
C_ChatInfo={RegisterAddonMessagePrefix=function() end,SendAddonMessage=function(_,m,_,n) messages[#messages+1]={m,n} end}
assert(loadfile('Core.lua'))('CampfireDice',A)
events.OnEvent(nil,'PLAYER_LOGIN')
local tests=0
local function check(x) assert(x); tests=tests+1 end
A.create(-1,0); check(A.game==nil)
A.create(1,100); check(A.game==nil)
A.create(0,0); check(A.game.stake==0); A.cancel()
A.create(2,50); local g=A.game; local id=g.id; check(g.stake==250)
A.ready(); A.receive('Guest-Realm','LOBBY_READY|'..A.game.id); check(g.phase=='lobby')
A.receive('Intruder-Realm','JOIN|'..id); check(not g.players['Intruder-Realm'])
A.invite(); A.receive('Guest-Realm','JOIN|'..id); check(g.players['Guest-Realm']~=nil)
A.ready(); A.receive('Guest-Realm','LOBBY_READY|'..A.game.id); check(g.phase=='pick')
A.pick(0); check(not g.choice)
A.pick(42); check(g.choice==42)
A.receive('Guest-Realm','READY|'..id); check(g.phase=='roll')
A.roll(); A.roll(); check(rolls==1)
A.receive('Host-Realm','RESULT|'..id..'|42|42'); A.receive('Guest-Realm','RESULT|'..id..'|50|52'); check(g.winner=='Host-Realm'); check(#CampfireDiceDB.history==1)
A.receive('Host-Realm','WIN|'..id..'|Host-Realm'); check(#CampfireDiceDB.history==1)
A.cancel(); A.create(0,50); A.invite(); id=A.game.id; A.receive('Guest-Realm','JOIN|'..id); A.receive('Guest-Realm','LEAVE|'..id); check(A.game and not A.game.players['Guest-Realm']); A.cancel()
A.receive('Guest-Realm','INV|123-456|50'); check(A.pending~=nil); clock=clock+61; events.OnUpdate(nil,1); check(A.pending==nil)
A.create(0,10); A.invite(); g=A.game; id=g.id; A.receive('Guest-Realm','JOIN|'..id); A.ready(); A.receive('Guest-Realm','LOBBY_READY|'..A.game.id); A.pick(40); A.receive('Guest-Realm','READY|'..id)
A.receive('Host-Realm','RESULT|'..id..'|40|42'); A.receive('Guest-Realm','RESULT|'..id..'|50|48'); check(g.phase=='tie')
A.receive('Host-Realm','TR|'..id..'|60|1'); A.receive('Guest-Realm','TR|'..id..'|60|1'); check(g.phase=='tie' and g.tieRound==2)
A.receive('Guest-Realm','TR|'..id..'|99|1'); check(not g.players['Guest-Realm'].tie)
A.receive('Host-Realm','TR|'..id..'|90|2'); A.receive('Guest-Realm','TR|'..id..'|80|2'); check(g.winner=='Host-Realm'); check(#CampfireDiceDB.history==2)
A.cancel(); A.create(0,10); events.OnUpdate(nil,1); clock=clock+301; events.OnUpdate(nil,1); check(A.game==nil)
print('PASS: '..tests..' assertions')
A.cancel(); A.create(3,25); A.invite(); local rg=A.game; A.receive('Guest-Realm','JOIN|'..rg.id); A.ready(); A.receive('Guest-Realm','LOBBY_READY|'..A.game.id); A.pick(42); A.receive('Guest-Realm','READY|'..rg.id); A.receive('Host-Realm','RESULT|'..rg.id..'|42|42'); A.receive('Guest-Realm','RESULT|'..rg.id..'|50|52'); assert(rg.phase=='done'); assert(CampfireDiceDB.stats.wins>=1); local old=rg.id; A.rematch(); assert(A.game.phase=='lobby' and A.game.stake==325 and A.game.id~=old); assert(not A.game.players['Guest-Realm']); print('PASS RC6 stats and rematch')
