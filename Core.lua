local _, A = ...
local L=A.L or function(s) return s end
A.prefix = 'CampfireDice5'
A.curseForgeURL = 'https://www.curseforge.com/wow/addons/campfiredice'
A.maxPlayers = 10
A.inviteChecks = {}
A.whisperCooldown = {}
A.whisperOffers = {}
A.game = nil
local function fullname(unit) local n,r; if UnitFullName then n,r=UnitFullName(unit) else n,r=UnitName(unit) end; if not n then return nil end; return n..'-'..((r and r~='') and r or (GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName():gsub('%s',''))) end
local function me() return fullname('player') end
A.me=me
function A.money(s) return string.format('%d G %02d S',math.floor(s/100),s%100) end
function A.say(s) A.notice=s; if A.render then A.render() end; print('|cffffb65cCampfire Dice:|r '..s) end
function A.refresh() if A.render then A.render() end end
local function send(target, msg)
 if target==me() then A.receive(me(),msg) else local fn=(C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage; if fn then fn(A.prefix,msg,'WHISPER',target) end end
end
local function broadcast(g,msg) for n in pairs(g.players) do if n~=me() then send(n,msg) end end; if g.players[me()] then send(me(),msg) end end
local function valid(n) return n and n==math.floor(n) and n>=1 and n<=100 end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
local function host() return A.game and A.game.host==me() end
local function roster(g)
 local names={}
 for name in pairs(g.players) do names[#names+1]=name end
 table.sort(names)
 return table.concat(names,','), names
end
local function lobbyMessage(g)
 local names,ordered=roster(g)
 local mask=0
 for i,name in ipairs(ordered) do
  if g.players[name].lobbyReady then mask=mask+2^(i-1) end
 end
 return 'LOBBY|'..g.id..'|'..names..'|'..string.format('%04d',mask)
end
function A.openInvites(g)
 local names={}
 local now=time()
 for name,expires in pairs(g.invited) do
  if expires>now then names[#names+1]=name end
 end
 table.sort(names)
 return #names,names
end
local function newLobby(stake)
 return {id=tostring(time())..'-'..math.random(100000,999999),host=me(),stake=stake,
  phase='lobby',players={[me()]={}},invited={}}
end
local function setPhase(g,phase)
 g.phase=phase
 local limit=phase=='lobby' and 300 or phase=='joining' and 60 or 120
 g.deadline=time()+limit+(g.host~=me() and 5 or 0)
end
local function publishInvite(g,name)
 local remaining=math.max(0,(g.invited[name] or 0)-time())
 broadcast(g,'INV_STATE|'..g.id..'|'..name..'|'..remaining)
end
local function clearInvite(g,name)
 g.invited[name]=nil
 A.inviteChecks[name]=nil
 A.whisperOffers[name]=nil
 if A.dismissWhisper then A.dismissWhisper(name,g.id) end
end
local function tryStart(g)
 if count(g.players)<2 or A.openInvites(g)>0 then return end
 for _,player in pairs(g.players) do
  if not player.lobbyReady then return end
 end
 setPhase(g,'pick')
 broadcast(g,'START|'..g.id..'|'..roster(g))
end
local function updateLobby(g)
 broadcast(g,lobbyMessage(g))
 tryStart(g)
end
local clearAvailability
function A.create(gold,silver)
 if A.game then return A.say(L('Eine Runde läuft bereits.')) end
 gold,silver=tonumber(gold),tonumber(silver)
 if not gold or not silver or gold~=gold or silver~=silver or gold<0 or silver<0 or gold~=math.floor(gold) or silver~=math.floor(silver) or silver>99 or gold>100000 then return A.say(L('Ungültiger Einsatz.')) end
 local stake=gold*100+silver
 -- Zero stake is free play.
 A.notice=nil
 clearAvailability()
 A.game=newLobby(stake)
 setPhase(A.game,'lobby')
 A.refresh()
end
function A.rematch()
 local old=A.game
 if not host() or old.phase~='done' then return end
 local g=newLobby(old.stake)
 g.previousRound=old.id
 for name in pairs(old.players) do
  if name~=me() and not (old.departed and old.departed[name]) then g.invited[name]=time()+60 end
 end
 A.notice=nil
 A.game=g
 setPhase(g,'lobby')
 for name in pairs(g.invited) do send(name,'REPLAY|'..old.id..'|'..g.id) end
 A.refresh()
end
function A.withdrawInvite(name)
 local g=A.game
 if not host() or g.phase~='lobby' or not g.invited[name] then return end
 clearInvite(g,name)
 send(name,'END|'..g.id..'|withdrawn')
 publishInvite(g,name)
 tryStart(g)
 A.refresh()
end
local function nearbyName(unit)
 if UnitIsPlayer(unit) and not UnitIsUnit(unit,'player') and CheckInteractDistance(unit,3) then
  return fullname(unit)
 end
end
local function visitNearbyUnits(visit)
 if InCombatLockdown and InCombatLockdown() then return end
 if visit('target') or visit('mouseover') then return true end
 for i=1,4 do if visit('party'..i) then return true end end
 for i=1,40 do
  if visit('raid'..i) or visit('nameplate'..i) then return true end
 end
end
local function nearbyPlayers()
 local names={}
 visitNearbyUnits(function(unit)
  local name=nearbyName(unit)
  if name and #name<=100 then names[name]=true end
 end)
 return names
end
function A.tradeWinner()
 local g=A.game
 if not g or g.phase~='done' or g.stake<=0 or not g.winner or not g.players[g.winner] or g.winner==me() then return end
 if InCombatLockdown and InCombatLockdown() then return A.say(L('Handeln ist hier im Kampf nicht verfügbar.')) end
 if not InitiateTrade then return A.say(L('Öffne den Handel mit dem Gewinner über das Spielmenü.')) end
 local partner
 visitNearbyUnits(function(unit)
  if UnitIsPlayer(unit) and fullname(unit)==g.winner and CheckInteractDistance(unit,2) then
   partner=unit
   return true
  end
 end)
 if not partner then return A.say(L('Nimm den Gewinner in Handelsreichweite ins Ziel.')) end
 local guid=UnitGUID and UnitGUID(partner)
 local ok,started=pcall(InitiateTrade,guid or partner)
 if not ok and guid then ok,started=pcall(InitiateTrade,partner) end
 if not ok or started==false then return A.say(L('Öffne den Handel mit dem Gewinner über das Spielmenü.')) end
 A.say(string.format(L('Handel mit %s angefragt. Einsatz: %s.'),g.winner,A.money(g.stake)))
end
local function invitePlayer(n)
 local g=A.game
 if count(g.players)+A.openInvites(g)>=A.maxPlayers then return A.say(L('Die Runde ist voll.')) end
 if g.players[n] then return A.say(L('Spieler nimmt bereits teil.')) end
 if g.invited[n] and g.invited[n]>time() then return A.say(L('Einladung bereits offen.')) end
 g.invited[n]=time()+60
 A.whisperOffers[n]=nil
 A.inviteChecks[n]={id=g.id, deadline=time()+5}
 publishInvite(g,n)
 send(n,'INV|'..g.id..'|'..g.stake)
 A.say(L('Einladung an ')..n..L(' – warte auf Addon-Antwort.'))
end
function A.invite()
 if not host() or A.game.phase~='lobby' then return end
 local name=nearbyName('target')
 if not name then return A.say(L('Wähle einen nahen Spieler als Ziel.')) end
 invitePlayer(name)
end
local availableUntil=0
local scan
local replies={}
function A.availableSeconds()
 if A.game or A.pending then return 0 end
 return math.max(0,availableUntil-time())
end
function A.isAvailable() return A.availableSeconds()>0 end
clearAvailability=function()
 availableUntil=0
 local now=time()
 for name,reply in pairs(replies) do
  if reply.expires>now then send(name,'UNAVAILABLE|'..reply.id) end
 end
 replies={}
end
function A.toggleAvailable()
 if A.game or A.pending then return end
 if A.isAvailable() then clearAvailability() else availableUntil=time()+300 end
 A.refresh()
end
function A.scanNearby()
 local now=time()
 if scan and scan.started+8>now then return end
 if InCombatLockdown and InCombatLockdown() then return A.say(L('Spielersuche ist im Kampf nicht verfügbar.')) end
 scan={id=now..'-'..math.random(100000,999999),started=now,candidates=nearbyPlayers(),ready={}}
 for name in pairs(scan.candidates) do send(name,'FIND|'..scan.id) end
 A.refresh()
end
function A.nearbyResults()
 local names={}
 if scan and next(scan.ready) and not (InCombatLockdown and InCombatLockdown()) then
  local near=nearbyPlayers()
  local now=time()
  for name,expires in pairs(scan.ready) do
   if expires>now and near[name] then names[#names+1]=name end
  end
 end
 table.sort(names)
 return names,scan and time()<scan.started+8
end
function A.inviteNearby(name)
 if not host() or A.game.phase~='lobby' then return end
 if not scan or (scan.ready[name] or 0)<=time() or not nearbyPlayers()[name] then
  return A.say(L('Spieler nicht mehr verfügbar. Suche erneut.'))
 end
 invitePlayer(name)
end
local function discovery(sender,op,id,arg)
 local now=time()
 if op=='FIND' then
  local remaining=A.availableSeconds()
  local reply=replies[sender]
  if remaining<=0 or (reply and reply.at+8>now) or not nearbyPlayers()[sender] then return end
  for name,entry in pairs(replies) do if entry.expires<=now then replies[name]=nil end end
  replies[sender]={id=id,at=now,expires=now+math.min(remaining,30)}
  send(sender,'AVAILABLE|'..id..'|'..remaining)
 elseif scan and scan.id==id and scan.candidates[sender] then
  if op=='UNAVAILABLE' then
   scan.candidates[sender]=nil
   scan.ready[sender]=nil
   A.refresh()
  elseif now<scan.started+8 and not scan.ready[sender] then
   local remaining=30
   if arg and arg~="" then remaining=tonumber(arg) end
   if not remaining or remaining<=0 or remaining>300 or remaining~=math.floor(remaining) then return end
   scan.ready[sender]=math.min(now+remaining,scan.started+30)
   A.refresh()
  end
 end
end
function A.recommendTarget()
 if not UnitIsPlayer('target') or UnitIsUnit('target','player') then
  A.say(L('Wähle einen anderen Spieler als Ziel.'))
  return
 end
 return fullname('target')
end
local function sendRecommendation(target,stake)
 local now=time()
 if (A.whisperCooldown[target] or 0)>now then
  return A.say(L('Dieser Spieler hat den Link vor Kurzem erhalten.'))
 end
 local message
 if stake then
  message=string.format(L('Lust auf Campfire Dice? Einsatz: %s. Addon auf CurseForge: %s — installieren, /camproll öffnen und mir kurz schreiben.'),stake,A.curseForgeURL)
 else
  message=string.format(L('Lust auf Campfire Dice? Addon auf CurseForge: %s — installieren, /camproll öffnen und mir kurz schreiben.'),A.curseForgeURL)
 end
 local fn=(C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
 if not fn then return A.say(L('Flüstern wird vom Client nicht unterstützt.')) end
 local ok,result=pcall(fn,message,'WHISPER',nil,target)
 if ok and result~=false then
  A.whisperCooldown[target]=now+300
  A.say(L('Flüstern an ')..target..L(' angefragt.'))
 else
  A.say(L('Flüstern fehlgeschlagen.'))
 end
end
function A.recommendPlayer(target)
 if target and target==A.recommendTarget() then sendRecommendation(target) end
end
function A.confirmWhisper(target,id)
 local g=A.game
 if not host() or g.phase~='lobby' or g.id~=id or not g.invited[target] or g.invited[target]<=time() then return end
 if A.whisperOffers[target]~=id then return end
 A.whisperOffers[target]=nil
 sendRecommendation(target,g.stake==0 and L('Kostenlos') or A.money(g.stake))
end
function A.checkInvites()
 local now=time(); local g=A.game
 for target,p in pairs(A.inviteChecks) do
  if not g or g.id~=p.id or g.phase~='lobby' then A.inviteChecks[target]=nil
  elseif now>=p.deadline then
   A.inviteChecks[target]=nil
   if g.invited[target] and g.invited[target]>now and (A.whisperCooldown[target] or 0)<=now and A.offerWhisper then A.whisperOffers[target]=p.id; A.offerWhisper(target,p.id) end
  end
 end
end
function A.accept()
 local p=A.pending; if not p or A.game or time()>=p.expires then return end
 clearAvailability()
 A.game={id=p.id,host=p.host,stake=p.stake,players={},invited={}}; A.pending=nil
 setPhase(A.game,'joining')
 send(p.host,'JOIN|'..p.id); A.refresh()
end
function A.decline()
 local p=A.pending
 if not p then return end
 A.pending=nil
 send(p.host,'DECLINE|'..p.id)
 A.refresh()
end
function A.ready()
 local g=A.game
 if not g or g.phase~='lobby' or not g.players[me()] or g.readyRequested then return end
 g.readyRequested=true
 send(g.host,'LOBBY_READY|'..g.id)
 A.refresh()
end
function A.pick(n)
 local g=A.game; n=tonumber(n); if not g or g.phase~='pick' or g.choice or not valid(n) then return A.say(L('Wähle eine ganze Zahl von 1 bis 100.')) end
 g.choice=n; send(g.host,'READY|'..g.id); A.refresh()
end
function A.roll()
 local g=A.game; if not g or g.phase~='roll' or g.rolled then return end
 g.rolled=true; g.sent=false; g.localRoll=nil; RandomRoll(1,100); A.refresh()
end
local function finish(g)
 local best=101; local winners={}
 for n,p in pairs(g.players) do
  if not p.choice or not p.roll then return end
  local d=math.abs(p.choice-p.roll)
  if d<best then best=d; winners={n} elseif d==best then winners[#winners+1]=n end
 end
 table.sort(winners)
 for n,p in pairs(g.players) do broadcast(g,'SCORE|'..g.id..'|'..n..'|'..p.choice..'|'..p.roll) end
 if #winners>1 then
  broadcast(g,'TIE|'..g.id..'|'..table.concat(winners,',')); return
 end
 g.phase='finishing'; broadcast(g,'WIN|'..g.id..'|'..winners[1])
end
function A.tieRoll()
 local g=A.game; if not g or g.phase~='tie' or not g.tied[me()] or g.rolled then return end
 g.rolled=true; g.sent=false; g.localRoll=nil; RandomRoll(1,100); A.refresh()
end
local endReasons={
 ended='Der Gastgeber hat die Runde beendet.',
 left='%s hat die Runde verlassen. Keine Auszahlung.',
 pick='Zeitlimit: Es fehlen Zahlen. Keine Auszahlung.',
 roll='Zeitlimit: Es fehlen Würfe. Keine Auszahlung.',
 tie='Zeitlimit: Es fehlen Stichwürfe. Keine Auszahlung.',
 lobby='Zeitlimit: Die Vorrunde wurde beendet.',
 joining='Die Bestätigung des Gastgebers ist ausgeblieben.',
 finishing='Das Ergebnis ist ausgeblieben. Keine Auszahlung.',
 withdrawn='Der Gastgeber hat die Einladung zurückgezogen.',
 expired='Die Einladung ist abgelaufen.',
 rejected='Der Beitritt zur Runde ist nicht mehr möglich.',
}
local function endNotice(reason,name)
 local message=L(endReasons[reason] or 'Runde beendet.')
 if reason=='left' and name and name~='' then message=string.format(message,name)
 elseif reason=='left' then message=L('Runde beendet.') end
 A.say(message)
end
local function endRound(g,reason,name)
 local message='END|'..g.id..'|'..reason..(name and '|'..name or '')
 for n in pairs(g.invited) do send(n,message) end
 broadcast(g,message)
end
function A.cancel()
 local g=A.game
 if not g then return A.decline() end
 if host() then
  if g.phase~='done' then endRound(g,'ended') end
 else
  A.game=nil
  send(g.host,'LEAVE|'..g.id)
  if g.phase~='done' then
   if g.phase=='lobby' or g.phase=='joining' then A.say(L('Du hast die Vorrunde verlassen.'))
   else endNotice('left',me()) end
   return
  end
 end
 A.game=nil
 A.refresh()
end
local function tieProgress(g)
 for n in pairs(g.tied) do g.players[n].tie=nil end
 g.tieRound=(g.tieRound or 0)+1
 g.rolled=false
 g.localRoll=nil
 setPhase(g,'tie')
end
local function parseRoster(s,minPlayers) local t={}; for n in s:gmatch('[^,]+') do if #n>100 or not n:find('-',1,true) or t[n] then return nil end; t[n]={} end; if count(t)>A.maxPlayers or count(t)<(minPlayers or 2) then return nil end; return t end
function A.receive(sender,msg)
 if type(msg)~='string' or #msg>255 then return end
 local op,id,arg,extra,fifth=strsplit('|',msg); if type(sender)~='string' or #sender>100 or not id or #id>40 or not id:match('^%d+%-%d+$') then return end
 if op=='FIND' or op=='AVAILABLE' or op=='UNAVAILABLE' then return discovery(sender,op,id,arg) end
 local g=A.game
 if op=='ACK' then local p=A.inviteChecks[sender]; if (p and p.id==id) or A.whisperOffers[sender]==id then A.inviteChecks[sender]=nil; A.whisperOffers[sender]=nil; if A.dismissWhisper then A.dismissWhisper(sender,id) end; A.say(L('Addon-Antwort von ')..sender) end
 elseif op=='INV' then local stake=tonumber(arg); if stake and stake>=0 and stake<=10000099 and stake==math.floor(stake) then send(sender,'ACK|'..id); if (not g or (g.phase=='done' and g.host==sender)) and not A.pending then A.game=nil; A.pending={host=sender,id=id,stake=stake,expires=time()+60}; A.say(L('Einladung von ')..sender..': '..A.money(stake)); if A.frame then A.frame:Show() end end end
 elseif op=='END' and A.pending and A.pending.id==id and A.pending.host==sender then
  A.pending=nil
  endNotice(arg,extra)
 elseif g and op=='LEAVE' and host() and g.phase=='lobby' and id==g.previousRound and g.invited[sender] then
  A.withdrawInvite(sender)
 elseif g and op=='REPLAY' and sender==g.host and g.phase=='done' and g.id==id and arg and #arg<=40 and arg~=id and arg:match('^%d+%-%d+$') then
  A.notice=nil
  A.game={id=arg,host=g.host,stake=g.stake,players={},invited={}}
  setPhase(A.game,'joining')
  send(g.host,'JOIN|'..arg)
 elseif g and g.id==id then
  if op=='JOIN' and host() and not g.players[sender] then
   local expires=g.invited[sender]
   if not expires then send(sender,'END|'..id..'|rejected'); return end
   clearInvite(g,sender)
   if g.phase=='lobby' and expires>time() and count(g.players)<A.maxPlayers then
    g.players[sender]={}
    if #lobbyMessage(g)>255 then g.players[sender]=nil end
   end
   if not g.players[sender] then send(sender,'END|'..id..'|rejected') end
   if g.phase=='lobby' then
    publishInvite(g,sender)
    broadcast(g,lobbyMessage(g))
    if g.players[sender] then
     for name,deadline in pairs(g.invited) do
      send(sender,'INV_STATE|'..id..'|'..name..'|'..math.max(0,deadline-time()))
     end
    end
    tryStart(g)
   end
  elseif (op=='DECLINE' or op=='LEAVE') and host() and g.phase=='lobby' then
   if g.invited[sender] or (op=='LEAVE' and g.players[sender]) then
    clearInvite(g,sender)
    publishInvite(g,sender)
    if op=='LEAVE' then g.players[sender]=nil end
    updateLobby(g)
   end
  elseif op=='LEAVE' and host() and g.players[sender] then
   if g.phase=='done' then
    g.departed=g.departed or {}
    g.departed[sender]=true
   else
    endRound(g,'left',sender)
   end
  elseif sender==g.host and op=='INV_STATE' and not host() and g.phase=='lobby' then
   local remaining=tonumber(extra)
   if arg and #arg<=100 and remaining and remaining>=0 and remaining<=60 and remaining==math.floor(remaining) then
    g.invited[arg]=remaining>0 and time()+remaining or nil
   end
  elseif op=='LOBBY_READY' and host() and g.phase=='lobby' and g.players[sender] then
   if not g.players[sender].lobbyReady then
    g.players[sender].lobbyReady=true
    updateLobby(g)
   end
  elseif sender==g.host and op=='LOBBY' and not host() and (g.phase=='joining' or g.phase=='lobby') then
   local r=parseRoster(arg or '',1)
   local mask=tonumber(extra)
   if r and r[me()] and r[g.host] and extra and extra:match('^%d%d%d%d$') and mask<2^count(r) then
    local _,ordered=roster({players=r})
    for i,name in ipairs(ordered) do r[name].lobbyReady=math.floor(mask/2^(i-1))%2==1 end
    g.players=r
    if g.phase=='joining' then setPhase(g,'lobby') end
   end
  elseif sender==g.host and op=='START' and g.phase=='lobby' then local r=parseRoster(arg or ''); if r and r[me()] and r[g.host] then g.players=r; setPhase(g,'pick') end
  elseif op=='READY' and host() and g.phase=='pick' and g.players[sender] then
   if g.players[sender].ready then return end
   broadcast(g,'PROGRESS|'..id..'|pick|'..sender)
   for _,p in pairs(g.players) do if not p.ready then return end end
   setPhase(g,'roll')
   broadcast(g,'ROLL|'..id)
  elseif sender==g.host and op=='ROLL' and (g.phase=='pick' or (host() and g.phase=='roll' and not g.rolled)) then
   setPhase(g,'roll')
   g.rolled=false
  elseif op=='RESULT' and host() and g.phase=='roll' and g.players[sender] then
   local n,r=tonumber(arg),tonumber(extra)
   local p=g.players[sender]
   if valid(n) and valid(r) and not p.roll then
    p.choice=n
    p.roll=r
    broadcast(g,'PROGRESS|'..id..'|roll|'..sender)
    finish(g)
   end
  elseif sender==g.host and op=='PROGRESS' and arg==g.phase and extra and g.players[extra] then
   local p=g.players[extra]
   if arg=='pick' then p.ready=true
   elseif arg=='roll' then p.rolled=true
   elseif arg=='tie' and g.tied[extra] and tonumber(fifth)==g.tieRound then p.tieRolled=true end
  elseif sender==g.host and op=='SCORE' and (g.phase=='roll' or g.phase=='tie') and arg and g.players[arg] and valid(tonumber(extra)) and valid(tonumber(fifth)) then
   local p=g.players[arg]; p.choice=tonumber(extra); p.roll=tonumber(fifth)
  elseif sender==g.host and op=='TIE' and (g.phase=='roll' or g.phase=='tie') then
   local r=parseRoster(arg or '')
   if not r then return end
   for n in pairs(r) do if not g.players[n] then return end end
   g.tied=r
   for _,p in pairs(g.players) do p.tieRolled=nil end
   tieProgress(g)
  elseif op=='TR' and host() and g.phase=='tie' and g.tied[sender] and valid(tonumber(arg)) and tonumber(extra)==g.tieRound then
   local p=g.players[sender]
   if p.tie then return end
   p.tie=tonumber(arg)
   broadcast(g,'PROGRESS|'..id..'|tie|'..sender..'|'..g.tieRound)
   local high=0
   local winners={}
   for n in pairs(g.tied) do
    local r=g.players[n].tie
    if not r then return end
    if r>high then high=r; winners={n} elseif r==high then winners[#winners+1]=n end
   end
   if #winners==1 then g.phase='finishing'; broadcast(g,'WIN|'..id..'|'..winners[1])
   else broadcast(g,'TIE|'..id..'|'..table.concat(winners,',')) end
  elseif sender==g.host and op=='WIN' and (g.phase=='roll' or g.phase=='tie' or g.phase=='finishing') and g.players[arg] then
   g.phase='done'; g.winner=arg; local stats=CampfireDiceDB.stats or {games=0,wins=0,streak=0,best=0}; CampfireDiceDB.stats=stats; stats.games=stats.games+1; if arg==me() then stats.wins=stats.wins+1; stats.streak=stats.streak+1; stats.best=math.max(stats.best,stats.streak) else stats.streak=0 end; local pot=g.stake*count(g.players); g.payout=pot-g.stake; A.say(L('Gewinner: ')..arg..L(' – Pot: ')..A.money(pot)); CampfireDiceDB.history=CampfireDiceDB.history or {}; table.insert(CampfireDiceDB.history,1,{winner=arg,pot=pot,payout=g.payout,date=time()}); if #CampfireDiceDB.history>50 then table.remove(CampfireDiceDB.history) end
  elseif sender==g.host and op=='END' then A.game=nil; endNotice(arg,extra) end
 end
 A.refresh()
end
-- Localized system roll format, including positional placeholders.
local function rollPattern(fmt)
 local out,order={},{}; local i=1
 while i<=#fmt do local tail=fmt:sub(i); local pos,typ=tail:match('^%%(%d+)%$([sd])'); local len
 if pos then len=#pos+3 else typ=tail:match('^%%([sd])'); if typ then len=2 end end
 if typ then order[#order+1]=tonumber(pos) or #order+1; out[#out+1]=typ=='s' and '(.+)' or '(%d+)'; i=i+len else local c=fmt:sub(i,i); out[#out+1]=c:gsub('([^%w])','%%%1'); i=i+1 end end
 return '^'..table.concat(out)..'$',order
end
local f=CreateFrame('Frame'); f:RegisterEvent('PLAYER_LOGIN'); f:RegisterEvent('CHAT_MSG_ADDON'); f:RegisterEvent('CHAT_MSG_SYSTEM')
f:SetScript('OnEvent',function(_,event,...)
 if event=='PLAYER_LOGIN' then if type(CampfireDiceDB)~='table' then CampfireDiceDB={history={}} end; if type(CampfireDiceDB.history)~='table' then CampfireDiceDB.history={} end; local register=(C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix; if register then register(A.prefix) else A.say(L('Addon-Kommunikation nicht verfügbar.')) end; A.say(L('Bereit: /camproll'))
 elseif event=='CHAT_MSG_ADDON' then local prefix,msg,_,sender=...; if prefix==A.prefix then A.receive(sender,msg) end
 elseif event=='CHAT_MSG_SYSTEM' then
  local g=A.game; if not g or not g.rolled or g.sent or (g.phase~='roll' and g.phase~='tie') or not RANDOM_ROLL_RESULT then return end
  local pattern,order=rollPattern(RANDOM_ROLL_RESULT); local captures={string.match((...),pattern)}; local v={}; for i,k in ipairs(order) do v[k]=captures[i] end
  if v[1]~=UnitName('player') and v[1]~=me() then return end
  local r=tonumber(v[2]); if not valid(r) or tonumber(v[3])~=1 or tonumber(v[4])~=100 then return end
  g.localRoll=r; A.refresh()
  if g.phase=='roll' and g.choice and not g.sent then g.sent=true; send(g.host,'RESULT|'..g.id..'|'..g.choice..'|'..r)
  elseif g.phase=='tie' and not g.sent then g.sent=true; send(g.host,'TR|'..g.id..'|'..r..'|'..g.tieRound) end
 end
end)

local elapsed=0
f:SetScript('OnUpdate',function(_,dt)
 elapsed=elapsed+dt; if elapsed<1 then return end; elapsed=0
 A.checkInvites()
 if A.pending and time()>=A.pending.expires then A.decline(); endNotice('expired') end
 local g=A.game
 if not g or g.phase=='done' then return end
 if g.deadline and time()>=g.deadline then
  if host() then endRound(g,g.phase)
  else
   A.game=nil
   send(g.host,'LEAVE|'..g.id)
   endNotice(g.phase)
  end
 elseif g.phase=='lobby' then
  if host() then
   local changed=false
   for name,expires in pairs(g.invited) do
    if expires<=time() then
     changed=true
     clearInvite(g,name)
     send(name,'END|'..g.id..'|expired')
     publishInvite(g,name)
    end
   end
   if changed then tryStart(g); A.refresh() end
  end
  if A.updateInviteTimers then A.updateInviteTimers() end
 end
end)
