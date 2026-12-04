# Campfire Dice

Social dice game for WoW Forever (Interface 16001). German and English UI, version 2.0.0-rc.16.

## Installation
Copy the CampfireDice folder into Interface/AddOns, enable the addon, then enter `/camproll` or click the Campfire Dice icon on the minimap. `/cdice` also works. Every participant needs the addon. Select a nearby player and click Ziel einladen. Enter gold and silver separately (0–99 silver). When 2–10 players are in the lobby and everyone is ready, the round starts once all open invites are answered or expire. Choose a number 1–100, then roll. Closest absolute difference wins; ties use highest roll in repeated tie rounds.

## Limitations
RC13 has passed simulated multiplayer and UI checks. Live WoW Forever verification is pending. The host trusts participant addon messages; modified clients can cheat. Choices are hidden in the UI until submitted, not cryptographically committed. Rolls are parsed from local system messages; localized format and addon whispers must be tested on Forever. No automatic discovery, escrow, gold transfers, or enforcement. The displayed pot includes the winner's own stake; other players owe their own stake to the winner if no escrow was used. Only use virtual currency where server rules permit; never use real money. Missing responses time out and end the round without a payout. The minimap icon and local roll animation require live verification.

## GitHub
Create an empty repository named CampfireDice, then run:

```sh
git init
git add .
git commit -m "Initial Campfire Dice prototype"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/CampfireDice.git
git push -u origin main
```

GPL-3.0-only. See LICENSE.

## 2.0.0-rc.1

Pre-release: free play (0 G / 0 S), invitation expiry, session watchdog, duplicate-result safeguards, roster message size checks and mocked smoke tests. See TESTING.md for release blockers. The pot is theoretical, not verified funds. No automatic transfers. Protocol prefix changed; all participants must update.

## Release candidate status
See TESTING.md for executed tests and known limitations. Use free play for initial testing. This version uses a new communication prefix and is incompatible with earlier versions.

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
