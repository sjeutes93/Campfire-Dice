local _, A=...
local L=A.L
-- Legacy clients use SetTexture(r,g,b,a) for solid colors.
local function solid(t,r,g,b,a) if t.SetColorTexture then t:SetColorTexture(r,g,b,a) else t:SetTexture(r,g,b,a) end end
local f=CreateFrame('Frame','CampfireDiceFrame',UIParent,BackdropTemplateMixin and 'BackdropTemplate' or nil); A.frame=f
f:SetSize(568,690); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetMovable(true); f:SetClampedToScreen(true); f:EnableMouse(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',function(self) self:StopMovingOrSizing(); local point,_,relative,x,y=self:GetPoint(); if CampfireDiceDB then CampfireDiceDB.position={point=point,relative=relative,x=x,y=y} end end)
local function surface(parent,x,y,w,h,r,g,b)
 local p=CreateFrame('Frame',nil,parent); p:SetSize(w,h); p:SetPoint('TOPLEFT',x,y)
 local bg=p:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); solid(bg,r,g,b,.98)
 local line=p:CreateTexture(nil,'BORDER'); line:SetPoint('TOPLEFT'); line:SetPoint('TOPRIGHT'); line:SetHeight(1); solid(line,.48,.33,.18,.8); return p,bg
end
f:SetBackdrop({bgFile='Interface/Tooltips/UI-Tooltip-Background',edgeFile='Interface/Tooltips/UI-Tooltip-Border',edgeSize=16,insets={left=4,right=4,top=4,bottom=4}}); f:SetBackdropColor(.045,.037,.032,1); f:SetBackdropBorderColor(.65,.46,.25,1)
local function text(parent,x,y,w,font,value)
 local t=parent:CreateFontString(nil,'OVERLAY',font or 'GameFontNormal'); t:SetPoint('TOPLEFT',x,y); t:SetWidth(w); t:SetJustifyH('LEFT'); t:SetText(value or ''); return t
end
local function center(t) t:SetJustifyH('CENTER'); return t end
local header=surface(f,16,-16,536,92,.12,.08,.05)
local banner=header:CreateTexture(nil,'BACKGROUND',nil,1); banner:SetAllPoints(); banner:SetTexture('Interface/AddOns/CampfireDice/Media/Header')
local shade=header:CreateTexture(nil,'ARTWORK'); shade:SetAllPoints(); solid(shade,.05,.035,.025,.62)
local art=header:CreateTexture(nil,'OVERLAY'); art:SetSize(74,74); art:SetPoint('LEFT',10,0); art:SetTexture('Interface/AddOns/CampfireDice/Media/Logo')
local title=text(header,108,-14,370,'GameFontNormalHuge','Campfire Dice'); title:SetTextColor(1,.82,.49)
local status=text(header,108,-54,300,'GameFontHighlight','')
local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT'); close:SetFrameLevel(header:GetFrameLevel()+5)
local steps={}
for i,label in ipairs({L('Vorrunde'),L('Zahl wählen'),L('Würfeln'),L('Ergebnis')}) do
 local panel,bg=surface(f,16+(i-1)*135,-118,131,28,.10,.08,.06)
 steps[i]={bg=bg,t=center(text(panel,0,-8,131,'GameFontHighlightSmall',label))}
