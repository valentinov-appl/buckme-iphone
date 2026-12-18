# BuckMe on iPhone from Windows (no Mac needed)

The trick: a free cloud Mac builds the app, then your Windows PC signs it
with your own Apple ID and puts it on your iPhone.

```
GitHub cloud Mac  ->  BuckMe.ipa (unsigned)  ->  AltServer on Windows signs it  ->  your iPhone
```

With a free Apple ID, Apple makes sideloaded apps expire after **7 days**
(and allows 3 at a time). AltStore refreshes BuckMe before it expires as
long as your PC is on the same Wi-Fi with AltServer running. No paid
Apple Developer account needed.

Never send your Apple ID password to Muse or anyone else — you only type
it into AltServer on your own PC.

---

## Part 1 — Build the IPA on GitHub (free cloud Mac)

1. Make a free account at github.com if you don't have one.
2. Create a new repository, e.g. `buckme-iphone`.
   - Public repos get free macOS build minutes. Private repos also work
     but burn through free minutes faster (macOS runners cost extra).
     This project has no secrets in it, so public is fine.
3. Put this whole folder's contents into the repo. Easiest on Windows:
   install **GitHub Desktop**, clone your new repo, copy everything from
   this folder into the cloned folder — including the hidden `.github`
   folder (that's the cloud-build recipe) — then Commit and Push.
4. On github.com open your repo → **Actions** tab. If GitHub asks,
   enable workflows. Open **Build BuckMe IPA** → **Run workflow**.
5. Wait a few minutes. When the run is green, open it and download the
   **BuckMe-ipa** artifact at the bottom. Unzip it — inside is
   `BuckMe.ipa`.

If the build goes red, send big bro a screenshot of the failed step and
we'll fix the code.

## Part 2 — Install AltStore from Windows (one time)

1. Install **iTunes** and **iCloud** downloaded directly from Apple
   (apple.com), *not* the Microsoft Store versions — AltServer needs
   Apple's versions.
2. Download **AltServer for Windows** from altstore.io, unzip, run
   `Setup.exe`, then launch AltServer (run as administrator if it
   complains). It lives in the system tray near the clock.
3. On your iPhone: **Settings → Privacy & Security → Developer Mode** →
   turn it on and restart when asked (required on iOS 16+).
4. Plug the iPhone into the PC with a USB cable, unlock it, tap **Trust**.
5. Open iTunes, select your iPhone, and enable
   **Sync with this iPhone over Wi-Fi**. Apply.
6. Click the AltServer tray icon → **Install AltStore** → choose your
   iPhone → enter your Apple ID. (AltStore sends it only to Apple.)
7. On the iPhone: **Settings → General → VPN & Device Management** →
   trust your Apple ID profile. Open AltStore once to check it launches.

## Part 3 — Install BuckMe

Option A (through AltStore, refreshes automatically):
1. Get `BuckMe.ipa` onto the iPhone (AirDrop isn't a thing from Windows —
   use iCloud Drive, email it to yourself, or save it via the Files app).
2. Open **AltStore → My Apps → +** and pick `BuckMe.ipa`.
3. Keep the PC awake, AltServer running, and both on the same Wi-Fi
   while it signs and installs.

Option B (direct from the PC):
- Hold **Shift** and click the AltServer tray icon → **Sideload .ipa…**
  → pick `BuckMe.ipa` on the PC. (Apps installed this way may need a
  manual refresh instead of AltStore's automatic one.)

## Keeping it alive

- Open AltStore once a week near your PC and tap **Refresh All**, or
  leave AltServer running and let it refresh over Wi-Fi.
- If BuckMe stops opening, the 7 days ran out — refresh it in AltStore
  and it comes back with your balances intact.
- Want a weekly nudge? Ask big bro to remind you.

## The zero-effort alternative

If this ever feels like too much hassle, ask big bro for the Muse Space
version — same BuckMe, runs from your home screen, no signing, no expiry.
It just isn't a native iPhone app.
