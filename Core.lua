local _, A = ...
A.prefix = 'CampfireDice3'
A.curseForgeURL = 'https://www.curseforge.com/wow/addons/campfiredice'
A.maxPlayers = 10
A.inviteChecks = {}
A.whisperCooldown = {}
A.whisperOffers = {}
A.game = nil
local function me() local n,r=UnitFullName('player'); return n..'-'..((r and r~='') and r or GetNormalizedRealmName()) end
A.me=me
function A.money(s) return string.format('%d G %02d S',math.floor(s/100),s%100) end
function A.say(s) print('|cffffb65cCampfire Dice:|r '..s) end
function A.refresh() if A.render then A.render() end end
local function send(target, msg)
 if target==me() then A.receive(me(),msg) else C_ChatInfo.SendAddonMessage(A.prefix,msg,'WHISPER',target) end
end
local function broadcast(g,msg) for n in pairs(g.players) do if n~=me() then send(n,msg) end end; if g.players[me()] then send(me(),msg) end end
local function valid(n) return n and n==math.floor(n) and n>=1 and n<=100 end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
local function host() return A.game and A.game.host==me() end
local function roster(g) local t={}; for n in pairs(g.players) do t[#t+1]=n end; table.sort(t); return table.concat(t,',') end
function A.create(gold,silver)
 if A.game then return A.say('Eine Runde läuft bereits.') end
 gold,silver=tonumber(gold),tonumber(silver)
 if not gold or not silver or gold~=gold or silver~=silver or gold<0 or silver<0 or gold~=math.floor(gold) or silver~=math.floor(silver) or silver>99 or gold>100000 then return A.say('Ungültiger Einsatz.') end
 local stake=gold*100+silver
 -- Zero stake is free play.
 A.game={id=tostring(time())..'-'..math.random(100000,999999),host=me(),stake=stake,phase='lobby',players={[me()]={}}, invited={}}
 A.refresh()
end
function A.invite()
 local g=A.game
 if not host() or g.phase~='lobby' then return end
 if not UnitIsPlayer('target') or UnitIsUnit('target','player') or not CheckInteractDistance('target',3) then return A.say('Wähle einen nahen Spieler als Ziel.') end
 local n,r=UnitFullName('target'); if not n then return end
 n=n..'-'..((r and r~='') and r or GetNormalizedRealmName()); if g.players[n] then return A.say('Spieler nimmt bereits teil.') end; if g.invited[n] and g.invited[n]>time() then return A.say('Einladung bereits offen.') end; g.invited[n]=time()+60
 A.whisperOffers[n]=nil; A.inviteChecks[n]={id=g.id, deadline=time()+5}
 send(n,'INV|'..g.id..'|'..g.stake); A.say('Einladung an '..n..' – warte auf Addon-Antwort.')
end
function A.confirmWhisper(target,id)
 local g=A.game; local now=time()
 if not host() or g.phase~='lobby' or g.id~=id or not g.invited[target] or g.invited[target]<=now then return end
 if A.whisperOffers[target]~=id or (A.whisperCooldown[target] or 0)>now then return end
 A.whisperOffers[target]=nil
 local stake=g.stake==0 and 'Kostenlos' or A.money(g.stake)
 local msg='Hey! Lust auf Campfire Dice am Lagerfeuer? Einsatz: '..stake..'. Das kostenlose Addon findest du auf CurseForge: '..A.curseForgeURL..' - Installieren und mitwürfeln!'
 local fn=(C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
 if not fn then return A.say('Flüstern wird vom Client nicht unterstützt.') end
 local ok=pcall(fn,msg,'WHISPER',nil,target)
 if ok then A.whisperCooldown[target]=now+300; A.say('Flüstern an '..target..' angefragt.') else A.say('Flüstern fehlgeschlagen.') end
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
 local p=A.pending; if not p or A.game or time()>p.expires then return end
 A.game={id=p.id,host=p.host,stake=p.stake,phase='joining',players={}}; A.pending=nil
 send(p.host,'JOIN|'..p.id); A.refresh()
end
function A.start()
 local g=A.game; if not host() or g.phase~='lobby' or count(g.players)<2 then return A.say('Mindestens zwei Spieler nötig.') end
 if #('START|'..g.id..'|'..roster(g))>255 then return A.say('Teilnehmerliste zu lang.') end
 g.phase='pick'; broadcast(g,'START|'..g.id..'|'..roster(g)); A.refresh()
end
function A.pick(n)
 local g=A.game; n=tonumber(n); if not g or g.phase~='pick' or g.choice or not valid(n) then return A.say('Wähle eine ganze Zahl von 1 bis 100.') end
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
 if #winners>1 then
  g.phase='tie'; g.tied={}; for _,n in ipairs(winners) do g.tied[n]=true end
  for _,p in pairs(g.players) do p.tie=nil end
  broadcast(g,'TIE|'..g.id..'|'..table.concat(winners,',')); return
 end
 g.phase='finishing'; broadcast(g,'WIN|'..g.id..'|'..winners[1])
end
function A.tieRoll()
 local g=A.game; if not g or g.phase~='tie' or not g.tied[me()] or g.rolled then return end
 g.rolled=true; g.sent=false; g.localRoll=nil; RandomRoll(1,100); A.refresh()
end
function A.cancel()
 local g=A.game; if not g then A.pending=nil; A.refresh(); return end
 if host() and g.phase~='done' then broadcast(g,'END|'..g.id) elseif g.phase~='done' then send(g.host,'LEAVE|'..g.id) end
 A.game=nil; A.refresh()
end
local function parseRoster(s) local t={}; for n in s:gmatch('[^,]+') do if #n>100 or not n:find('-',1,true) or t[n] then return nil end; t[n]={} end; if count(t)>A.maxPlayers or count(t)<2 then return nil end; return t end
function A.receive(sender,msg)
 if type(msg)~='string' or #msg>255 then return end
 local op,id,arg,extra=strsplit('|',msg); if type(sender)~='string' or #sender>100 or not id or #id>40 or not id:match('^%d+%-%d+$') then return end
 local g=A.game
 if op=='ACK' then local p=A.inviteChecks[sender]; if (p and p.id==id) or A.whisperOffers[sender]==id then A.inviteChecks[sender]=nil; A.whisperOffers[sender]=nil; if A.dismissWhisper then A.dismissWhisper(sender,id) end; A.say('Addon-Antwort von '..sender) end
 elseif op=='INV' then local stake=tonumber(arg); if stake and stake>=0 and stake<=10000099 and stake==math.floor(stake) then send(sender,'ACK|'..id); if not g and not A.pending then A.pending={host=sender,id=id,stake=stake,expires=time()+60}; A.say('Einladung von '..sender..': '..A.money(stake)); if A.frame then A.frame:Show() end end end
 elseif g and g.id==id then
  if op=='JOIN' and host() and g.phase=='lobby' and g.invited[sender] and g.invited[sender]>=time() and not g.players[sender] then
   A.inviteChecks[sender]=nil; A.whisperOffers[sender]=nil; if A.dismissWhisper then A.dismissWhisper(sender,id) end
   if count(g.players)<A.maxPlayers then g.players[sender]={}; if #('LOBBY|'..id..'|'..roster(g))<=255 then broadcast(g,'LOBBY|'..id..'|'..roster(g)) else g.players[sender]=nil; send(sender,'END|'..id) end else send(sender,'END|'..id) end
  elseif op=='LEAVE' and host() and g.players[sender] and g.phase~='done' then A.cancel()
  elseif sender==g.host and op=='LOBBY' and (g.phase=='joining' or g.phase=='lobby') then local r=parseRoster(arg or ''); if r and r[me()] and r[g.host] then g.players=r; g.phase='lobby' end
  elseif sender==g.host and op=='START' and g.phase=='lobby' then local r=parseRoster(arg or ''); if r and r[me()] and r[g.host] then g.players=r; g.phase='pick' end
  elseif op=='READY' and host() and g.phase=='pick' and g.players[sender] then
   g.players[sender].ready=true; local all=true; for _,p in pairs(g.players) do if not p.ready then all=false end end
   if all then g.phase='roll'; broadcast(g,'ROLL|'..id) end
  elseif sender==g.host and op=='ROLL' and (g.phase=='pick' or (host() and g.phase=='roll' and not g.rolled)) then g.phase='roll'; g.rolled=false
  elseif op=='RESULT' and host() and g.phase=='roll' and g.players[sender] then
   local n,r=tonumber(arg),tonumber(extra); local p=g.players[sender]; if valid(n) and valid(r) and not p.roll then p.choice=n; p.roll=r; finish(g) end
  elseif sender==g.host and op=='TIE' and (g.phase=='roll' or g.phase=='tie') then local r=parseRoster(arg or ''); if not r then return end; for n in pairs(r) do if not g.players[n] then return end end; g.phase='tie'; g.tied=r; g.rolled=false; g.deadline=time()+120
  elseif op=='TR' and host() and g.phase=='tie' and g.tied[sender] and valid(tonumber(arg)) then
   local p=g.players[sender]; if not p.tie then p.tie=tonumber(arg) end
   local high=0; local winners={}; for n in pairs(g.tied) do local r=g.players[n].tie; if not r then A.refresh(); return end; if r>high then high=r; winners={n} elseif r==high then winners[#winners+1]=n end end
   if #winners==1 then g.phase='finishing'; broadcast(g,'WIN|'..id..'|'..winners[1]) else g.tied={}; for _,n in ipairs(winners) do g.tied[n]=true; g.players[n].tie=nil end; broadcast(g,'TIE|'..id..'|'..table.concat(winners,',')) end
  elseif sender==g.host and op=='WIN' and (g.phase=='roll' or g.phase=='tie' or g.phase=='finishing') and g.players[arg] then
   g.phase='done'; g.winner=arg; local pot=g.stake*count(g.players); A.say('Gewinner: '..arg..' – Pot: '..A.money(pot)); CampfireDiceDB.history=CampfireDiceDB.history or {}; table.insert(CampfireDiceDB.history,1,{winner=arg,pot=pot,date=time()}); if #CampfireDiceDB.history>50 then table.remove(CampfireDiceDB.history) end
  elseif sender==g.host and op=='END' then A.game=nil; A.say('Runde beendet.') end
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
 if event=='PLAYER_LOGIN' then if type(CampfireDiceDB)~='table' then CampfireDiceDB={history={}} end; if type(CampfireDiceDB.history)~='table' then CampfireDiceDB.history={} end; C_ChatInfo.RegisterAddonMessagePrefix(A.prefix); A.say('Bereit: /cdice')
 elseif event=='CHAT_MSG_ADDON' then local prefix,msg,_,sender=...; if prefix==A.prefix then A.receive(sender,msg) end
 elseif event=='CHAT_MSG_SYSTEM' then
  local g=A.game; if not g or not g.rolled or not RANDOM_ROLL_RESULT then return end
  local pattern,order=rollPattern(RANDOM_ROLL_RESULT); local captures={string.match((...),pattern)}; local v={}; for i,k in ipairs(order) do v[k]=captures[i] end
  if v[1]~=UnitName('player') and v[1]~=me() then return end
  local r=tonumber(v[2]); if not valid(r) or tonumber(v[3])~=1 or tonumber(v[4])~=100 then return end
  g.localRoll=r; A.refresh()
  if g.phase=='roll' and not g.sent then g.sent=true; send(g.host,'RESULT|'..g.id..'|'..g.choice..'|'..r)
  elseif g.phase=='tie' and not g.sent then g.sent=true; send(g.host,'TR|'..g.id..'|'..r) end
 end
end)

local elapsed=0
f:SetScript('OnUpdate',function(_,dt)
 elapsed=elapsed+dt; if elapsed<1 then return end; elapsed=0
 A.checkInvites()
 local g=A.game
 if A.pending and time()>A.pending.expires then A.pending=nil; A.refresh() end
 if g then
  if g.watchPhase~=g.phase then g.watchPhase=g.phase; g.deadline=time()+(g.phase=='lobby' and 300 or 120) end
  if g.phase~='done' and time()>g.deadline then A.say('Zeitlimit: Runde abgebrochen. Keine Auszahlung.'); A.cancel() end
 end
end)
