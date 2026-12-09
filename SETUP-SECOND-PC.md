# Working from a second computer (Rudy's desktop)

Written 5 Dec 2026. Claude can work from the desktop exactly as from the laptop once these are in place.
**Rule: work on ONE computer at a time.** At the end of a session Claude pushes; at the start of the next session on the
other computer Claude pulls first. Two computers changing the game at once would clash.

## 1. What Rudy installs on the desktop (each is free; Rudy downloads them himself)

| # | What | From | Why |
|---|---|---|---|
| 1 | Claude desktop app, signed in | already done | where Claude works |
| 2 | **Git for Windows** | git-scm.com | gets the game from GitHub; includes Git Bash, which Claude uses |
| 3 | **Godot 4.7.2** (the "console" Windows build) | godotengine.org, download archive, 4.7.2 stable | runs and builds the game. Unzip it to the Desktop so the file is `Desktop\Godot_v4.7.2-stable_win64_console.exe` (same place as on the laptop) |
| 4 | **Godot export templates 4.7.2** | NOTHING to do: they are in the "For the desktop PC" folder and Claude puts them in place | needed to make the phone build (APK) |
| 5 | **Java JDK 17** | NOTHING to do: it is in the "For the desktop PC" folder too | the Android build needs it |
| 6 | **Android SDK** | NOTHING to do since 8 Dec: platform-tools, build-tools, platforms, cmdline-tools and licenses are in the "For the desktop PC" folder (Claude puts them in `AppData\Local\Android\Sdk`) | makes the APK and installs it on the phone (adb) |
| 7 | **Samsung USB driver** (only if the phone is not seen) | Samsung's developer site | lets the PC talk to the phone |
| 8 | **Google Chrome + the Claude in Chrome extension**, signed in to Muse | chrome.google.com / the extension store | so Claude can talk to Luna |

Then, on the phone, allow USB debugging for the desktop too (the phone asks once when it is plugged in).

## 2. What Claude sets up (once the installs are done; Rudy just says "set up the desktop")

1. Gets the game: `git clone https://github.com/Majiiboo/Skyward-Defender.git` into `Desktop\skybound-source`
   (Rudy signs in to GitHub himself when Git asks; Claude never types his password).
2. Points Godot at Java and the Android SDK (Editor Settings > Export > Android), and unpacks the Android build
   template (`android/build`, as on the laptop).
3. Copies over, from the laptop (by USB stick, OneDrive or a shared folder; these are NOT on GitHub):
   - **the debug key** `AppData\Roaming\Godot\keystores\debug.keystore`. IMPORTANT: if the desktop signs builds with
     a different key, the phone refuses to install them over the old game, and the only way round would be to
     uninstall the game, which deletes the save on the phone. Same key = builds from either computer install fine.
   - **Claude's memory folder** `C:\Users\rudyd\.claude\projects\C--Users-rudyd-Desktop-skybound-source\memory\`
     (what Claude remembers about Rudy's decisions, Luna's methods and the team). On the desktop it goes to
     `C:\Users\The Daghers\.claude\projects\<the game folder's name>\memory\` (Claude checks the exact folder name
     the app makes there once it has opened the game folder; probably `C--Users-The-Daghers-Desktop-skybound-source`).
4. Runs the quick check (smoke) and one test build to prove everything works, then installs it on the phone.

## 3. Things to know

- **The desktop's Windows user is "The Daghers"** (the laptop's is "rudyd"). The name has a space, so Claude quotes
  every path. CLAUDE.md uses "$HOME/..." so the same steps work on both. Keep the game in `Desktop\skybound-source`
  on both, and Godot unzipped on the Desktop on both.
- **Luna** lives in Rudy's Muse account, so she is the same Luna on any computer; her briefs are on GitHub
  (the luna-refs branch).
- **Nothing is lost if one computer is off**, as long as Claude pushed at the end of the last session there.
- The laptop keeps working exactly as now.

## 4. Shared memory through OneDrive (set up 5 Dec 2026)

Claude's memory now lives in OneDrive: `OneDrive\Claude memory\Starhold`. On the laptop, Claude's memory folder is a
link (a Windows "junction") to it, so whatever Claude remembers on one computer is there on the other.
On the desktop (signed in to the SAME OneDrive account), Claude makes the same link once:
- wait until `C:\Users\The Daghers\OneDrive\Claude memory\Starhold` has synced (about 49 files),
- then link the desktop's project memory folder (under `C:\Users\The Daghers\.claude\projects\...\memory`) to it,
  instead of copying the memory folder from "For the desktop PC".
After switching computers, give OneDrive a minute to sync before starting.
