# Campfire Dice

Social dice game for WoW Forever (Interface 16001). German prototype UI, version 2.0.0-rc.5.

## Installation
Copy the CampfireDice folder into Interface/AddOns, enable the addon, then enter `/cdice`. Every participant needs the addon. Select a nearby player and click Ziel einladen. Enter gold and silver separately (0–99 silver). Start with 2–10 players. Choose a number 1–100, then roll. Closest absolute difference wins; ties use highest roll in repeated tie rounds.

## Limitations
This is an untested client prototype, not a verified production release. The host trusts participant addon messages; modified clients can cheat. Choices are hidden in the UI until submitted, not cryptographically committed. Rolls are parsed from local system messages; localized format and addon whispers must be tested on Forever. No automatic discovery, escrow, gold transfers, or enforcement. The displayed pot includes the winner's own stake; other players owe their own stake to the winner if no escrow was used. Only use virtual currency where server rules permit; never use real money. Disconnects or missing results require ending and restarting the round. German UI only; no minimap icon or animations yet.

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

## 2.0.0-rc.5 — The Dice Experience
Four-stage navigation, modern warm panels, free-play defaults, contextual actions, host-first roster, winner highlight and leave confirmation. Core protocol unchanged. Client UI validation pending.
