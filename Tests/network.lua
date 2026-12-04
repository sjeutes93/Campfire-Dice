local queue, clients, clock = {}, {}, 1000
local function client(name,target)
 local a,events={},{}
 local e=setmetatable({}, {__index=_G}); e._G=e
 e.time=function() return clock end
 e.UnitFullName=function(u) return u=='player' and name or target,'Realm' end
 e.UnitName=function() return name end
 e.GetNormalizedRealmName=function() return 'Realm' end
 e.UnitIsPlayer=function() return true end; e.UnitIsUnit=function() return false end; e.CheckInteractDistance=function() return true end
 e.RandomRoll=function() end; e.RANDOM_ROLL_RESULT='%s rolls %d (%d-%d)'
 e.strsplit=function(_,s) local t={}; for v in (s..'|'):gmatch('(.-)%|') do t[#t+1]=v end; return (table.unpack or unpack)(t) end
 e.CreateFrame=function() return {RegisterEvent=function() end,SetScript=function(_,k,v) events[k]=v end} end
 e.C_ChatInfo={RegisterAddonMessagePrefix=function() end,SendAddonMessage=function(_,m,_,n) assert(#m<=255); queue[#queue+1]={n,name..'-Realm',m} end}
 local chunk;if setfenv then chunk=assert(loadfile('Core.lua'));setfenv(chunk,e) else chunk=assert(loadfile('Core.lua','t',e)) end
 chunk('CampfireDice',a); events.OnEvent(nil,'PLAYER_LOGIN'); clients[name..'-Realm']=a; return a,events,e
end
local function flush() local n=0; while #queue>0 do n=n+1; assert(n<1000); local m=table.remove(queue,1); clients[m[1]].receive(m[2],m[3]) end end
local h,he,henv=client('Host','Guest'); local g,ge,genv=client('Guest','Host'); local n=0
local function check(x) assert(x,debug.traceback());n=n+1 end
h.create(0,50);h.invite();flush();check(g.pending.stake==50);g.accept();flush();check(g.game.phase=='lobby');h.ready();g.ready();flush();check(g.game.phase=='pick');h.pick(40);g.pick(50);flush();check(h.game.phase=='roll' and g.game.phase=='roll');h.roll();g.roll();he.OnEvent(nil,'CHAT_MSG_SYSTEM','Host rolls 42 (1-100)');ge.OnEvent(nil,'CHAT_MSG_SYSTEM','Guest rolls 48 (1-100)');flush();check(h.game.phase=='tie' and g.game.phase=='tie');h.tieRoll();g.tieRoll();he.OnEvent(nil,'CHAT_MSG_SYSTEM','Host rolls 90 (1-100)');ge.OnEvent(nil,'CHAT_MSG_SYSTEM','Guest rolls 80 (1-100)');flush();check(h.game.winner=='Host-Realm' and g.game.winner==h.game.winner);check(henv.CampfireDiceDB.history[1].pot==100 and genv.CampfireDiceDB.history[1].pot==100);g.receive('Host-Realm','TIE|'..g.game.id..'|Host-Realm,Guest-Realm');check(g.game.phase=='done');h.cancel();g.cancel();h.create(0,0);h.invite();flush();g.accept();flush();h.ready();g.ready();flush();g.cancel();flush();check(not h.game and not g.game);print('PASS network: '..n..' assertions')

-- Readiness synchronizes to every client and waits for pending invitations.
h.cancel()
g.cancel()
local late,le,lenv=client('Late','Host')
local target='Guest'
henv.UnitFullName=function(unit) return unit=='player' and 'Host' or target,'Realm' end
local function inviteThree()
 target='Guest'
 h.create(2,75)
 h.invite(); flush(); g.accept(); flush()
 target='Late'
 h.invite(); flush()
 check(late.pending and late.pending.stake==275)
 check(g.game.invited['Late-Realm']==clock+60)
end
inviteThree()
h.ready(); flush()
check(g.game.players['Host-Realm'].lobbyReady and not g.game.players['Guest-Realm'].lobbyReady)
g.ready(); flush()
check(h.game.phase=='lobby' and h.game.players['Guest-Realm'].lobbyReady)
late.accept(); flush()
check(late.game.stake==275 and late.game.players['Guest-Realm'].lobbyReady)
check(not h.game.players['Late-Realm'].lobbyReady and h.game.phase=='lobby')
h.receive('Intruder-Realm','LOBBY_READY|'..h.game.id)
check(h.game.phase=='lobby')
late.ready(); flush()
check(h.game.phase=='pick' and g.game.phase=='pick' and late.game.phase=='pick')
h.cancel(); flush()

inviteThree()
h.ready(); g.ready(); flush()
late.decline(); flush()
check(not late.pending and h.game.phase=='pick' and g.game.phase=='pick')
h.cancel(); flush()

inviteThree()
h.ready(); g.ready(); flush()
clock=clock+60
he.OnUpdate(nil,1); flush()
check(not late.pending and h.game.phase=='pick' and g.game.phase=='pick')
h.cancel(); flush()

inviteThree()
g.cancel(); flush()
check(h.game.phase=='lobby' and not h.game.players['Guest-Realm'])
h.cancel(); flush()
check(not late.pending)
print('PASS lobby readiness, pending invitations and departure')

inviteThree()
h.ready(); g.ready(); flush()
h.withdrawInvite('Late-Realm'); flush()
check(not late.pending and late.notice=='Der Gastgeber hat die Einladung zurückgezogen.')
check(h.game.phase=='pick' and g.game.phase=='pick' and not g.game.invited['Late-Realm'])
h.pick(40); flush()
check(g.game.players['Host-Realm'].ready)
check(not g.game.players['Host-Realm'].choice and not g.game.players['Guest-Realm'].ready)
clock=clock+120
he.OnUpdate(nil,1); flush()
check(not h.game and not g.game and h.notice==g.notice)
check(g.notice=='Zeitlimit: Es fehlen Zahlen. Keine Auszahlung.')

inviteThree()
late.accept(); flush()
h.ready(); g.ready(); late.ready(); flush()
h.pick(40); g.pick(50); late.pick(60); flush()
h.roll(); he.OnEvent(nil,'CHAT_MSG_SYSTEM','Host rolls 40 (1-100)'); flush()
check(g.game.players['Host-Realm'].rolled and not g.game.players['Host-Realm'].roll)
check(not late.game.players['Guest-Realm'].rolled)
g.roll(); ge.OnEvent(nil,'CHAT_MSG_SYSTEM','Guest rolls 55 (1-100)')
late.roll(); le.OnEvent(nil,'CHAT_MSG_SYSTEM','Late rolls 69 (1-100)'); flush()
check(h.game.payout==550 and g.game.payout==550 and late.game.payout==550)
check(h.game.winner=='Host-Realm' and henv.CampfireDiceDB.history[1].payout==550)
check(genv.CampfireDiceDB.history[1].pot==825 and lenv.CampfireDiceDB.history[1].payout==550)
local oldId=h.game.id
h.rematch(); flush()
check(h.game.id~=oldId and h.game.id==g.game.id and g.game.id==late.game.id)
for _,a in ipairs({h,g,late}) do
 check(a.game.phase=='lobby' and a.game.stake==275 and not a.pending and not a.game.choice)
 for _,name in ipairs({'Host-Realm','Guest-Realm','Late-Realm'}) do
  local p=a.game.players[name]
  check(p and not p.lobbyReady and not p.choice and not p.roll)
 end
end
g.receive('Host-Realm','PROGRESS|'..oldId..'|pick|Host-Realm')
check(not g.game.players['Host-Realm'].ready)
h.ready(); g.ready(); late.ready(); flush()
check(h.game.phase=='pick' and g.game.phase=='pick' and late.game.phase=='pick')
late.cancel(); flush()
check(h.notice==g.notice and g.notice=='Late-Realm hat die Runde verlassen. Keine Auszahlung.')
print('PASS synchronized progress, withdrawal, timeout, payout and three-player rematch')

-- Discovery only returns an opted-in, nearby player, and uses the existing invite flow.
target='Guest'
henv.UnitFullName=function(unit)
 if unit=='player' then return 'Host','Realm' end
 if unit=='nameplate1' then return 'Guest','Realm' end
end
genv.UnitFullName=function(unit)
 if unit=='player' then return 'Guest','Realm' end
 if unit=='target' then return 'Host','Realm' end
end
h.scanNearby(); flush()
check(#h.nearbyResults()==0)
g.toggleAvailable()
check(g.isAvailable())
clock=clock+8
h.create(2,75)
h.scanNearby()
local probe=queue[1][3]
h.receive('Late-Realm',probe:gsub('FIND','AVAILABLE'))
flush()
local nearby=h.nearbyResults()
check(#nearby==1 and nearby[1]=='Guest-Realm')
henv.CheckInteractDistance=function() return false end
h.inviteNearby('Guest-Realm'); flush()
check(not g.pending)
henv.CheckInteractDistance=function() return true end
clock=clock+8
h.scanNearby(); flush()
h.inviteNearby('Guest-Realm'); flush()
check(g.pending and g.pending.stake==275 and not g.isAvailable())
g.accept(); flush()
check(h.game.players['Guest-Realm'] and g.game.phase=='lobby')
h.cancel(); flush()
clock=clock+301
check(not g.isAvailable() and #h.nearbyResults()==0)
print('PASS opt-in nearby search, expiry, range recheck and invitation')

g.toggleAvailable()
h.scanNearby(); flush()
check(#h.nearbyResults()==1 and g.availableSeconds()==300)
henv.CheckInteractDistance=function() return false end
check(#h.nearbyResults()==0)
henv.CheckInteractDistance=function() return true end
check(#h.nearbyResults()==1)
g.toggleAvailable(); flush()
check(not g.isAvailable() and #h.nearbyResults()==0)
g.toggleAvailable()
clock=clock+297
h.scanNearby(); flush()
check(#h.nearbyResults()==1 and g.availableSeconds()==3)
clock=clock+3
check(#h.nearbyResults()==0)
clock=clock+5
h.scanNearby()
probe=queue[1][3]
h.receive('Guest-Realm',probe:gsub('FIND','AVAILABLE'))
flush()
check(#h.nearbyResults()==1)
print('PASS discovery availability countdown, revocation and RC17 response compatibility')

-- Trade is only requested for the winner of a completed paid round.
local calls={}
genv.UnitIsPlayer=function(unit) return unit=='target' or unit=='party1' end
genv.UnitFullName=function(unit)
 if unit=='player' then return 'Guest','Realm' end
 if unit=='target' then return 'Host','OtherRealm' end
 if unit=='party1' then return 'Host','Realm' end
end
genv.UnitGUID=function(unit) return unit=='party1' and 'Player-1-00000001' or 'Wrong' end
genv.InitiateTrade=function(id) calls[#calls+1]=id end
genv.CheckInteractDistance=function(unit,dist) return unit=='party1' and dist==2 end
g.game={phase='done',stake=275,winner='Host-Realm',players={['Host-Realm']={},['Guest-Realm']={}}}
g.tradeWinner()
check(#calls==1 and calls[1]=='Player-1-00000001')
genv.InitiateTrade=function(unit) assert(unit=='party1'); calls[#calls+1]=unit end
g.tradeWinner()
check(#calls==2 and calls[2]=='party1')
genv.CheckInteractDistance=function() return false end
g.tradeWinner()
check(#calls==2 and g.notice=='Nimm den Gewinner in Handelsreichweite ins Ziel.')
genv.CheckInteractDistance=function() return true end
g.game.stake=0; g.tradeWinner()
g.game.stake=275; g.game.winner='Guest-Realm'; g.tradeWinner()
g.game.winner='Host-Realm'; g.game.phase='roll'; g.tradeWinner()
check(#calls==2)
print('PASS winner trade identity, range, API fallback and round guards')
