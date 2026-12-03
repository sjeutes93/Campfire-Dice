local _, A=...
local f=CreateFrame('Frame','CampfireDiceFrame',UIParent,'BackdropTemplate'); A.frame=f
f:SetSize(540,610); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetMovable(true); f:SetClampedToScreen(true); f:EnableMouse(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing)
local function surface(parent,x,y,w,h,r,g,b)
 local p=CreateFrame('Frame',nil,parent); p:SetSize(w,h); p:SetPoint('TOPLEFT',x,y)
 local bg=p:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); bg:SetColorTexture(r,g,b,.98)
 local line=p:CreateTexture(nil,'BORDER'); line:SetPoint('TOPLEFT'); line:SetPoint('TOPRIGHT'); line:SetHeight(1); line:SetColorTexture(.48,.33,.18,.8); return p,bg
end
f:SetBackdrop({bgFile='Interface/Tooltips/UI-Tooltip-Background',edgeFile='Interface/Tooltips/UI-Tooltip-Border',edgeSize=16,insets={left=4,right=4,top=4,bottom=4}}); f:SetBackdropColor(.045,.037,.032,1); f:SetBackdropBorderColor(.65,.46,.25,1)
local function text(parent,x,y,w,font,value)
 local t=parent:CreateFontString(nil,'OVERLAY',font or 'GameFontNormal'); t:SetPoint('TOPLEFT',x,y); t:SetWidth(w); t:SetJustifyH('LEFT'); t:SetText(value or ''); return t
end
local function center(t) t:SetJustifyH('CENTER'); return t end
local header=surface(f,16,-16,508,100,.12,.08,.05)
local art=header:CreateTexture(nil,'ARTWORK'); art:SetSize(88,88); art:SetPoint('LEFT',6,0); art:SetTexture('Interface/AddOns/CampfireDice/Media/Logo')
local title=text(header,108,-14,370,'GameFontNormalHuge','Campfire Dice'); title:SetTextColor(1,.82,.49)
text(header,108,-44,370,'GameFontHighlightSmall','DEIN SPIEL AM LAGERFEUER')
local status=text(header,108,-67,370,'GameFontNormal','')
local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT'); close:SetFrameLevel(header:GetFrameLevel()+5)
local steps={}; for i,label in ipairs({'Lobby','Zahl wählen','Würfeln','Ergebnis'}) do local p,bg=surface(f,16+(i-1)*128,-126,124,27,.10,.08,.06); steps[i]={bg=bg,t=center(text(p,0,-7,124,'GameFontHighlightSmall',i..'  '..label))} end
local potPanel=surface(f,16,-163,250,58,.12,.09,.06); local countPanel=surface(f,274,-163,250,58,.12,.09,.06)
text(potPanel,12,-7,226,'GameFontHighlightSmall','GESAMTER POT'); local pot=text(potPanel,12,-26,226,'GameFontNormalLarge')
text(countPanel,12,-7,226,'GameFontHighlightSmall','TEILNEHMER'); local count=text(countPanel,12,-26,226,'GameFontNormalLarge')
local roster=surface(f,16,-231,508,177,.08,.065,.05); text(roster,10,-8,488,'GameFontNormalSmall','SPIELER AM LAGERFEUER')
local rows={}; for i=1,10 do local col=math.floor((i-1)/5); local row=(i-1)%5; local p,bg=surface(roster,8+col*248,-27-row*29,244,26,.14,.11,.08); local n=text(p,8,-7,151,'GameFontHighlightSmall'); local st=text(p,160,-7,79,'GameFontNormalSmall'); rows[i]={p=p,bg=bg,n=n,s=st} end
local action=surface(f,16,-418,508,142,.12,.085,.055)
local headline=center(text(action,8,-9,492,'GameFontNormalLarge')); local hint=center(text(action,12,-32,484,'GameFontHighlightSmall')); hint:SetHeight(28)
local function edit(x,w,default,max) local e=CreateFrame('EditBox',nil,action,'InputBoxTemplate'); e:SetSize(w,25); e:SetPoint('TOPLEFT',x,-77); e:SetAutoFocus(false); e:SetNumeric(true); e:SetMaxLetters(max); e:SetText(default); e:SetScript('OnEscapePressed',function(self) self:ClearFocus() end); return e end
local gold=edit(68,88,'0',6); local silver=edit(215,75,'0',2); local number=edit(210,88,'',3)
local gl=text(action,12,-84,55,'GameFontNormalSmall','Gold'); local sl=text(action,162,-84,50,'GameFontNormalSmall','Silber')
local buttons={}; local function button(key,label,parent,x,y,w,fn,primary)
 local b=CreateFrame('Button',nil,parent); b:SetSize(w,28); b:SetPoint('TOPLEFT',x,y); local bg=b:CreateTexture(nil,'BACKGROUND'); bg:SetAllPoints(); local function paint() if primary then bg:SetColorTexture(.48,.25,.09,1) else bg:SetColorTexture(.20,.15,.10,1) end end; paint()
 local hi=b:CreateTexture(nil,'HIGHLIGHT'); hi:SetAllPoints(); hi:SetColorTexture(1,.78,.40,.16); local t=center(text(b,3,-7,w-6,'GameFontHighlight',label)); b.label=t; b:SetScript('OnClick',fn); b:SetScript('OnEnable',function() t:SetAlpha(1); paint() end); b:SetScript('OnDisable',function() t:SetAlpha(.4); bg:SetColorTexture(.13,.11,.09,1) end); buttons[key]=b; return b