end
local potPanel=surface(f,16,-156,264,64,.12,.09,.06)
local countPanel=surface(f,288,-156,264,64,.12,.09,.06)
local potLabel=text(potPanel,12,-8,240,'GameFontHighlightSmall',L('GESAMTER POT'))
local pot=text(potPanel,12,-26,240,'GameFontNormalLarge')
local progressLabel=text(countPanel,12,-8,240,'GameFontHighlightSmall',L('TEILNEHMER'))
local count=text(countPanel,12,-26,240,'GameFontNormalLarge')
local track=countPanel:CreateTexture(nil,'BACKGROUND',nil,2)
track:SetPoint('TOPLEFT',12,-52); track:SetSize(240,4); solid(track,.25,.19,.14,1)
local fill=countPanel:CreateTexture(nil,'ARTWORK')
fill:SetPoint('TOPLEFT',12,-52); fill:SetHeight(4); solid(fill,.54,.75,.40,1)
local roster=surface(f,16,-230,536,205,.08,.065,.05)
local rosterHeading=text(roster,12,-9,370,'GameFontNormalSmall',L('SPIELER AM LAGERFEUER'))
local timer=text(roster,377,-9,146,'GameFontHighlightSmall')
timer:SetJustifyH('RIGHT')
local rows={}
for i=1,A.maxPlayers do
 local col=math.floor((i-1)/5)
 local row=(i-1)%5
 local p,bg=surface(roster,10+col*260,-28-row*34,256,31,.14,.11,.08)
 local marker=p:CreateTexture(nil,'ARTWORK')
 marker:SetPoint('TOPLEFT',1,-2); marker:SetSize(3,27)
 local name=text(p,10,-4,130,'GameFontHighlightSmall')
 local stake=text(p,10,-17,130,'GameFontHighlightSmall')
 if name.SetWordWrap then name:SetWordWrap(false); stake:SetWordWrap(false) end
 local badge,badgeBg=surface(p,148,-6,82,19,.15,.13,.11)
 local status=center(text(badge,2,-4,78,'GameFontHighlightSmall'))
 stake:SetTextColor(.85,.75,.61)
 local withdraw=CreateFrame('Button',nil,p,'UIPanelCloseButton')
 withdraw:SetSize(19,19)
 withdraw:SetPoint('RIGHT',-3,0)
 withdraw:SetScript('OnClick',function(self) A.withdrawInvite(self.invitedName) end)
 withdraw:SetScript('OnEnter',function(self)
  GameTooltip:SetOwner(self,'ANCHOR_RIGHT')
  GameTooltip:SetText(L('Einladung zurückziehen'))
  GameTooltip:AddLine(self.invitedName,1,1,1)
  GameTooltip:Show()
 end)
 withdraw:SetScript('OnLeave',function() GameTooltip:Hide() end)
 p:EnableMouse(true)
 p:SetScript('OnEnter',function(self)
  if not self.playerName then return end
  GameTooltip:SetOwner(self,'ANCHOR_RIGHT')
  GameTooltip:SetText(self.playerName)
  GameTooltip:Show()
 end)
 p:SetScript('OnLeave',function() GameTooltip:Hide() end)
 rows[i]={p=p,bg=bg,marker=marker,badge=badgeBg,n=name,s=status,stake=stake,withdraw=withdraw}
end
local action=surface(f,16,-445,536,142,.16,.105,.065)
local headline=center(text(action,12,-10,512,'GameFontNormalLarge')); local hint=center(text(action,16,-36,504,'GameFontHighlightSmall')); hint:SetHeight(28)
local function edit(x,w,default,max) local e=CreateFrame('EditBox',nil,action,'InputBoxTemplate'); e:SetSize(w,25); e:SetPoint('TOPLEFT',x,-77); e:SetAutoFocus(false); e:SetNumeric(true); e:SetMaxLetters(max); e:SetText(default); e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); return e end
local gold=edit(68,88,'0',6); local silver=edit(215,75,'0',2); local number=edit(224,88,'',3)
local gl=text(action,12,-84,55,'GameFontNormalSmall','Gold'); local sl=text(action,162,-84,50,'GameFontNormalSmall',L('Silber'))
local notice=center(text(f,16,-655,536,'GameFontHighlightSmall')); notice:SetHeight(26); notice:SetTextColor(1,.72,.42)
local buttons={}; local function button(key,label,parent,x,y,w,fn,primary)
 local b=CreateFrame('Button',nil,parent); b:SetSize(w,32); b:SetPoint('TOPLEFT',x,y); local bg=b:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); local function paint() if primary then solid(bg,.48,.25,.09,1) else solid(bg,.20,.15,.10,1) end end; paint()
 local edge=b:CreateTexture(nil,'BORDER'); edge:SetPoint('TOPLEFT'); edge:SetPoint('TOPRIGHT'); edge:SetHeight(1); solid(edge,.82,.59,.30,.8); local bottom=b:CreateTexture(nil,'BORDER'); bottom:SetPoint('BOTTOMLEFT'); bottom:SetPoint('BOTTOMRIGHT'); bottom:SetHeight(1); solid(bottom,.08,.05,.03,1); local hi=b:CreateTexture(nil,'HIGHLIGHT'); hi:SetAllPoints(); solid(hi,1,.78,.40,.16); local t=center(text(b,3,-9,w-6,'GameFontHighlight',label)); b.label=t; b:SetScript('OnClick',fn); b:SetScript('OnEnable',function() t:SetAlpha(1); paint() end); b:SetScript('OnDisable',function() t:SetAlpha(.4); solid(bg,.13,.11,.09,1) end); buttons[key]=b; return b
