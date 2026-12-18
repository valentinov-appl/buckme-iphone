# BuckMe for iPhone

A native SwiftUI BuckMe-style money tracker for iPhone, inspired by the banking app in GTA VI.

Unofficial and fan-made. This is **not** a real bank and does not move real money — it tracks balances on your iPhone so you can play with the BuckMe system in real life.

## What's inside

- **Pocket Cash** — money you're carrying (lost if you're Wasted or Busted, obviously)
- **Checking** — safe BuckMe money, with a limit that rises as you save
- **Family Savings** — locked savings. Like the game, money moved in cannot be withdrawn
- **Buck Yourself** — move checking money into Family Savings
- **Tiers** — Buckin' Broke → BuckeDry → BuckMe Gold → BuckMe Premium, with the game's savings goals, checking limits, and perks
- **The $1,000 rule** — purchases over $1,000 go through BuckMe; smaller ones use cash first
- **Activity** — full transaction history, saved on the phone
- **ATM Finder** — fictional Leonida ATMs for the vibe
- Starts with the $100 BuckMe welcome bonus (plus $250 pocket cash)

## Put it on your iPhone (needs a Mac with Xcode)

1. Unzip this folder.
2. Open `BuckMe.xcodeproj` in Xcode.
3. Click the **BuckMe** project in the left sidebar → **Signing & Capabilities** → check **Automatically manage signing** and pick your Apple ID under **Team**. (Add it first in Xcode → Settings → Accounts if needed. A free Apple ID works.)
4. Plug in your iPhone, select it as the run destination at the top of Xcode, and press **Run** (▶).
5. First time only: on the iPhone go to **Settings → General → VPN & Device Management**, trust your developer profile, then open BuckMe.

Notes:
- With a free Apple ID, the app stops launching after 7 days — just press Run in Xcode again to refresh it. A paid Apple Developer account makes it last a year and enables TestFlight.
- If Xcode complains the bundle ID is taken, change `com.voaides.buckme` to something unique in Signing & Capabilities.

## No Mac? Windows route

See **WINDOWS-INSTALL.md**. Short version: the included GitHub Actions
workflow (`.github/workflows/build-ipa.yml`) builds an unsigned
`BuckMe.ipa` on a free cloud Mac, then AltServer on Windows signs it
with your free Apple ID and installs it on your iPhone. Free-account
apps expire after 7 days, so AltStore refreshes it weekly.

## Tech

- SwiftUI, iOS 16+
- Balances and transactions persist locally with `UserDefaults`
- No accounts, no network, no real banking
