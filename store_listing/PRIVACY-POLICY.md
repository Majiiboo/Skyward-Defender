# Privacy policy: the text, and how to put it online

Rewritten 25 November 2026 for the **launch plan**: ads from Google AdMob, sign-in with the platform game account for cloud save and achievements, purchases later, on both Android and iPhone. Checked against Google's and Apple's own pages that day.

Two files belong together:
- **PRIVACY-POLICY.md** (this file): the policy as text, and the instructions.
- **privacy-policy.html**: the same policy as one web page, ready to put online. This is the file the stores need a link to.

This is a plain-language policy written from the two stores' published requirements. It is not legal advice. If the game starts to earn real money, have a lawyer read it once.

---

## Read this first: what in the policy is not built yet

**Today's build does none of this.** It has no ads, no sign-in, no purchases and no internet access. The policy below describes the game you plan to launch. Every part that depends on something not built yet is listed here, in one place. If a plan changes, this table tells you what to take out or rewrite. In the web page each of these parts sits between two markers that name the tag, for example `<!-- ADS start -->` and `<!-- ADS end -->`. Where only one sentence or a few words are meant, a single marker in front says which.

| Tag | Depends on | Built today? | Where it is in the policy | If the plan changes |
|---|---|---|---|---|
| **TEST** | The test period, before the launch build exists | Applies now | The whole section "Test and early versions" | **Delete this section on the day the public version has ads or sign-in.** Until then it is what keeps the policy true for the offline test build. |
| **ADS** | Ads from Google AdMob | No | Second bullet of "The short version". The sections "Ads" and "Your ad choices". The Google line in "Who receives data". The ads bullet in "How long data is kept, and how to delete it". The first sentence of "Security". The consent sentence in "Your rights". | No ads at all: delete all of these. Another ad company instead of, or besides, AdMob: name it in "Ads" and in "Who receives data" and add a link to its privacy policy. |
| **REWARDED** | Ads are only videos the player chooses to watch | No | In "Ads": the two sentences that start "The ads are videos that you choose" and "The game never makes you watch". In "Your ad choices": the bullet "Rewarded ads are optional". | The day full-screen ads between activities are added: replace those sentences with a true description, for example "The game shows video ads you choose to watch for a reward, and full-screen ads between activities." Remove the bullet. |
| **CONSENT** | A consent screen, and a "Privacy options" button in the game's Settings | No | In "Your ad choices": the bullet "The consent screen". | The builder must really build both. If the button gets another name or place, change the words to match. |
| **SIGNIN** | Sign-in with Google Play Games or Game Center, cloud save, achievements | No | Third bullet of "The short version". The section "Sign-in, cloud save and achievements". The second sentence of "What is stored on your device". The cloud bullets in "How long data is kept, and how to delete it". | No sign-in: delete all of these. If the game ever asks for the friends list, or shows leaderboards, say so in that section. |
| **IOS** | A version for iPhone and iPad | No | Every sentence that names Apple, iPhone, iPad, Game Center, iCloud or "the tracking question". They are in: the opening paragraph, "Your ad choices", "Sign-in, cloud save and achievements", "Who receives data", "How long data is kept, and how to delete it". | No iPhone version: delete those sentences. The path for deleting iCloud data must be checked by the builder once cloud save on iPhone works: I could not confirm it on an Apple page. |
| **IAP** | Real-money purchases | No, planned after launch | Fourth bullet of "The short version". The section "Purchases". | Never selling anything: delete both. Once purchases exist: change "If a version of the game offers purchases" to "The game offers optional purchases". |
| **NOSERVER** | The game having no server and no analytics or crash-report tool of your own | True today | In "What the game itself does not collect": the sentence "We do not run any server". In "Ads": the sentence "We do not receive this data". | The day you add your own server, an analytics tool or a crash reporter, these are false. Rewrite them and name the tool. |

Three more things to keep true:
- The policy says **you can play without signing in**. Apple's rules require that for a game like this, and Google's own checklist for Play Games says to keep progress on the device for players who are not signed in.
- The policy says the game **does not show your player ID to anyone**. Apple's rules forbid showing Game Center player IDs.
- The policy lists **what Google's ad software collects** from Google's own published list for its current ad software. If the builder uses other ad software, or adds "mediation" (more ad companies), the list changes.

---

## Before you publish it: fill in three things

Both files contain the same three placeholders. Replace each one everywhere it appears.

| Placeholder | Replace it with | Times in the web page |
|---|---|---|
| [YOUR DEVELOPER NAME AS SHOWN IN THE STORE] | Your developer name, written exactly as the store shows it. If the two stores show different names, write both: "Name A (Name B on the App Store)". | 1 |
| [YOUR SUPPORT EMAIL] | The support address from CHECKLIST.md step 1 | 2 (the link and its text) |
| [DATE] | The day you put the page online, for example 1 December 2026. Change it every time you change the policy. | 1 |

