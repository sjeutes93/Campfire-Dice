# Test report — 2.0.0-rc.1
Executed locally using Lua 5.4: smoke.lua (23 assertions), network.lua (9 assertions). Network test uses two isolated Lua environments and a simulated whisper queue, not actual WoW clients. CI additionally targets Lua 5.1; CI has not run yet.

## Required live checks
- Load with interface 16001, enable scriptErrors, open /cdice.
- Two players with identical addon version: invite, accept, choose, roll, tie, cancel.
- Verify localized system roll messages, realm names, whisper delivery, distance check and UI layout.
- Test disconnect/reload, delayed messages, ten players and long names.
- Confirm server rules before using currency; start with free play.

## Known limitations
Host-authoritative results and self-reported rolls are not cheat-proof. No cryptographic commitment, independent verification, public lobby, minimap or new premium UI yet. Long rosters may be rejected by the message length limit. Manual currency settlement only. No live client testing performed. Not a stable release.

## RC2
Executed smoke (23 assertions), network (9 assertions), and invitation tests (9 assertions) using texlua (Lua 5.3 family). Invitation tests mock acknowledgement, timeout, explicit consent, late acknowledgement, cooldown and cancellation. Popup rendering and actual whisper delivery remain untested in WoW.

## RC3
Locally executed syntax checks for Core.lua, UI.lua and all three test scripts using texluac; all passed. Executed smoke (23 assertions), network (9 assertions) and extended invitation tests using texlua; all passed. Added checks for the exact CurseForge URL, removal of future-availability wording, free play and maximum stake, and a 255-byte message limit. No live WoW testing or public listing verification performed. Communication prefix unchanged from RC2.

## RC4
Syntax checks and all three existing test scripts passed using texluac/texlua. New UI has not been rendered in WoW; no live tests.
