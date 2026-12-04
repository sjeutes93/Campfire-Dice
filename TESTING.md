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

## RC6
Syntax and existing smoke, network and invitation tests executed with texlua/texluac. Added stats and rematch assertions. Minimap, audio, animation and legacy texture fallback require live client testing. Rematch creates a fresh lobby with the same stake; participants must be invited again. Protocol unchanged.

RC7: network simulation verifies result delivery and rematch acceptance. Manually verify result layout with ten players, long names, saved window position after reload, and rematch from a completed game. Local checks use texlua (LuaTeX), not a WoW client or Lua 5.1.

RC8: verify header scaling, saved scale, status messages, and legacy API behavior in the actual client. Existing core/network/invitation suites and LuaTeX syntax checks pass; UI rendering is not exercised by these suites.

## RC11

Local LuaTeX syntax checks and the smoke, network, invitation and locale suites pass. The network simulation includes a late invitation acceptance with a mixed gold/silver stake. Check the actual client with at least two players, including both interface languages, the result text in a paid round, and the optional whisper. Live client verification remains open.

## RC12

- With three RC12 clients, create a round with a gold and silver stake. Verify that every joined client sees the same stake and readiness per player.
- Confirm that a ready host and guest stay in the lobby with a third invitation outstanding. Accept on the third client and confirm that the lobby waits for that player's Ready click, then opens number selection on all three clients.
- Repeat with a declined or expired third invitation. Check that the two ready players advance without host action. Repeat with a guest leaving before the start and check that their row disappears.

## RC13

Automated checks cover invitation countdowns and withdrawal, confirmed progress, phase timeouts, three-player rematch, payout and stale tie-break rolls. The UI suite uses mocked frames and verifies the visible text and the host-only withdrawal control.

### Live WoW Forever acceptance test

1. Install RC13 on three clients, enable Lua error reporting, and open `/cdice`. Start with free play. Invite a third player while the first two are marked ready. Check the names and countdown on both joined clients.
2. Withdraw that invitation and check that both players advance. Repeat with the third player accepting, then wait for their Ready confirmation.
3. Pick one number at a time and roll one at a time. Check that the other clients see the status change while the number and roll value stay private until scoring. If a tie occurs, verify a tie-breaker and repeat if needed.
4. Use Rematch on the host's results screen. Verify that everyone still on the results screen returns to the lobby with readiness reset and the same stake.
5. During number selection or rolling, leave on one client. Confirm that the others see who left. Repeat by interrupting one client's connection and letting the phase time out. Confirm that history and payouts are recorded only for completed rounds.
6. If currency wagers are permitted, use 2 G 75 S per player with three clients. Check that the winner sees 5 G 50 S due and each of the other two players sees 2 G 75 S due.

Live execution requires three connected Forever clients. The automated test environment does not provide them.

## RC14

Automated UI checks cover progress by phase, invitation and round countdowns, and payout emphasis. Check type and panel spacing in WoW Forever in both languages and at minimum, default and maximum window scale. In a full lobby, check all ten player or invitation cards and the full-name tooltip.

## RC16

The invitation suite verifies targeted recommendations without an open lobby, recipient validation, the shared cooldown, and the existing invitation fallback. In WoW Forever, copy the link, then confirm a whisper to a selected player. Verify that a player who already has Campfire Dice can join via a normal lobby invitation.

## RC17

The network test covers opt-in discovery, rejection of unsolicited responses, expiry, an invite range recheck and the existing lobby join flow. Verify supported unit tokens and whisper delivery in a live WoW Forever session with two RC17 clients before relying on nearby discovery.

## RC18

The network tests also cover opt-out invalidation, re-entry into range, short remaining availability and compatibility with RC17 discovery replies. Live client verification still requires two players on WoW Forever.

## RC19

Verify the trade button with two clients in WoW Forever. Test a winner in range, out of range, and with an unrelated player targeted. Confirm the trade opens with the correct winner and that the player enters and confirms the stake manually.