How, in the HTML file: right-click **privacy-policy.html**, choose **Open with > Notepad**, press **Ctrl+H**, paste the placeholder with its square brackets into "Find", type the real text into "Replace with", press **Replace all**. Do that three times, then save. Then double-click the file to look at it in your browser. No square brackets may be left.

---

## The policy (same words as the web page)

> # Privacy Policy for Starhold: Chibi Heroes
>
> Effective date: [DATE]
>
> This privacy policy is for the mobile game **Starhold: Chibi Heroes**, published by **[YOUR DEVELOPER NAME AS SHOWN IN THE STORE]** ("we", "us"). It covers the game on Android phones and tablets and on iPhone and iPad.
>
> ## The short version
>
> - The game itself does not ask for your name, your email address, your contacts or your location, and it has no account system of its own.
> - The game shows ads. They come from Google AdMob, and Google's ad software collects some data from your device to show and measure them.
> - You can sign in with your platform game account to keep your progress in the cloud and to earn achievements. Signing in is optional.
> - If you buy something in the game, the store handles the payment.
> - You have choices about all of this. They are listed below.
>
> ## Test and early versions
>
> The features described in this policy are being added in steps. A version of the game that does not yet show ads and does not yet offer sign-in does not use the internet at all, and nothing described below is collected by it.
>
> ## What the game itself does not collect
>
> The game does not ask for, and does not send to us, your name, email address, phone number, postal address, contacts, photos, camera or microphone input, or your precise location.
>
> We do not run any server for the game, and the game contains no analytics or tracking tool of our own. The only data that leaves your device goes to the services named in this policy.
>
> ## What is stored on your device
>
> The game keeps one save file in its own private storage area on your device. It holds your game progress and your settings: for example the stages you have cleared, your heroes and their levels, your coins and crystals, and your sound and vibration settings.
>
> This file stays on your device unless you sign in to use cloud save, which is described below.
>
> ## Ads
>
> The game shows ads from Google AdMob, an advertising service of Google.
>
> The ads are videos that you choose to watch in return for a reward in the game. The game never makes you watch an ad to keep playing.
>
> To show ads, Google's ad software inside the game collects the following directly from your device:
>
> - The IP address of your device, which may be used to estimate your general location, such as your country or city.
> - Device identifiers: the advertising ID of your device, an identifier that links the apps of one developer on your device, and, where applicable, other identifiers related to accounts signed in on the device.
> - How you use the app and its ads, such as app launches, taps and video views.
> - Diagnostic information, such as how long the app takes to start, how often it hangs and how much energy it uses.
>
> Google uses this data to deliver ads, to limit how often you see the same ad, to measure how ads perform, to prevent fraud and, where you have agreed, to show you ads based on your interests. For these purposes Google and its advertising partners may use cookies or similar technologies, web beacons, IP addresses and device identifiers.
>
> We do not receive this data in a form that identifies you. We see totals, such as how many ads were shown and what they earned.
>
> How Google uses information from apps that use its services: https://policies.google.com/technologies/partner-sites
>
> ## Your ad choices
>
> - **The consent screen.** In the European Economic Area, the United Kingdom and Switzerland, and wherever else the law requires it, the game asks for your choice before it shows any ads. You can agree to personalised ads, refuse them, or manage the details. If you refuse, you still see ads, but they are not based on your interests. You can change your choice at any time in the game under Settings, Privacy options.
> - **iPhone and iPad: the tracking question.** Your device asks whether you allow the game to track your activity across other companies' apps and websites. If you choose "Ask App Not to Track", the game cannot read the advertising identifier of your device. You can change your answer in your device's Settings under Privacy & Security, Tracking.
> - **Android: reset or delete your advertising ID.** Open your device's Settings, then Privacy, then Ads. There you can reset the advertising ID or delete it. The names of these menus differ a little between devices.
> - **Personalised ads from Google.** You can switch off personalised ads from Google for your Google Account at https://myadcenter.google.com
> - **Rewarded ads are optional.** You only see a video ad when you ask for one.
>
> ## Sign-in, cloud save and achievements
>
> You can play the whole game without signing in. If you sign in, this is what happens:
>
> - On Android the game uses Google Play Games. On iPhone and iPad it uses Apple's Game Center.
> - That service tells the game your player ID, and the gamer name and picture you have set there. The game uses the player ID only to find your saved game and to record your achievements. The game does not show your player ID to anyone and does not pass it on.
> - Your saved progress and your achievements are stored by that service under your own account: by Google for Google Play Games, and by Apple for Game Center and iCloud.
> - We never see your password, your email address or your real name. The game does not ask for your friends list.
> - Other players may be able to see your achievements, depending on the privacy settings of your profile with that service.
>
> ## Purchases
>
> If a version of the game offers purchases, the payment is handled by the store you got the game from. We never see your card or bank details. The store tells the game that a purchase was made, so that the game can give you what you bought, and keeps the record of the purchase under its own privacy policy.
>
> ## Who receives data
>
> Only the companies named in this policy receive data from the game:
>
> - Google, for the ads, for Google Play Games and as the store on Android. Google's privacy policy: https://policies.google.com/privacy
> - Apple, for Game Center, iCloud and as the store on iPhone and iPad. Apple's privacy policy: https://www.apple.com/legal/privacy/ and Apple's page about Game Center: https://www.apple.com/legal/privacy/data/en/game-center/
>
> These companies handle the data under their own privacy policies and legal duties, which protect it at least as well as this policy requires. We do not give data from the game to anyone else.
>
> ## How long data is kept, and how to delete it
>
> We keep no copy of your data ourselves. Here is where it is and how you remove it:
>
> - **On your device.** The save file stays until you remove it. Uninstall the game, or clear the game's storage in your device's settings.
> - **Cloud save and achievements on Android.** Go to https://play.google.com/games/profile and choose Your data, then Delete Play Games account & data. Under "Delete individual game data", find Starhold: Chibi Heroes and delete it. The same option is in the settings of the Play Games app.
> - **Cloud save on iPhone and iPad.** Open Settings, tap your name, then iCloud, then the storage management screen. Find Starhold: Chibi Heroes and delete its data. If the game is not listed there, write to us and we will help.
> - **Ad data.** Google keeps the data its ad software collects for as long as Google's own policy says. Resetting or deleting your advertising ID separates future ads from the old identifier. You can review and delete what Google holds for your Google Account at https://myaccount.google.com
> - **Emails.** If you write to us, we keep your message only as long as we need it to answer you, and we delete it when you ask.
>
> If you want something deleted and cannot find how, write to us at the address at the end of this policy. We will tell you where the data is and help you remove it.
>
> ## Children
>
> The game is not directed at children under 13, and we do not knowingly collect personal information from them. If you believe a child has used the game and that data about the child was collected, please write to us.
>
> ## Security
>
> Google states that the data its ad software and its game service collect is encrypted while it travels over the internet. The save file sits in the game's private storage, which your device keeps apart from other apps.
>
> ## Where data is processed
>
> Google and Apple may process data in countries other than your own, including the United States, under the safeguards described in their privacy policies.
>
> ## Your rights
>
> Depending on where you live, you may have the right to see, correct or delete the personal data that is held about you, to object to its use, and to complain to your data protection authority. We hold no data from the game ourselves, so most requests are answered fastest with the tools of Google or Apple named above. We will always help: write to us.
>
> Where the law asks for a reason to use personal data, ours are these. Personalised ads, and storing or reading identifiers on your device where the law requires consent for that, happen only with your consent, which you can withdraw in the game under Settings, Privacy options. Showing and measuring ads without personalisation, and preventing fraud, rest on our legitimate interest in paying for the game with ads and keeping it safe. Cloud save and achievements happen because you asked for them by signing in.
>
> ## Changes to this policy
>
> When the game changes in a way that affects your privacy, we update this policy before that version is released and change the effective date at the top. The current version is always on this page.
>
> ## Contact
>
> Questions about this policy or about your privacy: [YOUR SUPPORT EMAIL]