end
button('free',L('Kostenlos'),action,320,-75,176,function() gold:SetText('0'); silver:SetText('0') end)
button('create',L('Runde erstellen'),action,12,-109,512,function() A.create(gold:GetText(),silver:GetText()) end,true)
button('invite',L('+ Ziel einladen'),action,12,-109,250,A.invite); button('hostReady',L('Ich bin bereit'),action,274,-109,250,A.ready,true)
button('guestReady',L('Ich bin bereit'),action,12,-109,512,A.ready,true)
button('accept',L('Mitspielen'),action,12,-109,250,A.accept,true); button('decline',L('Ablehnen'),action,274,-109,250,A.decline)
number:SetScript('OnEnterPressed',function(self) if A.game and A.game.phase=='pick' then A.pick(self:GetText()) end; self:ClearFocus() end)
button('pick',L('Zahl bestätigen'),action,12,-109,512,function() A.pick(number:GetText()) end,true); button('roll',L('Jetzt würfeln!'),action,12,-109,512,A.roll,true); button('tie',L('Stichrunde würfeln'),action,12,-109,512,A.tieRoll,true)
button('cancel',L('Runde verlassen'),f,16,-597,264,function() local g=A.game
 if g and g.phase~='done' then
  local prompt=g.host~=A.me() and (g.phase=='joining' or g.phase=='lobby') and L('Vorrunde wirklich verlassen?') or L('Runde wirklich verlassen? Die laufende Runde wird abgebrochen.')
  StaticPopup_Show('CAMPFIREDICE_LEAVE',prompt)
 else A.cancel() end end)
