# Privacy policy: the text, and how to put it online

Checked against Google's own help pages on 25 November 2026.

Two files belong together:
- **PRIVACY-POLICY.md** (this file): the policy as text, and the instructions.
- **privacy-policy.html**: the same policy as one web page, ready to put online. This is the file Google needs a link to.

## Before you publish it: fill in three things

Both files contain the same three placeholders. Replace each one everywhere it appears.

| Placeholder | Replace it with | Times in the web page |
|---|---|---|
| [YOUR DEVELOPER NAME AS SHOWN ON GOOGLE PLAY] | The developer name you chose for your Play Console account, written exactly the same way | 1 |
| [YOUR SUPPORT EMAIL] | The support address from CHECKLIST.md step 1 | 2 (the link and its text) |
| [DATE] | The day you put the page online, for example 1 December 2026 | 1 |

How, in the HTML file: right-click **privacy-policy.html**, choose **Open with > Notepad**, press **Ctrl+H**, paste the placeholder with its square brackets into "Find", type the real text into "Replace with", press **Replace all**. Do that three times, then save. Then double-click the file to look at it in your browser. No square brackets may be left.

Why the developer name matters: Google's User Data policy says the developer named on the store page must appear in the privacy policy, or the app must be named in it. This policy does both.
Source: https://support.google.com/googleplay/android-developer/answer/10144311

---

## The policy (same words as the web page)

> # Privacy Policy for Skybound Defender
>
> Effective date: [DATE]
>
> This privacy policy is for the mobile game **Skybound Defender** (Android package name com.skybound.defender), published on Google Play by **[YOUR DEVELOPER NAME AS SHOWN ON GOOGLE PLAY]** ("we", "us").
>
> ## The short version
>
> - The game collects no personal data.
> - There is no account and no sign-in.
> - There are no ads, and no analytics or tracking tools in the game.
> - The game does not use the internet. It does not ask for the internet permission, so it cannot send anything from your device.
> - Your progress is saved only on your own device.
>
> ## What the game stores on your device
>
> The game keeps one save file in its own private storage area on your device. It holds your game progress and your settings: for example the stages you have cleared, your heroes and their levels, your coins and crystals, and your sound and vibration settings.
>
> This file stays on your device. We cannot see it. The game never sends it anywhere, and Android's cloud backup is switched off for it.
>
> ## Data we collect and data we share
>
> We collect none. We share none. There is nothing in the game that could send data to us or to anyone else.
>
> ## How long data is kept, and how to delete it
>
> The save file stays on your device until you remove it. To delete it for good, uninstall the game, or clear the game's storage in your phone's settings. Nothing is stored anywhere else, so there is nothing for us to keep or to delete.
>
> ## The one permission the game asks for
>
> The game asks for one Android permission: vibration. It is used for a short buzz when your hero or your base is hit. No data is involved. You can turn it off in the game under Settings, Vibration.
>
> ## Purchases
>
> This version of the game has no real-money purchases. Coins and crystals are in-game items that you earn by playing.
>
> ## Google Play
>
> You get the game from Google Play. Google handles downloads, updates, ratings and reviews under its own privacy policy: https://policies.google.com/privacy
>
> Google may show us combined statistics about the game, such as how many times it was installed, and crash reports from people who chose to share diagnostic data with app developers. That information comes from Google, not from the game, and it does not tell us who you are.
>
> ## If you contact us
>
> If you email us, we receive your email address and whatever you write. We use it only to answer you. We do not add it to any list and we do not share it. Ask us to delete your emails and we will.
>
> ## Children
>
> The game is not directed at children under 13. It does not knowingly collect personal information from children, or from anyone else: it collects none.
>
> ## Security
>
> The game sends nothing off your device, so no data travels over a network and none is held by us. The save file sits in the game's private storage, which Android keeps apart from other apps.
>
> ## Your rights
>
> Depending on where you live, you may have the right to see, correct or delete personal data that someone holds about you. We hold none from the game. If you have emailed us, write to the address below and we will show you, correct or delete what we have.
>
> ## Changes to this policy
>
> If a later version of the game adds purchases, ads, accounts or any online feature, we will update this policy before that version is released and change the effective date at the top. The current version is always on this page.
>
> ## Contact
>
> Questions about this policy or about your privacy: [YOUR SUPPORT EMAIL]

---

## Is every sentence true? What it rests on

I checked each claim against the project at build dev369. If the builder changes one of these things, the policy must change with it.