---

## Why the policy says what it says

Each store publishes what a privacy policy must contain. This policy was built from those lists.

| Requirement | Whose | Where the policy meets it |
|---|---|---|
| A policy is required for every app, as a link in the store and as a link or text inside the app | Google and Apple | You host the page (below). The builder adds the link in the game. |
| It must name the developer and give a contact for privacy questions | Google | Opening paragraph, "Contact" |
| It must say what data is accessed, collected, used and shared, and with whom | Google and Apple | "Ads", "Sign-in, cloud save and achievements", "Purchases", "Who receives data" |
| It must describe secure handling of data | Google | "Security" |
| It must give the retention and deletion policy, and how to withdraw consent or ask for deletion | Google and Apple | "How long data is kept, and how to delete it", "Your ad choices", "Your rights" |
| It must be titled "privacy policy", and the app or the developer must be named in it | Google | Title, opening paragraph |
| It must confirm that third parties who receive data protect it equally well | Apple | "Who receives data" |
| It must describe the use of the advertising ID | Google (Ads policy) | "Ads", "Your ad choices" |
| It must describe the technologies used for ads (cookies, web beacons, IP addresses, other identifiers) and that third parties may collect information through ad serving | Google (publisher policies for AdMob) | "Ads" |
| It should link to Google's page on how Google uses data from partner apps | Google (publisher policies for AdMob) | End of "Ads" |
| In Europe, each party that receives personal data must be named, with information on how it uses the data, and users must be told how to withdraw consent | Google (EU user consent policy) | "Ads", "Who receives data", "Your ad choices". The consent screen itself lists Google's ad partners. |
| Tracking on iPhone only with the permission prompt | Apple | "Your ad choices" |
| Game Center player IDs are not shown or passed on | Apple | "Sign-in, cloud save and achievements" |
| Play Games data is used only to provide the game, never for advertising | Google (terms of Play Games Services) | "Sign-in, cloud save and achievements": the player ID is used only for the save and the achievements, and is not passed on |