end
button('free','Kostenlos',action,320,-75,176,function() gold:SetText('0'); silver:SetText('0') end)
button('create','Runde erstellen',action,12,-109,484,function() A.create(gold:GetText(),silver:GetText()) end,true)
button('invite','+ Ziel einladen',action,12,-109,236,A.invite); button('start','Runde starten',action,260,-109,236,A.start,true)
button('accept','Mitspielen',action,12,-109,236,A.accept,true); button('decline','Ablehnen',action,260,-109,236,function() A.pending=nil; A.refresh() end)
button('pick','Zahl bestätigen',action,12,-109,484,function() A.pick(number:GetText()) end,true); button('roll','Jetzt würfeln!',action,12,-109,484,A.roll,true); button('tie','Stichrunde würfeln',action,12,-109,484,A.tieRoll,true)
button('cancel','Runde verlassen',f,16,-570,250,function() if A.game and A.game.phase~='done' then StaticPopup_Show('CAMPFIREDICE_LEAVE') else A.cancel() end end)
button('history','Spielverlauf',f,274,-570,250,function() local h=(CampfireDiceDB or {}).history or {}; if #h==0 then A.say('Noch keine abgeschlossenen Runden.') end; for i,v in ipairs(h) do if i>10 then break end; A.say(v.winner..' – '..A.money(v.pot)) end end)
StaticPopupDialogs['CAMPFIREDICE_LEAVE']={text='Runde wirklich verlassen? Die laufende Runde wird abgebrochen.',button1='Verlassen',button2='Bleiben',timeout=0,whileDead=true,hideOnEscape=true,OnAccept=A.cancel}
local result=center(text(action,12,-70,484,'GameFontNormalHuge')); result:SetTextColor(1,.82,.38)
local lastId
local function short(n) return (n or '?'):match('^[^-]+') or '?' end
function A.render()
 for _,b in pairs(buttons) do b:Hide(); b:Enable() end; for _,r in ipairs(rows) do r.p:Hide() end; gold:Hide(); silver:Hide(); number:Hide(); gl:Hide(); sl:Hide(); result:SetText(''); buttons.history:Show(); hint:SetText(''); pot:SetText('—'); count:SetText('0 / 10')
 local g,p=A.game,A.pending; local phase=g and g.phase or 'lobby'; local idx=({pick=2,roll=3,tie=3,finishing=4,done=4})[phase] or 1
 for i,v in ipairs(steps) do v.bg:SetColorTexture(i==idx and .36 or .10,i==idx and .20 or .08,i==idx and .08 or .06,1); v.t:SetTextColor(i<=idx and 1 or .55,i<=idx and .82 or .53,i<=idx and .49 or .50) end
 if not g then lastId=nil; status:SetText(p and 'Einladung erhalten' or 'Bereit für eine neue Runde'); headline:SetText(p and ('Einladung von '..short(p.host)) or 'Erstelle deine Runde'); hint:SetText(p and ('Einsatz pro Spieler: '..A.money(p.stake)..' • Auszahlung manuell') or 'Wähle einen Einsatz oder spiele kostenlos.'); if p then buttons.accept:Show(); buttons.decline:Show() else gold:Show(); silver:Show(); gl:Show(); sl:Show(); buttons.free:Show(); buttons.create:Show() end; return end
 if lastId~=g.id then number:SetText(''); lastId=g.id end
 local names={}; for n in pairs(g.players) do names[#names+1]=n end; table.sort(names,function(a,b) if a==b then return false elseif a==g.host then return true elseif b==g.host then return false else return a<b end end)
 count:SetText(#names..' / 10'); pot:SetText(g.stake==0 and 'Kostenlos' or A.money(g.stake*#names)); buttons.cancel:Show(); buttons.cancel.label:SetText(phase=='done' and 'Runde schließen' or 'Runde verlassen')
 for i,n in ipairs(names) do local r=rows[i]; if r then local pl=g.players[n]; local ready=pl.ready or (n==A.me() and g.choice); local win=n==g.winner; r.n:SetText(short(n)..(n==A.me() and ' (Du)' or '')); local st=win and 'Sieger' or phase=='pick' and (ready and 'Bereit' or 'Wählt') or n==g.host and 'Gastgeber' or 'Dabei'; r.s:SetText(st); r.s:SetTextColor(ready and .55 or 1,ready and .9 or .77,.40); r.bg:SetColorTexture(win and .38 or .14,win and .25 or .11,.08,1); r.p:Show() end end
 status:SetText(({joining='Einladung angenommen',lobby='Lobby geöffnet',pick='Geheime Auswahl',roll='Würfelrunde',tie='Stichrunde',done='Runde beendet',finishing='Auswertung'})[phase] or phase)
 if phase=='lobby' then headline:SetText('Versammle deine Mitspieler'); hint:SetText('Einsatz pro Spieler: '..A.money(g.stake)..' • Mindestens 2 Spieler'); if g.host==A.me() then buttons.invite:Show(); buttons.start:Show(); if #names<2 then buttons.start:Disable() end end
 elseif phase=='joining' then headline:SetText('Du bist fast dabei!'); hint:SetText('Warte auf die Bestätigung des Gastgebers.')
 elseif phase=='pick' then headline:SetText('Was ist deine Glückszahl?'); if not g.choice then number:Show(); buttons.pick:Show(); hint:SetText('Wähle geheim eine ganze Zahl von 1 bis 100.') else result:SetText(tostring(g.choice)); hint:SetText('Deine Zahl steht fest. Warte auf die anderen.') end
 elseif phase=='roll' then headline:SetText('Jetzt entscheidet das Glück!'); hint:SetText('Deine Zahl: '..tostring(g.choice or '?')..' • Kleinster Abstand gewinnt'); if not g.rolled then buttons.roll:Show() else result:SetText(g.localRoll and tostring(g.localRoll) or 'Würfelt …') end
 elseif phase=='tie' then headline:SetText('Gleichstand!'); hint:SetText('In der Stichrunde gewinnt die höchste Zahl.'); if g.tied and g.tied[A.me()] and not g.rolled then buttons.tie:Show() else result:SetText(g.localRoll and tostring(g.localRoll) or 'Warte auf die Stichrunde') end
 elseif phase=='done' then headline:SetText(g.winner==A.me() and 'Du hast gewonnen!' or 'Wir haben einen Gewinner!'); result:SetText(short(g.winner)); hint:SetText(g.stake==0 and 'Danke fürs Mitspielen!' or 'Auszahlung: '..A.money(g.stake*#names)..' • Bitte manuell handeln.')
 else headline:SetText('Ergebnis wird berechnet …') end
end
SLASH_CAMPFIREDICE1='/cdice'; SlashCmdList.CAMPFIREDICE=function() if f:IsShown() then f:Hide() else A.render(); f:Show() end end
f:Hide()
-- A visible whisper is only sent after an explicit click.
local offers={}
StaticPopupDialogs['CAMPFIREDICE_WHISPER']={
 text='Keine Addon-Antwort von %s. Eine normale Flüsternachricht senden?',
 button1='Flüstern',button2='Nein',timeout=30,whileDead=true,hideOnEscape=true,
 OnAccept=function(self,data) if data then A.confirmWhisper(data.target,data.id) end end,
 OnHide=function(self) if self.data then offers[self.data.target]=nil; A.whisperOffers[self.data.target]=nil end end,
}
function A.offerWhisper(target,id)
 if next(offers) then A.say('Keine Addon-Antwort von '..target..'. Bitte später erneut einladen.'); return end
 local data={target=target,id=id}; local popup=StaticPopup_Show('CAMPFIREDICE_WHISPER',target,nil,data)
 if popup then offers[target]=data end
end
function A.dismissWhisper(target,id)
 if offers[target] and offers[target].id==id then StaticPopup_Hide('CAMPFIREDICE_WHISPER'); offers[target]=nil end
end
