local _, A=...
local f=CreateFrame('Frame','CampfireDiceFrame',UIParent,'BackdropTemplate'); A.frame=f
f:SetSize(430,420); f:SetPoint('CENTER'); f:SetFrameStrata('DIALOG'); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag('LeftButton'); f:SetScript('OnDragStart',f.StartMoving); f:SetScript('OnDragStop',f.StopMovingOrSizing)
f:SetBackdrop({bgFile='Interface/Tooltips/UI-Tooltip-Background',edgeFile='Interface/Tooltips/UI-Tooltip-Border',edgeSize=16,insets={left=4,right=4,top=4,bottom=4}}); f:SetBackdropColor(.09,.055,.035,.97); f:SetBackdropBorderColor(.75,.45,.18,1)
local function label(y,size) local t=f:CreateFontString(nil,'OVERLAY',size or 'GameFontNormal'); t:SetPoint('TOP',0,y); t:SetWidth(390); return t end
local title=label(-18,'GameFontNormalLarge'); title:SetText('Campfire Dice'); local status=label(-48); local pot=label(-80,'GameFontHighlightLarge'); local players=label(-112,'GameFontHighlight'); local hint=label(-225,'GameFontHighlightSmall')
local close=CreateFrame('Button',nil,f,'UIPanelCloseButton'); close:SetPoint('TOPRIGHT')
local function edit(x,y,w,default) local e=CreateFrame('EditBox',nil,f,'InputBoxTemplate'); e:SetSize(w,26); e:SetPoint('TOPLEFT',x,y); e:SetAutoFocus(false); e:SetNumeric(true); e:SetMaxLetters(6); e:SetText(default); return e end
local gold=edit(45,-260,85,'0'); local silver=edit(170,-260,85,'50'); local number=edit(170,-260,85,'50')
local gl=label(-242); gl:SetText('Gold                 Silber'); gl:ClearAllPoints(); gl:SetPoint('TOPLEFT',25,-242); gl:SetWidth(260)
local buttons={}
local function button(key,text,x,y,fn) local b=CreateFrame('Button',nil,f,'UIPanelButtonTemplate'); b:SetSize(180,28); b:SetPoint('TOPLEFT',x,y); b:SetText(text); b:SetScript('OnClick',fn); buttons[key]=b end
button('create','Runde erstellen',25,-300,function() A.create(gold:GetText(),silver:GetText()) end)
button('invite','Ziel einladen',25,-300,A.invite); button('start','Runde starten',220,-300,A.start)
button('accept','Annehmen',25,-300,A.accept); button('decline','Ablehnen',220,-300,function() A.pending=nil; A.refresh() end)
button('pick','Zahl bestätigen',25,-300,function() A.pick(number:GetText()) end); button('roll','Würfeln (1–100)',25,-300,A.roll); button('tie','Stichrunde würfeln',25,-300,A.tieRoll)
button('cancel','Runde verlassen / beenden',25,-350,A.cancel)
button('history','Verlauf im Chat',220,-350,function() for i,v in ipairs((CampfireDiceDB or {}).history or {}) do if i>10 then break end; A.say(v.winner..' – '..A.money(v.pot)) end end)
function A.render()
 for _,b in pairs(buttons) do b:Hide() end; gold:Hide(); silver:Hide(); number:Hide(); gl:Hide(); buttons.history:Show(); players:SetText(''); pot:SetText(''); hint:SetText('')
 local g=A.game; local p=A.pending
 if not g then if p then status:SetText('Einladung von '..p.host); pot:SetText(A.money(p.stake)..' pro Spieler'); buttons.accept:Show(); buttons.decline:Show() else status:SetText('Eine Runde am Lagerfeuer'); gold:Show(); silver:Show(); gl:Show(); buttons.create:Show(); hint:SetText('Einsätze werden manuell gehandelt.') end; return end
 local names={}; for n in pairs(g.players) do names[#names+1]=n end; table.sort(names); players:SetText(table.concat(names,'  •  ')); pot:SetText(A.money(g.stake*#names)..' Pot | '..A.money(g.stake)..' Einsatz'); buttons.cancel:Show()
 local phases={joining='Warte auf Bestätigung',lobby='Teilnehmer sammeln',pick='Geheime Zahl wählen',roll='Würfelrunde',tie='Stichrunde',done='Runde beendet'}; status:SetText(phases[g.phase] or g.phase)
 if g.phase=='lobby' and g.host==A.me() then buttons.invite:Show(); buttons.start:Show(); hint:SetText('Nahen Spieler anvisieren und einladen.')
 elseif g.phase=='pick' then if not g.choice then number:Show(); buttons.pick:Show() else hint:SetText('Deine Zahl: '..g.choice..' – warte auf die anderen.') end
 elseif g.phase=='roll' then if not g.rolled then buttons.roll:Show() else hint:SetText('Warte auf Ergebnisse.') end
 elseif g.phase=='tie' then if g.tied[A.me()] and not g.rolled then buttons.tie:Show() end
 elseif g.phase=='done' then hint:SetText('Gewinner: '..(g.winner or '?')..'\nGold und Silber bitte manuell handeln.') end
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