The links for every row are in my report and in the Sources list of CHECKLIST.md. They are not in the policy itself.

---

## Where to put it online for free

The stores' rules for the address:
- A normal web page that anyone can open without logging in, from any country.
- Not a PDF. Not a file people could edit, so not a shared Google Doc.
- It must be about this app, and be clearly titled "Privacy Policy".

### Use GitHub Pages, as your "user site"

There are two reasons to use this exact kind of site, and not a page tucked inside another repository:
1. On a free GitHub account, Pages only works for **public** repositories. The game's own repository should not become a public website.
2. **AdMob needs a second file, app-ads.txt, at the very root of your website's address.** Only a "user site" has a root you control. With it, the privacy policy and app-ads.txt live side by side.

Good to know first: the address contains your GitHub user name, and the page is public. That is what the stores want. If you would rather not show your GitHub name, buy a domain name later and point it at the same site. Do not use Google Sites for this: it cannot hold app-ads.txt at the root.

1. Fill in the three placeholders in **privacy-policy.html** (see above).
2. Sign in at github.com. Click the **+** at the top right, then **New repository**.
3. Repository name: exactly `[YOUR GITHUB NAME].github.io` (your user name, then `.github.io`). Choose **Public**. Switch **Add README** on. Click **Create repository**.
4. On the repository page click **Add file > Upload files**. Drag **privacy-policy.html** into the page. Click **Commit changes**.
5. Click **Settings** (top of the repository page), then **Pages** in the left column.
6. Under "Build and deployment", set Source to **Deploy from a branch**, choose the branch **main** and the folder **/ (root)**, and click **Save**.
7. Wait. GitHub says it can take up to 10 minutes.
8. Your address is: `https://[YOUR GITHUB NAME].github.io/privacy-policy.html`
9. Test it: open the address on your phone in a private (incognito) tab. You must see the policy without logging in, with no square brackets left.

This address is your **[YOUR PRIVACY POLICY URL]**. You paste it into Play Console (CHECKLIST.md step 10.1), into the consent message in AdMob (step 17), and later into App Store Connect. The same address also works as the "website" in your store listing.

Later, the AdMob file goes into the same repository as **app-ads.txt**, and is then found at `https://[YOUR GITHUB NAME].github.io/app-ads.txt` (CHECKLIST.md step 17).

To change the policy later: open **privacy-policy.html** in the repository, click the pencil, edit, **Commit changes**. The address stays the same.

Sources: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site and https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site
(Steps 2, 3, 5, 6 and 7 follow those two GitHub pages as read on 25 November 2026. The upload buttons in step 4 are from my own knowledge of GitHub.)

### Not good enough
- A PDF, a Google Doc link, a Dropbox or Drive link.
- A page that needs a login.
- A page that only opens in some countries.

---

## The address for "delete my data"

Google Play's Data safety form can ask for a web address where players can ask for their data to be deleted. Use the policy page with `#delete` on the end:

`[YOUR PRIVACY POLICY URL]#delete`

It jumps straight to the section "How long data is kept, and how to delete it". That section names the game, tells players how to delete each kind of data, and gives the email address for requests. That is what Google asks of such a page.

---

## It must also be inside the game

Both stores ask for the privacy policy in two places: the link in the store, **and** a link or the text inside the app. The game has neither today.

This is a job for the builder, and it is on the list in CHECKLIST.md ("What the builder needs"): a "Privacy policy" line in Settings that opens the web address in the phone's browser. Use a link, not a copy of the text. Then the game always shows the current policy. And on iPhone a copy of the text would put the words "Google Play" inside the app, which Apple's rules do not allow.

---

## When you must change the policy

Change the page, and the effective date, **before** you release a version that changes any row of the table at the top. Also when you:
- add another ad company, or switch on ad "mediation"
- add analytics or crash-reporting tools, or a server of your own
- ask for another permission
- add leaderboards, friends, chat or anything players can post

Then also redo DATA-SAFETY.md, and look at CONTENT-RATING.md again.