| The policy says | It is true because |
|---|---|
| No internet | The export settings switch the internet permission off, and no script in the game makes a network call. |
| One permission, vibration | The export settings switch on VIBRATE and nothing else. |
| The save stays on the device | The game writes one file, `user://skybound_save.json`, in its private app storage. |
| Android's cloud backup is off | The export setting "User Data Backup > Allow" is off. **If the builder turns it on, delete that half sentence.** |
| Deleted on uninstall | "Retain data on uninstall" is off. |
| No ads, no analytics, no account | There is no ad, analytics or sign-in code in the project. |
| No real-money purchases | The game has no billing code. Crystal packs with money prices are drawn on the Store page as "coming later" tiles and cannot be bought. See "What the builder needs" in CHECKLIST.md: those tiles should come out of the store build. |
| Vibration can be turned off | Settings has a Vibration switch. |

One honest footnote: on some phones, when the owner moves everything to a new phone with a cable or phone-to-phone transfer, Android may carry app data across. That is the owner copying their own data between their own devices. The policy's words still hold.

---

## Where to put it online for free

Google's rules for the address:
- A normal web page that anyone can open without logging in, from any country.
- Not a PDF. Not a file people could edit, so not a shared Google Doc.
- It must be about this app, and be clearly titled "Privacy Policy".

Sources: https://support.google.com/googleplay/android-developer/answer/10144311 and https://support.google.com/googleplay/android-developer/answer/9859455

### Option A: GitHub Pages (you already have a GitHub account)

Make a **new, small, public** repository that holds only this page. Do not switch Pages on for the game's own repository: on a free GitHub account Pages only works for public repositories, and the whole game folder has no business being a website.

Good to know first: the address will contain your GitHub user name, and the page is public. That is what Google wants. If you do not want your GitHub name next to the game, use Option B.

1. Fill in the three placeholders in **privacy-policy.html** (see the top of this file).
2. Make a copy of the file and name the copy **index.html**.
3. Sign in at github.com. Click the **+** at the top right, then **New repository**.
4. Repository name: for example `skybound-defender-privacy`. Choose **Public**. Switch **Add a README file** on. Click **Create repository**.
5. On the repository page click **Add file > Upload files**. Drag **index.html** into the page. Click **Commit changes**.
6. Click **Settings** (top of the repository page), then **Pages** in the left column.
7. Under "Build and deployment", set Source to **Deploy from a branch**, choose the branch **main** and the folder **/ (root)**, and click **Save**.
8. Wait. GitHub says it can take up to 10 minutes.
9. Your address is: `https://[YOUR GITHUB NAME].github.io/skybound-defender-privacy/`
10. Test it: open the address on your phone in a private (incognito) tab. You must see the policy without logging in, with no square brackets left.

This address is your **[YOUR PRIVACY POLICY URL]**. Write it down: you paste it into Play Console (CHECKLIST.md step 9.1).

To change the page later: open **index.html** in the repository, click the pencil, edit, **Commit changes**. The address stays the same.

Sources: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site and https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site
(Steps 3, 4, 6, 7 and 8 follow those two GitHub pages as read on 25 November 2026. The upload buttons in step 5 are from my own knowledge of GitHub and were not on those pages. If a label is different on your screen, the links show the current one.)

### Option B: Google Sites

Free with any Google account, and no GitHub name in the address. Go to sites.google.com, start a blank site, give the page the title "Privacy Policy for Skybound Defender", paste the policy text from this file (without the `>` marks), click **Publish** and choose a web address. Then test it in a private tab as in step 10 above.
I did not check these steps against a Google page today. The tool is simple enough to follow on screen.

### Not good enough
- A PDF, a Google Doc link, a Dropbox or Drive link.
- A page that needs a login.
- A page that only opens in some countries.

---

## It must also be inside the game

Google's User Data policy asks for the privacy policy in two places: the link in Play Console, **and** a link or the text inside the app itself. The game has neither today.

This is a job for the builder, and it is on the list in CHECKLIST.md ("What the builder needs"): a "Privacy policy" line in Settings > About, either showing this text or opening the web address. Opening a web address in the phone's browser does not need the internet permission.

Source: https://support.google.com/googleplay/android-developer/answer/10144311

---

## When you must change the policy

Change the page, and the effective date, **before** you release a version that does any of these:
- sells anything for real money
- shows ads
- adds an account, a cloud save, a leaderboard, friends or chat
- uses the internet for anything
- adds analytics or crash-reporting tools
- asks for another permission

Then also redo DATA-SAFETY.md, and look at CONTENT-RATING.md again.
