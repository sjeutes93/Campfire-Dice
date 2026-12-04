# Campfire Dice

**Waiting for buffs at the campfire? Invite the players around you, put a little gold or silver on the line, and see who leaves with a heavier coin pouch.**

Campfire Dice is a multiplayer dice addon for **2–10 players in WoW Forever** (Interface 16001). Start a round while the group is getting ready, play for a few silver between runs, or try a free round to see who has the best luck at the fire. The interface is available in English and German.

**Current version:** 2.0.0-rc.19 · [CurseForge project](https://www.curseforge.com/wow/addons/campfiredice)

## Install and open

1. Extract the `CampfireDice` folder into `Interface/AddOns` and enable the addon on the character selection screen. Every player needs the addon.
2. In game, type **`/camproll`** or click the **Campfire Dice icon on the minimap** to open or close the window. The previous command, `/cdice`, still works.

## Play a round

1. Create a lobby for 2–10 players. Set gold and silver separately, or enter zero in both fields for free play.
2. Target a nearby player and click **Invite target**. The round starts when everyone in the lobby is ready and outstanding invites have been accepted, declined, withdrawn or have expired.
3. Secretly pick a number from **1 to 100**, then roll. The player whose roll lands closest to their own pick wins. Tied players roll again, with the highest tie-break roll winning.
4. Check the result for your payout or amount due. Players settle stakes manually through in-game trade. The host can start a rematch with the same stake.

### What does “closest” mean?

You pick **42** and roll **45**, so your roll is three away. Your friend picks **80** and rolls **76**, four away. **You win the round**, and the host can start a rematch with the same stake.

## Find available players

Open **Find players** and choose **Available for 5 min** to appear in other players' searches while you're outside a round. Use **Scan** to see opted-in players within interaction range that the game client exposes through targets, mouseover, group units or nameplates. If someone does not appear, target or hover over them and try again. Create a lobby to invite players from the results.

## Share the addon

Open **Share addon** to copy the CurseForge link or whisper it to your selected player after confirming. If a game invitation gets no addon response, you can send the download link and the round's stake in a confirmed whisper. Invite the player again after they install the addon. Both whisper paths use a five-minute cooldown per recipient.

## Compatibility and testing

RC19 can play with RC13–RC18. Nearby discovery requires RC17 or later on both clients. See [TESTING.md](TESTING.md) for the automated checks and live WoW Forever test checklist. Round results are reported by participants and coordinated by the host. Use free play if you want to test without a stake.

GPL-3.0-only. See [LICENSE](LICENSE).

## Version history

## 2.0.0-rc.1

Pre-release: free play (0 G / 0 S), invitation expiry, session watchdog, duplicate-result safeguards, roster message size checks and mocked smoke tests. See TESTING.md for release blockers. The pot is theoretical, not verified funds. No automatic transfers. Protocol prefix changed; all participants must update.

## Invitations (RC2)
Target a nearby player and click Ziel einladen. Compatible clients acknowledge and open the invitation window. After five seconds without acknowledgement, the host may explicitly confirm a normal whisper mentioning CurseForge. RC3 includes the CurseForge project URL. Public availability depends on CurseForge approval. Five-minute per-target cooldown within the current login session. All participants must update.

## 2.0.0-rc.3 – CurseForge Integration

Project: https://www.curseforge.com/wow/addons/campfiredice (ID 1849718). Updated confirmed fallback whisper with the direct link and stake or free-play label. The RC2 communication protocol is unchanged.

## RC4
Redesigned German UI with logo, roster tiles, pot, free-play shortcut and winner display. Protocol unchanged. Live UI testing pending.

## 2.0.0-rc.6 — The Dice Experience
Four-stage navigation, modern warm panels, free-play defaults, contextual actions, host-first roster, winner highlight and leave confirmation. Core protocol unchanged. Client UI validation pending.

## RC6 – Roll & Rematch
Local win/loss statistics (starting with RC6), optional result sound, animated waiting number, minimap shortcut and a host-only new-round button retaining the stake. Players must accept fresh invitations. No automatic transfers or verified anti-cheat. The animation never determines the actual roll.

### RC7 – Results & Rematch
- Results show original number, roll and absolute distance for every player on RC7 clients.
- Rematch sends fresh invitations to previous participants; acceptance is required.
- Window position is saved; Enter confirms the secret number.
- SCORE is an additive protocol message; older clients ignore it. Host-reported results are not independently verified.
- Live WoW client testing remains required.

### RC8 – Interface refinement
- Adjustable window scale using the header +/- controls; saved between sessions.
- Larger action buttons and visible status/error messages.
- Legacy addon-message and character-name API fallbacks.
- Ignore additional system rolls after a result has been submitted.
- Live client verification remains pending; no claim of independent anti-cheat protection.

## RC9
- Custom header texture and button borders.
- Roll animation no longer restarts on every refresh.
- Full lobby disables invitation button.
- Roll status labels distinguish waiting and rolled where known.

## RC10 – Premium Experience
- German and English interface and core notices selected by client locale (English fallback).
- Warmer action panel. Existing protocol and saved variables unchanged.
- Invitation promotional whisper remains German. Live client testing pending.

## RC11

- For paid rounds, the result shows the amount each losing player pays to the winner. The pot panel still shows the total including the winner’s stake.
- Invitations accepted after the game starts are rejected immediately when the host receives the response.
- The optional CurseForge whisper uses the sender’s client language. CI now runs the locale checks alongside the other suites.

## RC12

- The lobby shows each joined player's stake and readiness. The host can keep inviting players until the round starts.
- The round opens number selection automatically once at least two players are in the lobby, everyone is ready, and no invitations are pending.
- Everyone in the round needs RC12 because the lobby uses a new addon message prefix.

## RC13

- The lobby shows how many players are ready and lists pending invites with an expiry countdown on every joined client. The host can withdraw an invitation using the close button in its row.
- Rematch takes connected participants with an open results screen back into a fresh lobby with the same stake. Readiness resets. A missing participant's reservation expires in 60 seconds or can be withdrawn by the host.
- The roster shows which players still need to choose or roll, including in a tie-breaker. It keeps submitted values private until scoring.
- When a round ends early, participants see the reason. Missing choices and rolls time out after two minutes per phase.
- Results show the amount the winner receives from the other players and what each loser owes. Payments are made by manual trade.
- All participants need RC13. The addon message protocol has changed.

## RC14

- Redesigned round window with status badges and progress for readiness, number picks, rolls and tie-breakers.
- The round and invitation countdowns remain visible while waiting. Hover over a player card to see the full character name.
- The result panel highlights the personal payout or amount due and keeps each player's number, roll and distance in the roster.
- RC13 and RC14 clients can play together. The addon message protocol remains the RC13 protocol.

## RC15

- Open or close the window with `/camproll` or the campfire icon on the minimap. `/cdice` remains available.
- RC15 uses the same multiplayer protocol as RC13 and RC14.

## RC16

- Open **Share addon** to copy the CurseForge link or whisper it to your selected player after confirming. This works from the main screen and from a round.
- If a game invitation receives no addon response, the host can send the same download instructions with the stake included. Once the other player installs the addon, invite them again.
- Both whisper paths use a five-minute per-player cooldown. RC16 uses the RC13–RC15 multiplayer protocol.

## RC17

- Added **Find players**, opt-in availability for five minutes and direct invitations from search results.
- Nearby discovery uses private addon messages and expires search results after 30 seconds. Regular lobby invitations still work with RC13–RC16.

## RC18

- The nearby finder shows how long your availability remains active and hides players who move out of interaction range.
- RC18 players disappear from RC18 search results when they turn availability off or accept a round. A search result cannot outlive the sender's remaining availability.
- RC17 clients can still be found and invited. Their results expire on the regular 30-second search timer.

## RC19

- The result lists the round's participants with the winner first, plus picks, rolls and distances.
- Players who owe a stake can click **Trade with winner**. The addon checks the winner's full character name and trade range, then requests a regular in-game trade. Enter the stake and confirm it manually.