button('history',L('Spielverlauf'),f,424,-597,128,function() local h=(CampfireDiceDB or {}).history or {}; if #h==0 then A.say(L('Noch keine abgeschlossenen Runden.')) end; for i,v in ipairs(h) do if i>10 then break end; A.say(v.winner..' – '..A.money(v.pot)) end end)
StaticPopupDialogs['CAMPFIREDICE_LEAVE']={text='%s',button1=L('Verlassen'),button2=L('Bleiben'),timeout=0,whileDead=true,hideOnEscape=true,OnAccept=A.cancel}
local rematch=button('rematch',L('Revanche mit derselben Gruppe'),action,12,-109,512,A.rematch,true)
local trade=button('trade',L('Mit Gewinner handeln'),action,12,-109,512,function() A.tradeWinner() end,true)
local share=surface(f,32,-231,504,188,.17,.11,.07)
share:SetFrameLevel(f:GetFrameLevel()+15)
text(share,14,-12,476,'GameFontNormalLarge',L('Campfire Dice teilen'))
local shareHint=text(share,14,-40,476,'GameFontHighlightSmall',L('Kopiere den Downloadlink mit Strg+C oder flüstere ihn deinem Ziel.'))
shareHint:SetHeight(26)
local link=CreateFrame('EditBox',nil,share,'InputBoxTemplate')
link:SetSize(455,26)
link:SetPoint('TOPLEFT',22,-77)
link:SetAutoFocus(false)
link:SetText(A.curseForgeURL)
link:SetScript('OnTextChanged',function(self)
 if self:GetText()~=A.curseForgeURL then self:SetText(A.curseForgeURL) end
end)
link:SetScript('OnMouseUp',function(self) self:HighlightText() end)
link:SetScript('OnEscapePressed',function(self) self:ClearFocus(); share:Hide() end)
share:SetScript('OnHide',function() link:ClearFocus() end)
share:Hide()
f:SetScript('OnHide',function() share:Hide() end)
local function toggleShare()
 if share:IsShown() then share:Hide(); return end
 share:Show()
 link:SetFocus()
 link:HighlightText()
end
button('share',L('Addon teilen'),f,288,-597,128,toggleShare)
button('shareSend',L('Link an Ziel flüstern'),share,14,-130,284,function()
 local target=A.recommendTarget()
 if target then StaticPopup_Show('CAMPFIREDICE_SHARE',target,nil,target) end
end,true)
button('shareClose',L('Schließen'),share,310,-130,180,function() share:Hide() end)
StaticPopupDialogs['CAMPFIREDICE_SHARE']={
 text=L('Downloadlink an %s flüstern?'),button1=L('Flüstern'),button2=L('Nein'),
 timeout=0,whileDead=true,hideOnEscape=true,
 OnAccept=function(_,target) A.recommendPlayer(target) end,
}
local finder=surface(f,32,-231,504,274,.17,.11,.07)
finder:SetFrameLevel(f:GetFrameLevel()+16)
text(finder,14,-10,360,'GameFontNormalLarge',L('Spieler in der Nähe'))
local finderStatus=text(finder,14,-42,476,'GameFontHighlightSmall')
local finderHint=text(finder,14,-58,476,'GameFontHighlightSmall')
local finderRows={}
local page=1
local function paintFinder()
 local names,searching=A.nearbyResults()
 local lastPage=math.max(1,math.ceil(#names/5))
 page=math.min(page,lastPage)
 finderStatus:SetText(#names>0 and string.format(L('%d spielbereit · Seite %d/%d'),#names,page,lastPage)
  or searching and L('Suche läuft …') or L('Keine spielbereiten Spieler gefunden.'))
 local canInvite=A.game and A.game.host==A.me() and A.game.phase=='lobby'
 local availability=buttons.findAvailable
 local remaining=A.availableSeconds()
 if remaining>0 then
  finderHint:SetText(string.format(L('Noch %d:%02d spielbereit'),math.floor(remaining/60),remaining%60))
 elseif canInvite then
  finderHint:SetText(L('Wähle einen Spieler aus, um ihn einzuladen.'))
 else
  finderHint:SetText(L('Erstelle eine Lobby, um Spieler einzuladen.'))
 end
 availability.label:SetText(A.isAvailable() and L('Spielbereit · Ausblenden') or L('5 Min. spielbereit melden'))
 if A.game or A.pending then availability:Disable() else availability:Enable() end
 if searching then buttons.findScan:Disable() else buttons.findScan:Enable() end
 if page>1 then buttons.findPrev:Enable() else buttons.findPrev:Disable() end
 if page<lastPage then buttons.findNext:Enable() else buttons.findNext:Disable() end
 for i,row in ipairs(finderRows) do
  row.player=names[(page-1)*5+i]
  row.label:SetText(row.player or '')
  if row.player then
   row.button:Show()
   if canInvite then row.button:Enable() else row.button:Disable() end
  else row.button:Hide() end
 end
end
for i=1,5 do
 local y=-78-(i-1)*26
 local row={label=text(finder,14,y-6,304,'GameFontHighlightSmall')}
 row.button=button('nearbyRow'..i,L('Einladen'),finder,332,y,157,function()
  if row.player then A.inviteNearby(row.player) end
 end)
 row.button:SetHeight(24)
 finderRows[i]=row
end
button('findPrev','‹',finder,14,-210,34,function() page=page-1; paintFinder() end)
button('findNext','›',finder,54,-210,34,function() page=page+1; paintFinder() end)
button('findScan',L('Suchen'),finder,98,-210,98,function() page=1; A.scanNearby() end)
button('findAvailable',L('5 Min. spielbereit melden'),finder,202,-210,202,A.toggleAvailable)
button('findClose',L('Schließen'),finder,410,-210,79,function() finder:Hide() end)
finder:Hide()
button('nearby',L('Spieler finden'),header,308,-48,107,function()
 if finder:IsShown() then finder:Hide(); return end
 share:Hide()
 page=1
 finder:Show()
 A.scanNearby()
 paintFinder()
end)
f:SetScript('OnHide',function() share:Hide(); finder:Hide() end)
share:SetScript('OnShow',function() finder:Hide() end)
local finderElapsed=0
finder:SetScript('OnUpdate',function(_,dt)
 finderElapsed=finderElapsed+dt
 if finderElapsed>=1 then finderElapsed=0; paintFinder() end
end)
local result=center(text(action,12,-71,512,'GameFontNormalHuge')); result:SetTextColor(1,.82,.38)
local lastId, lastPhase, lastRolled
local restored=false
local anim=CreateFrame('Frame',nil,f); local tick=0; local animated=false; local animationTime=0; local shownWinner; local soundEnabled=false
local function sound(id) if soundEnabled and PlaySound then pcall(PlaySound,id) end end
anim:SetScript('OnUpdate',function(_,dt) if not animated then return end; animationTime=animationTime+dt; if animationTime>3 then result:SetText(L('Warte auf Ergebnis …')); animated=false; return end; tick=tick+dt; if tick>=.08 then tick=0; result:SetText(tostring(math.random(1,100))) end end)
local statsPanel=surface(f,16,-635,536,17,.10,.075,.05)
local statsText=text(statsPanel,10,-3,370,'GameFontHighlightSmall'); local audio=CreateFrame('CheckButton',nil,statsPanel,'UICheckButtonTemplate'); audio:SetSize(22,22); audio:SetPoint('RIGHT',-64,0); text(statsPanel,467,-3,60,'GameFontHighlightSmall',L('Klang')); audio:SetScript('OnClick',function(self) soundEnabled=not not self:GetChecked(); if CampfireDiceDB then CampfireDiceDB.sound=soundEnabled end end)
local function toggleWindow()
 if f:IsShown() then share:Hide(); f:Hide() else A.render(); f:Show() end
end
if Minimap then
 local mini=CreateFrame('Button','CampfireDiceMinimapButton',Minimap)
 mini:SetSize(30,30)
 mini:SetPoint('TOPRIGHT',Minimap,'TOPRIGHT',-3,-3)
 mini:SetFrameLevel(Minimap:GetFrameLevel()+5)
 mini:SetNormalTexture('Interface/AddOns/CampfireDice/Media/Logo')
 mini:SetHighlightTexture('Interface/Minimap/UI-Minimap-ZoomButton-Highlight')
 mini:SetScript('OnClick',toggleWindow)
 mini:SetScript('OnEnter',function(self)
  GameTooltip:SetOwner(self,'ANCHOR_LEFT')
  GameTooltip:SetText('Campfire Dice')
  GameTooltip:AddLine(L('Klicken zum Öffnen / Schließen')..' · /camproll',1,1,1)
  GameTooltip:Show()
 end)
 mini:SetScript('OnLeave',function() GameTooltip:Hide() end)
end
local function scale(delta) local db=CampfireDiceDB or {}; db.scale=math.max(.65,math.min(1.25,(db.scale or 1)+delta)); f:SetScale(db.scale) end
button('smaller','−',header,421,-48,30,function() scale(-.1) end)
button('larger','+',header,457,-48,30,function() scale(.1) end)
local function short(n) return (n or '?'):match('^[^-]+') or '?' end
local function setProgress(label,complete,total,description)
 progressLabel:SetText(label)
 count:SetText(description or string.format(L('%d von %d'),complete,total))
 if complete>0 and total>0 then
  fill:SetWidth(240*complete/total)
  fill:Show()
 else
  fill:Hide()
 end
end
local rowColors={
  ready={.64,.85,.53,.16,.24,.14},
  waiting={1,.79,.43,.28,.19,.10},
  winner={1,.85,.48,.34,.23,.09},
  neutral={.76,.70,.62,.20,.17,.14},
}
local function paintRow(row,tone)
 local r,g,b,br,bg,bb=(unpack or table.unpack)(rowColors[tone])
 row.s:SetTextColor(r,g,b)
 solid(row.marker,r,g,b,.95)
 solid(row.badge,br,bg,bb,1)
 solid(row.bg,br*.7,bg*.7,bb*.7,1)
end
local function updateTimers()
 local g=A.game
 local p=A.pending
 local now=time()
 local deadline=g and g.phase~='done' and g.deadline or p and p.expires
 if deadline then
  local remaining=math.max(0,deadline-now)
  timer:SetText(string.format(L('Noch %d:%02d'),math.floor(remaining/60),remaining%60))
  if remaining<=15 then timer:SetTextColor(1,.51,.37) else timer:SetTextColor(.85,.76,.61) end
 else timer:SetText('') end
 if not g or g.phase~='lobby' then return end
 for _,row in ipairs(rows) do
  local name=row.withdraw.invitedName
  if name and row.p:IsShown() then
   row.stake:SetText(string.format(L('Läuft ab in %d s'),math.max(0,(g.invited[name] or 0)-now)))
  end
 end
end
function A.updateInviteTimers()
 if f:IsShown() then updateTimers() end
end
local timerFrame=CreateFrame('Frame',nil,f)
local timerElapsed=0
timerFrame:SetScript('OnUpdate',function(_,dt)
 timerElapsed=timerElapsed+dt
 if timerElapsed<.25 then return end
 timerElapsed=0
 updateTimers()
end)
function A.render()
 local db=CampfireDiceDB or {}; if not restored and CampfireDiceDB then restored=true; f:SetScale(type(db.scale)=='number' and math.max(.65,math.min(1.25,db.scale)) or 1); local p=db.position; if type(p)=='table' and type(p.x)=='number' and type(p.y)=='number' then f:ClearAllPoints(); f:SetPoint('CENTER',UIParent,'CENTER',0,0); if p.point and p.relative then pcall(function() f:ClearAllPoints(); f:SetPoint(p.point,UIParent,p.relative,p.x,p.y) end) end end end; local st=db.stats or {}; soundEnabled=db.sound==true; audio:SetChecked(soundEnabled); statsText:SetText(string.format(L('Siege %d   |   Niederlagen %d   |   Serie %d   |   Rekord %d'),st.wins or 0,(st.games or 0)-(st.wins or 0),st.streak or 0,st.best or 0))
 for key,b in pairs(buttons) do if key~='shareSend' and key~='shareClose' and not key:match('^find') and not key:match('^nearbyRow') then b:Hide(); b:Enable() end end; for _,r in ipairs(rows) do r.p:Hide(); r.withdraw:Hide(); r.withdraw.invitedName=nil end; gold:Hide(); silver:Hide(); number:Hide(); gl:Hide(); sl:Hide(); result:SetText(''); buttons.history:Show(); buttons.share:Show(); buttons.smaller:Show(); buttons.nearby:Show(); if finder:IsShown() then paintFinder() end; buttons.larger:Show(); hint:SetText(''); pot:SetText('—'); potLabel:SetText(L('GESAMTER POT')); setProgress(L('TEILNEHMER'),0,A.maxPlayers,'—'); updateTimers()
 notice:SetText(A.notice or ''); local g,p=A.game,A.pending; local phase=g and g.phase or 'lobby'; if not g or g.id~=lastId or phase~=lastPhase or g.rolled~=lastRolled then animated=false; animationTime=0; tick=0 end; lastPhase=phase; lastRolled=g and g.rolled; local idx=({pick=2,roll=3,tie=3,finishing=4,done=4})[phase] or 1
 for i,v in ipairs(steps) do solid(v.bg,i==idx and .36 or .10,i==idx and .20 or .08,i==idx and .08 or .06,1); v.t:SetTextColor(i<=idx and 1 or .55,i<=idx and .82 or .53,i<=idx and .49 or .50) end
 rosterHeading:SetText(L('SPIELER AM LAGERFEUER'))
 if not g then lastId=nil; if p then potLabel:SetText(L('EINSATZ PRO SPIELER')); pot:SetText(p.stake==0 and L('Kostenlos') or A.money(p.stake)) end; status:SetText(p and L('Einladung erhalten') or L('Bereit für eine neue Runde')); headline:SetText(p and (L('Einladung von ')..short(p.host)) or L('Erstelle deine Runde')); hint:SetText(p and (L('Einsatz pro Spieler: ')..A.money(p.stake)..L(' • Auszahlung manuell')) or L('Wähle einen Einsatz oder spiele kostenlos.')); if p then buttons.accept:Show(); buttons.decline:Show() else gold:Show(); silver:Show(); gl:Show(); sl:Show(); buttons.free:Show(); buttons.create:Show() end; return end
 if lastId~=g.id then number:SetText(''); lastId=g.id end
 local names={}
 for name in pairs(g.players) do names[#names+1]=name end
 local first=phase=='done' and g.winner or g.host
 table.sort(names,function(a,b)
  if a==first then return b~=first end
  if b==first then return false end
  return a<b
 end)
 if phase=='done' then rosterHeading:SetText(string.format(L('TEILNEHMER DIESER RUNDE · %d'),#names)) end
 setProgress(L('TEILNEHMER'),#names,A.maxPlayers,#names..' / '..A.maxPlayers); pot:SetText(g.stake==0 and L('Kostenlos') or A.money(g.stake*#names)); buttons.cancel:Show(); buttons.cancel.label:SetText(phase=='done' and L('Runde schließen') or L('Runde verlassen'))
 local completed,eligible=0,0
 for i,n in ipairs(names) do
  local r,player=rows[i],g.players[n]
  local own=n==A.me()
  local win=n==g.winner
  local ready,playerStatus
  local label=short(n)..(own and L(' (Du)') or '')
  r.p.playerName=n
  r.stake:Show()
  r.stake:SetText(n==g.host and L('Gastgeber') or '')
  local inLobby=phase=='lobby'
  if inLobby then
   ready=player.lobbyReady
   playerStatus=ready and L('Bereit') or L('Nicht bereit')
   r.stake:SetText((n==g.host and L('Gastgeber')..' · ' or '')..(g.stake==0 and L('Kostenlos') or A.money(g.stake)))
   r.stake:Show()
  else
   if phase=='pick' then
    ready=player.ready or (own and g.choice)
    playerStatus=ready and L('Bereit') or L('Wählt')
   elseif phase=='roll' then
    ready=player.rolled
    playerStatus=ready and L('Gewürfelt') or L('Würfelt noch')
   elseif phase=='tie' and g.tied[n] then
    ready=player.tieRolled
    playerStatus=ready and L('Gewürfelt') or L('Würfelt noch')
   elseif phase=='tie' then
    playerStatus='—'
   elseif phase=='done' and player.choice and player.roll then
    r.stake:SetText(string.format(L('Zahl %d · Wurf %d'),player.choice,player.roll))
    playerStatus=(win and '★ ' or '')..'Δ '..math.abs(player.choice-player.roll)
   else
    playerStatus=win and L('Sieger') or n==g.host and L('Gastgeber') or L('Dabei')
   end
  end
  if inLobby or phase=='pick' or phase=='roll' or (phase=='tie' and g.tied[n]) then
   eligible=eligible+1
   if ready then completed=completed+1 end
  end
  r.n:SetText(label)
  r.s:SetText(playerStatus)
  paintRow(r,win and 'winner' or ready and 'ready' or playerStatus=='—' and 'neutral' or phase=='done' and 'neutral' or 'waiting')
  r.p:Show()
 end
 status:SetText(({joining=L('Einladung angenommen'),lobby=L('Lobby geöffnet'),pick=L('Geheime Auswahl'),roll=L('Würfelrunde'),tie=L('Stichrunde'),done=L('Runde beendet'),finishing=L('Auswertung')})[phase] or phase)
 if phase=='lobby' then
  headline:SetText(L('Vorrunde'))
  local isHost=g.host==A.me()
  local invited,invitedNames=A.openInvites(g)
  setProgress(L('BEREITSCHAFT'),completed,eligible,string.format(L('%d von %d bereit'),completed,eligible))
  for i,name in ipairs(invitedNames) do
   local r=rows[#names+i]
   if r then
    r.p.playerName=name
    r.n:SetText(short(name))
    r.s:SetText(L('Eingeladen'))
    r.stake:SetText(string.format(L('Läuft ab in %d s'),math.max(0,g.invited[name]-time())))
    r.stake:Show()
    r.withdraw.invitedName=name
    if isHost then r.withdraw:Show() end
    paintRow(r,'neutral')
    r.p:Show()
   end
  end
  local instructions=#names<2 and L('Mindestens zwei Spieler nötig.') or L('Die Runde startet, sobald alle bereit sind.')
  if invited>0 then instructions=string.format(L('Offene Einladungen: %d. Die Runde wartet auf Antworten.'),invited) end
  hint:SetText(instructions)
  local readyButton=isHost and buttons.hostReady or buttons.guestReady
  local ready=g.players[A.me()].lobbyReady
  readyButton:Show()
  readyButton.label:SetText(ready and L('Bereit') or g.readyRequested and L('Wartet') or L('Ich bin bereit'))
  if g.readyRequested or ready then readyButton:Disable() end
  if isHost then
   buttons.invite:Show()
   if #names+invited>=A.maxPlayers then buttons.invite:Disable() end
  end
 elseif phase=='joining' then headline:SetText(L('Du bist fast dabei!')); hint:SetText(L('Warte auf die Bestätigung des Gastgebers.'))
 elseif phase=='pick' then setProgress(L('ZAHLEN BESTÄTIGT'),completed,eligible); headline:SetText(L('Was ist deine Glückszahl?')); if not g.choice then number:Show(); buttons.pick:Show(); hint:SetText(L('Wähle geheim eine ganze Zahl von 1 bis 100.')) else result:SetText(tostring(g.choice)); hint:SetText(L('Deine Zahl steht fest. Warte auf die anderen.')) end
 elseif phase=='roll' then setProgress(L('WÜRFE BESTÄTIGT'),completed,eligible); headline:SetText(L('Jetzt entscheidet das Glück!')); hint:SetText(L('Deine Zahl: ')..tostring(g.choice or '?')..L(' • Kleinster Abstand gewinnt')); if not g.rolled then buttons.roll:Show() else animated=not g.localRoll and animationTime<3; result:SetText(g.localRoll and tostring(g.localRoll) or (animated and L('Würfelt …') or L('Warte auf Ergebnis …'))) end
 elseif phase=='tie' then setProgress(L('STICHWÜRFE BESTÄTIGT'),completed,eligible); headline:SetText(L('Gleichstand!')); hint:SetText(L('In der Stichrunde gewinnt die höchste Zahl.')); if g.tied and g.tied[A.me()] and not g.rolled then buttons.tie:Show() else result:SetText(g.localRoll and tostring(g.localRoll) or L('Warte auf die Stichrunde')) end
 elseif phase=='done' then
  local won=g.winner==A.me()
  count:SetText(short(g.winner))
  progressLabel:SetText(L('GEWINNER'))
  fill:Hide()
  if shownWinner~=g.id then shownWinner=g.id; sound('ReadyCheck') end
  local trading=not won and g.stake>0
  local isHost=g.host==A.me()
  local split=trading and isHost
  rematch:ClearAllPoints()
  rematch:SetPoint('TOPLEFT',split and 274 or 12,-109)
  rematch:SetWidth(split and 250 or 512)
  rematch.label:SetWidth(split and 244 or 506)
  rematch.label:SetText(split and L('Revanche') or L('Revanche mit derselben Gruppe'))
  if isHost then rematch:Show() end
  if trading then
   trade:SetWidth(split and 250 or 512)
   trade.label:SetWidth(split and 244 or 506)
   trade:Show()
  end
  headline:SetText(won and L('Du hast gewonnen!') or L('Wir haben einen Gewinner!'))
  result:SetText(g.stake>0 and A.money(won and g.payout or g.stake) or short(g.winner))
  if g.stake==0 then
   hint:SetText(L('Zahl / Wurf · Δ = Abstand · Danke fürs Mitspielen!'))
  elseif g.winner==A.me() then
   hint:SetText(string.format(L('Du erhältst %s von den Mitspielern.\nJeder zahlt dir %s per Handel.'),A.money(g.payout),A.money(g.stake)))
  else
   hint:SetText(string.format(L('Deine offene Zahlung an %s beträgt %s.\nZahle per Handel.'),short(g.winner),A.money(g.stake)))
  end
 else headline:SetText(L('Ergebnis wird berechnet …')) end
end
SLASH_CAMPFIREDICE1='/camproll'
SLASH_CAMPFIREDICE2='/cdice'
SlashCmdList.CAMPFIREDICE=toggleWindow
f:Hide()
-- A visible whisper is only sent after an explicit click.
local offers={}
StaticPopupDialogs['CAMPFIREDICE_WHISPER']={
 text=L('Keine Addon-Antwort von %s. Eine normale Flüsternachricht senden?'),
 button1=L('Flüstern'),button2=L('Nein'),timeout=30,whileDead=true,hideOnEscape=true,
 OnAccept=function(self,data) if data then A.confirmWhisper(data.target,data.id) end end,
 OnHide=function(self) if self.data then offers[self.data.target]=nil; A.whisperOffers[self.data.target]=nil end end,
}
function A.offerWhisper(target,id)
 if next(offers) then A.say(L('Keine Addon-Antwort von ')..target..L('. Bitte später erneut einladen.')); return end
 local data={target=target,id=id}; local popup=StaticPopup_Show('CAMPFIREDICE_WHISPER',target,nil,data)
 if popup then offers[target]=data end
end
function A.dismissWhisper(target,id)
 if offers[target] and offers[target].id==id then StaticPopup_Hide('CAMPFIREDICE_WHISPER'); offers[target]=nil end
end
