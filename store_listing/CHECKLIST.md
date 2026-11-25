# Checklist: from today to a public Google Play listing

Written 25 November 2026 for build dev369. Every Google rule below was read on Google's own pages that day, and the link is next to it. Where something is my own advice or memory instead, it says so. Google changes the Play Console often. If a button has another name on your screen, type the page name into the search box at the top of Play Console, or open the link beside the step.

**The other files in this folder**

| File | What it is for |
|---|---|
| LISTING.md | The texts to paste: name, descriptions, release notes, category. |
| PRIVACY-POLICY.md and privacy-policy.html | The privacy policy, and how to put it online. |
| DATA-SAFETY.md | The answers for the Data safety form. |
| CONTENT-RATING.md | The facts for the rating questionnaire, and the target age. |
| SCREENSHOTS.md | Picture sizes and the shot list. |

**Things only you can fill in.** They are written like this everywhere: [YOUR SUPPORT EMAIL].

| Placeholder | What it is | Where it is used |
|---|---|---|
| [YOUR SUPPORT EMAIL] | The public contact address (step 1) | Privacy policy (md and html), store contact details, test release notes, rating questionnaire, tester message |
| [YOUR DEVELOPER NAME] / [YOUR DEVELOPER NAME AS SHOWN ON GOOGLE PLAY] | The public name of your developer account (step 2) | Privacy policy (md and html), account sign-up |
| [DATE] | The day the privacy policy goes online | Privacy policy (md and html) |
| [YOUR GITHUB NAME] | Your GitHub user name | Only inside the privacy policy web address |
| [YOUR PRIVACY POLICY URL] | The web address of the hosted policy (step 3) | Play Console (step 9.1), store contact details |
| [YOUR OPT-IN LINK] | The tester link Play Console gives you (step 12) | The message to your testers |

---

## The honest timeline

**With a new personal account, a public release on 1 December 2026 is not possible.**

Google makes every personal developer account created after 13 November 2023 run a closed test first: at least 12 testers, opted in for 14 days in a row. Only then may you ask for permission to publish. Until then the Production page is switched off.
Source: https://support.google.com/googleplay/android-developer/answer/14151465

**What is possible by 1 December:**
- Your developer account opened and, if Google's identity check is quick, verified.
- The privacy policy online.
- The store listing complete.
- Every declaration filled in.
- The build uploaded to the closed test and sent to Google for review.
- Your testers lined up.

**The earliest public date.** Call the day the closed test is live *and* your 12th tester has joined "day T".

| When | What happens | Where the number comes from |
|---|---|---|
| Day T | The 14 days start. | Google's rule. |
| T + 14 days | You apply for production access. | Google's rule. |
| About T + 21 days | Google answers. | Google says this review usually takes seven days or less, sometimes longer. |
| A few days later | You send the public release for review, Google approves it, it goes live. | Google says app reviews can take up to seven days, or longer in exceptional cases, for some accounts. |

So: **about three weeks after day T if everything goes right. Plan for four to five weeks.**

In dates: if day T is Thursday 3 December, you apply on Thursday 17 December and the game could be public between 24 and 31 December at the very best. A safe promise to yourself is **the first half of January 2027**. Every day day T slips, the public date slips a day.

Do you have an older account, or a registered company? Read "If you have an older account or an organisation account" near the end first. It can change everything above.

---

# Part A. Start these today

These have waiting times that you cannot shorten. Steps 1 to 5 can all be started on the same day.

## Step 1. Choose a support email
*Your time: 10 minutes.*

Google requires a contact email on the store page, and it is shown to everyone. The same address goes into the privacy policy.

- Make a new address just for the game. Do not use your private one: it will be public for as long as the game is.
- Use an address you will read. Players and Google both write to it.
- This is your **[YOUR SUPPORT EMAIL]**.

Source: https://support.google.com/googleplay/android-developer/answer/9859152

## Step 2. Open your Play Console developer account
*Your time: about 30 minutes. Google's checks: Google gives no fixed time for the identity check. Its page says checking the payment card alone can take up to five days. This is the longest unknown, so do it first.*

**Have ready**
- A Google account that is yours alone and that you will keep for years. Turn on 2-Step Verification on it.
- You must be 18 or older.
- A credit or debit card in your own name, for the one-time fee of **US$25**. Google does not accept prepaid cards.
- A government photo ID in your legal name. Which documents count depends on your country: https://support.google.com/googleplay/android-developer/answer/15633622 . The name and address must match your Google payments profile exactly. Google says unsupported documents are the main reason verification fails, and that the fee is not refunded if the details are invalid.
- Your Android phone: Android 10 or newer, not rooted.

**Choose the account type: Personal.** Here is what each type means.

| | Personal | Organisation |
|---|---|---|
| For whom | A person: hobbyist, student, solo developer. Google says a personal account can still earn money later. | A registered business or organisation. |
| What Google checks | Your identity, your email and phone, and that you have a real Android phone. | The organisation: a D-U-N-S number (Google says getting one can take up to 30 days), organisation address, phone and website. |
| The 12 testers for 14 days | **Required** (account created after 13 November 2023). | Google's rule is written for personal accounts only. |
| Shown on Google Play | Developer name, your legal name, your country, the developer email. Your full address too once you earn money. | Organisation name, D-U-N-S number, address, email, phone. |

Do not open an organisation account to skip the test unless you really are a registered organisation with a D-U-N-S number. Google checks. And getting a D-U-N-S number takes longer than the test. Treat the choice as permanent: Google's pages do not agree on whether it can be changed later.

**Know this before you sign up: your legal name becomes public.** A personal account shows your legal name and country on the store page, next to the developer name you choose.

**Trader status.** Google now asks every new account, at sign-up, whether it is a "trader". This comes from European consumer law but Google asks everyone.
- A trader is someone acting for their trade, business or profession. Google names paid apps, in-app purchases and ads as signs of a trader. A hobby or other non-commercial activity is, in Google's words, unlikely to be one.
- A trader on a personal account must give a contact phone number, and the address is shown publicly. A trader must also give a terms-of-service link for each app.
- Google says declaring "non-trader" to avoid this, when you are one, can get the account closed.
- This is your decision, and I cannot make it for you. The facts: the launch version is free, has no ads and sells nothing. The roadmap plans real-money purchases later. Google says you can change the declaration at any time when what you do changes. The day you sell something, you are a trader, and your address becomes public.

Source: https://support.google.com/googleplay/android-developer/answer/17594752

**Do this**
The screens may come in a slightly different order than below.

1. Go to **play.google.com/console/signup** and sign in.
2. Accept the developer agreement and pay the US$25 fee.
3. Choose **Personal**.
4. Enter your **developer name**. This is **[YOUR DEVELOPER NAME]**. It is public. It can be a studio name. No emoji, no capitals for effect.
5. Enter your contact email and phone, and the **developer email** (use [YOUR SUPPORT EMAIL]). Google sends a 6-digit code to each. Type the codes in.
6. Do the identity check: upload the ID when asked.
7. Declare trader status when asked. Later you find it under **Manage account > Account details > About you**.
8. Verify your phone. On the Play Console Home page find the task "Verify that you have access to an Android mobile device", click **View details**, scan the QR code with your phone, install the Play Console app, sign in with the same Google account, pick your developer account, tap **Verify**. Google says this takes under a minute.
9. Watch the Home page. It lists every check that is still open.

Sources: https://support.google.com/googleplay/android-developer/answer/6112435 , https://support.google.com/googleplay/android-developer/answer/13628312 , https://support.google.com/googleplay/android-developer/answer/13634885 , https://support.google.com/googleplay/android-developer/answer/10841920 , https://support.google.com/googleplay/android-developer/answer/14316361

## Step 3. Put the privacy policy online
*Your time: 20 minutes. Wait: up to 10 minutes.*

Google requires a privacy policy link for every app, also for one that collects nothing. Follow **PRIVACY-POLICY.md**: fill in the three placeholders in privacy-policy.html, put it online, test the address on your phone. The address is your **[YOUR PRIVACY POLICY URL]**.

You need the developer name from step 2 for this. If the account is not ready, do everything else and fill the name in last.

Source: https://support.google.com/googleplay/android-developer/answer/10144311

## Step 4. Find your testers now
*Your time: an evening of messages. Wait: people are slow. Start today.*

You need **12 real people** who each:
- have an Android phone and a Google account (a Gmail address is one),
- are willing to keep the game installed for at least two weeks and open it now and then,
- will tell you what they think.

**Ask 18 to 20.** Some will forget, some will leave. If you have exactly 12 and one drops out on day 10, a new person has to do their own 14 days.

Ask each one for **the email address of the Google account on their phone**. That exact address is what you enter in step 10. Family, friends, colleagues, people from a game community: all fine. Use real people. Do not pay for testers and do not make extra accounts yourself.

## Step 5. Give the builder their list today
*Your time: 5 minutes.*

Send the section **"What the builder needs"** (near the end of this file) to whoever exports the game. It lists what the store build must be, and five changes the game itself needs first. Nothing can be uploaded until that build exists.

Also ask the picture builder for the icon, the feature graphic and the eight screenshots in **SCREENSHOTS.md**.

---

# Part B. When your account is ready

Steps 6 to 9 must all be finished before Play Console lets you start the closed test.

## Step 6. Create the app
*Your time: 5 minutes.*

1. Play Console > **Create app**.
2. App name: `Skybound Defender`
3. If it asks for a package name, type exactly: `com.skybound.defender` . Google says a package name is permanent and can never be reused.
4. Default language: **English (United States)**.
5. App or game: **Game**.
6. Free or paid: **Free**.
7. Contact email: [YOUR SUPPORT EMAIL].
8. Tick the declarations (Developer Program Policies, US export laws) and accept the Play App Signing terms.
9. Click **Create app**.

One thing to look at afterwards: Google's page says free games are also offered on Google Play Games on PC by default. This game was made for a phone held upright. Look for a "Google Play Games on PC" setting and decide whether you want that.

Source: https://support.google.com/googleplay/android-developer/answer/9859152

## Step 7. Category, tags and contact details
*Your time: 5 minutes.*

**Grow users > Store presence > Store settings.** Fill in from **LISTING.md**, sections 5 and 6: Game, category Action, up to five tags, the support email. Leave the phone number empty.

Source: https://support.google.com/googleplay/android-developer/answer/9859673

## Step 8. The store listing
*Your time: 20 minutes, once the pictures exist.*

**Grow users > Store presence > Store listings**, the main listing.
1. Paste the app name, the short description and the full description from **LISTING.md**.
2. Upload the icon, the feature graphic and the eight phone screenshots. Check them first against the list at the end of **SCREENSHOTS.md**.
3. Save.

Source: https://support.google.com/googleplay/android-developer/answer/9866151

## Step 9. App content: the declarations
*Your time: 45 to 60 minutes for all of them.*

**Monitor and improve > Policy and programs > App content.** (Older pages call it Policy > App content.) Each item has a **Start** button. Do them in this order: Google wants the privacy policy, ads and app access done before the target audience form opens.

| # | Item | What to answer | More |
|---|---|---|---|
| 9.1 | **Privacy policy** | Paste [YOUR PRIVACY POLICY URL]. Save. | PRIVACY-POLICY.md |
| 9.2 | **Ads** | **No**, the app does not contain ads. | The game shows no ads of any kind, not even for itself. |
| 9.3 | **App access** (Google's help now calls it "Sign-in details") | Choose the option that says all of the app can be used without special access. Add no instructions. | There is no sign-in. |
| 9.4 | **Content rating** | Fill in the questionnaire yourself, with the facts in CONTENT-RATING.md. Category: game. Email: [YOUR SUPPORT EMAIL]. | CONTENT-RATING.md |
| 9.5 | **Target audience and content** | Tick **13-15, 16-17, 18 and over**. Nothing under 13. | CONTENT-RATING.md, last part |
| 9.6 | **Data safety** | "Does your app collect or share any of the required user data types?" **No.** Then Next, and Submit. | DATA-SAFETY.md |
| 9.7 | **Government apps** | **No.** The game is not made by or for a government. | |
| 9.8 | **Financial features** | Tick **"My app doesn't provide any financial features"**. Save. | Google wants this even from apps with none. |
| 9.9 | **Health apps** | Tick **"My app doesn't provide any health features"**. Save. | Same. |
| 9.10 | **News apps** | If asked: it is **not** a news app. | |
| 9.11 | **Advertising ID** | If asked whether the app uses an advertising ID: **No.** | The game has no ad or analytics software. |
| 9.12 | Anything else on the page | Answer from the facts in this folder. If you declared yourself a trader in step 2, confirm it for the app here. | |

When every item shows as done, the Dashboard stops listing setup tasks.

Sources: https://support.google.com/googleplay/android-developer/answer/9859455 , https://support.google.com/googleplay/android-developer/answer/13849271 , https://support.google.com/googleplay/android-developer/answer/14738291 , https://support.google.com/googleplay/android-developer/answer/9867159 , https://support.google.com/googleplay/android-developer/answer/10787469

---

# Part C. The closed test

Google has three kinds of test. Only one counts.

| Test | Who | Does it count for the 12 testers and 14 days? |
|---|---|---|
| Internal testing | Up to 100 people you name. Available within minutes. | **No.** Useful for a first try with two or three people. |
| **Closed testing** | People on your email list. | **Yes. This is the one.** |
| Open testing | Anyone. | Not available to you until you have production access. |

Sources: https://support.google.com/googleplay/android-developer/answer/9845334 and https://support.google.com/googleplay/android-developer/answer/14151465

## Step 10. Set up the closed test track
*Your time: 15 minutes.*

1. **Test and release > Testing > Closed testing.** Click **Manage track** on the track that is already there.
2. **Countries.** Open the countries / regions tab and add the countries your testers live in. If a tester's country is missing, Google Play tells them the app is not available. (I could not confirm the exact name of this tab from Google's page.)
3. **Testers tab > Create email list.** Give the list a name. Paste the testers' Google account addresses, separated by commas. **Save changes**, then **Create**. Tick the list so it is used for this track.
4. **Feedback URL or email address:** [YOUR SUPPORT EMAIL]. Testers see it on the page where they join.
5. **Save changes.**

## Step 11. Upload the build and send it for review
*Your time: 15 minutes. Wait: Google reviews the test release. Google says reviews can take up to seven days, or longer in exceptional cases, for some accounts.*

1. On the closed testing track click **Create new release**. (If the button is grey, a setup task from steps 6 to 9 is still open. The Dashboard shows which.)
2. **App signing:** on the first release Play Console asks you to set up Play App Signing. Take what it offers: Google makes and keeps the app signing key.
3. **Upload** the `.aab` file from the builder.
4. Release name: leave what Play Console fills in. Players never see it.
5. **Release notes:** paste the "closed test" text from LISTING.md, section 4, between the language tags.
6. **Next.** On the "Preview and confirm" page, read the errors and warnings. An error stops you. Send errors to the builder.
7. **Save.** Then open **Publishing overview** and send the changes for review. Google's page says changes are not sent by themselves.
8. While you wait: open **Test and release > Latest releases and bundles**, click the bundle, and check it against the list at the end of "What the builder needs".

Source: https://support.google.com/googleplay/android-developer/answer/9859348 and https://support.google.com/googleplay/android-developer/answer/9859751

## Step 12. Invite the testers
*Your time: 10 minutes, then reminders. Wait: Google says the join link can take several hours to start working after the first release is published.*

1. When the release is approved and published, go back to the **Testers** tab and copy the link for joining the test. This is **[YOUR OPT-IN LINK]**.
2. Send every tester this message:

```
Hi! I am about to release my game Skybound Defender on Google Play, and Google
asks me to test it with real players first. Could you help? It takes two minutes.

1. On your Android phone, open this link: [YOUR OPT-IN LINK]
   Be signed in with the Google account whose address you gave me.
2. Tap the button to become a tester.
3. Tap the link to Google Play on that page and install the game.
4. Please keep it installed for at least two weeks and play a little now and then.
   Please do not leave the test: if you leave, Google makes me start over.
5. Tell me what breaks or confuses you: [YOUR SUPPORT EMAIL]

If you had an earlier version of the game on your phone, uninstall it first.
Thank you!
```

3. Keep a simple list: who has joined, on which day.

**What "opted in" means.** A tester is opted in when they have opened the link, signed in with the invited Google account, and pressed the button to join. Being on your email list is not enough. Installing the game comes after.

## Step 13. The 14 days: what counts and what breaks it
*Wait: 14 days, counted from the day your 12th tester joined.*

**Google's rule, in plain words:** on the day you apply, at least 12 testers must be opted in, and each of those 12 must have been opted in without a break for the 14 days before.

**Mistakes that cost you days**

From Google's own page:
1. **Testing on the internal track.** Google's rule names the closed test. Its page calls internal testing optional and gives it no part in the rule. So testers there do not count.
2. **A tester who leaves and comes back.** Their 14 days start again from zero.
3. **Fewer than 12 on the day you apply.** Google sends you back to keep testing.
4. **Testers who joined but never played.** Google can ask for more testing if testers were not really using the game. The application asks you about it.

From how the system works:
5. **Counting invitations instead of joins.** Only people who pressed the join button count.
6. **The wrong Google account.** The tester must use the address on your list, and it must be the account their Play Store app is signed in to.
7. **Inviting before the link works.** The link only works once Google has approved and published the test release.
8. **Having exactly 12.** One person leaving stops your clock. Invite 18 to 20.
9. **Removing a tester, the list or the track** during the 14 days. Leave them alone.
10. **A tester's country is not on the track** (step 10).

**What does not hurt:** uploading a better build during the test. Google encourages it. Each upload needs a higher version code. The 14 days keep running.

Look on the Play Console Dashboard for your progress toward the 12 testers and the 14 days. Google's page says you apply from the Dashboard. I could not confirm what the counter looks like, so keep your own list from step 12 as well.

**During the test, write things down.** You will need them in step 15:
- what testers told you, and how they told you (email, chat, in person),
- what you changed because of it,
- which parts of the game they did and did not try.

## Step 14. Read the pre-launch report
*Wait: Google says the report usually arrives within an hour of an upload, sometimes several hours.*

**Test and release > Testing > Pre-launch report.** Google installs the build on real phones and a robot taps through it for a few minutes. It reports crashes, slow starts and some accessibility problems.

Be realistic about it. Google's page says a game needs special preparation (a "game loop") to get a good report. Without one, the robot cannot really play. For this game, expect it to tell you that the build installs and starts on many phones, and little more. A crash on start is still worth knowing. Send anything red to the builder.

Source: https://support.google.com/googleplay/android-developer/answer/9842757

---

# Part D. Going public

## Step 15. Apply for production access
*Your time: 30 minutes. Wait: Google says usually seven days or less, sometimes longer. You get an email.*

On day T + 14, open the **Dashboard** and click **Apply for production**. Google asks three groups of questions. Answer from your notes. Write what really happened: Google can ask for more testing if the answers show the test was thin.

**Part 1, about your closed test**
- How easy was it to find testers? (You choose from a list.)
- Did testers use all the features?
- Did they use the game the way real players will? What was different?
- What did they tell you, and how did you collect it?

**Part 2, about your game** (Google says this part is not shown publicly)
- Who is it for? A true starting point: players aged 13 and over who like action and shooter games with upgrades and collecting, on Android phones, in English.
- What makes it unique? A true starting point: a one-thumb portrait shooter in which you defend a base, not only yourself. You steer a hero, pick power cards that evolve during the fight, and choose the base's four buildings before it. Six heroes with different elements. No ads, plays offline.
- How many installs do you expect in the first year? Choose the range you honestly expect. With no marketing plan, that is the lowest one.

**Part 3, about being ready**
- What did you change because of the test?
- Why do you think the game is ready?

If Google answers that more testing is needed, keep the closed test running, fix what it names, and apply again.

Source: https://support.google.com/googleplay/android-developer/answer/14151465

## Step 16. Create the public release
*Your time: 15 minutes. Wait: Google's review. Up to seven days or longer in exceptional cases, by Google's own page.*

1. **Test and release > Production.** Open the countries / regions tab and choose where the game is offered.
2. **Create new release.** Add the build you tested from your library, or upload a newer one with a higher version code.
3. **Release notes:** the "first public version" text from LISTING.md, section 4.
4. **Next**, read the errors and warnings, **Save**.
5. **Publishing overview:** send it for review.
6. If you want to choose the launch day yourself, switch on **managed publishing** before you send it. Then an approved release waits for your click. Without it, Google publishes as soon as it has approved. (Google's page explains what managed publishing does but not where the switch is. I know it from the Publishing overview page.)

Source: https://support.google.com/googleplay/android-developer/answer/9859348 and https://support.google.com/googleplay/android-developer/answer/9859751

## Step 17. When it is live
- Find the game on Google Play on your own phone. Read the listing as a stranger would.
- Check the "Data safety" and "Contains ads / in-app purchases" lines on the store page say what you declared.
- Keep the upload key and its password safe (see the builder's list).
- **Before any version that sells something, shows ads, adds accounts or goes online:** update the privacy policy, the Data safety form, the content rating questionnaire, the store description and, if needed, your trader status. Do it before that version is released, not after.
- Google raises the required Android version every year, with a deadline at the end of August. The builder will need a fresh export then.

---

# If you have an older account or an organisation account

**A personal account created before 13 November 2023.** Google's page says the testing rule does not apply to those accounts. Then you can go from Part B straight to step 16.
- First check the account is still alive. Google made older accounts verify themselves by a deadline, and removed the profiles of those that did not: https://support.google.com/googleplay/android-developer/answer/14177239
- Existing accounts must also declare trader status by 1 February 2027.
- Still run a short test with a few people (the internal track is enough). It is the only way to see the Play version on real phones before strangers do.
- A public date around 1 December is then *possible*, if the build, the listing, the policy and the declarations all go to Google within a day or two. It is still Google's review, which can take up to seven days or longer. Do not promise the date to anyone.

**An organisation account you already have.** The testing rule is written for personal accounts only, so it should not apply (see point 10 under "What I could not confirm"). You will know at once: if the Production page is open and the Dashboard does not ask for a closed test, you are free of it. Check with the account's owner that this game belongs under that organisation's name, because that name is what the store will show.

**Opening a new organisation account now** is not a shortcut. You need a registered organisation and a D-U-N-S number first, and Google says that number can take up to 30 days.

---

# What the builder needs

For whoever exports the game from Godot 4.7.2. Checked against the project at build dev369.

## The five changes the game needs before a store build

These are not optional polish. Each one is a rule, or makes a statement in the listing untrue.

1. **A privacy policy inside the game.** Google requires the policy as a link in Play Console *and* as a link or text inside the app. The game has neither. Add a "Privacy policy" line to Settings > About that shows the text, or opens [YOUR PRIVACY POLICY URL] in the phone's browser. Opening a browser link needs no internet permission.
   Source: https://support.google.com/googleplay/android-developer/answer/10144311
2. **Take the money prices off the Store page.** The Store draws seven tiles with dollar prices ($0.99 to $49.99: crystal packs, a starter pack, a speed pack). Tapping one shows "Opens with the Google Play release", and the same line is printed under them. On Google Play that sentence is false, and the listing says the game has no real-money purchases. Hide those tiles and that line in the store build. They are on the Store's first tab. The "Weekly bundle" tile marked SOON on the Offers page also describes a paid pack: take it out as well, or decide with the owner.
3. **Hide the DEV MODE switch.** Settings shows a "DEV MODE · UNLOCK EVERYTHING" switch at the top to every player. It is not tied to the developer flag. It must not be in a public build.
4. **Set a launcher icon.** The export preset has no launcher icons and the project has no icon, so the installed game shows the engine's default icon. Set the main icon (192 x 192) and the adaptive foreground and background (432 x 432) from the same artwork as the store icon.
5. **Give it a store version name.** The version name is "1.0-dev369". Players see it on the store page. Use something like "1.0.0". Keep the build label in Settings in step.

Not a Google matter, but seen while reading: the "new enemy" card of the Wrecker still talks about grabbing "one of your turrets".

## What the build must be

| Requirement | What to do in Godot | Why |
|---|---|---|
| **An .aab, not an .apk** | Install the Android build template (Project menu), switch **Use Gradle Build** on in the Android export preset, set **Export Format** to the app bundle (AAB) choice. Today the preset has Gradle off and exports an APK. The first Gradle build downloads its tools, so the PC needs internet once. | Google Play takes only app bundles for new apps. |
| **Target API level 36** | Leave **Target SDK** empty, or type 36. Godot 4.7.2's own build file already targets 36 (I read the engine's build configuration for the 4.7.2 release). If Gradle asks for Android SDK Platform 36 or Build-Tools 36, install them. | Since 31 August 2026 a new app must target Android 16, API 36. The extension Google offered ended on 1 November 2026. |
| **Signed with a release (upload) key** | Keystore > Release, Release User, Release Password in the export preset. Export with **Export With Debug** switched off. The key that signs the test builds today can be used. | Google refuses debug-signed uploads. |
| **64-bit included** | Keep **arm64-v8a** ticked. It is. | Google requires 64-bit support for native code. |
| **16 KB memory pages** | Nothing to set. Godot 4.7.2 builds with Android Gradle Plugin 8.6.1 and NDK r29. Android's page says 8.5.1 and r28 or newer are 16 KB-ready by default. | Apps with native code that target Android 15 or higher must support 16 KB pages. Android's page adds that from 1 February 2027 updates without it cannot be released. |
| **A higher version code every upload** | Raise **Version > Code** each time. It is 369 now. | Play Console does not accept a version code it has seen before. (Long-standing behaviour. I did not re-read a Google page for it today.) |
| **Only the vibration permission** | Leave the permission list as it is: VIBRATE on, everything else off, internet off. | The privacy policy and the Data safety form say so. |
| **User data backup off** | Leave **User Data Backup > Allow** off. | The privacy policy says the save is not backed up to the cloud. If you turn it on, tell the owner: the policy must change. |
| **Developer flag off** | `BuildInfo.DEV` is false. Keep it false. | |

Sources: https://developer.android.com/guide/app-bundle , https://support.google.com/googleplay/android-developer/answer/11926878 , https://developer.android.com/guide/practices/page-sizes , https://support.google.com/googleplay/android-developer/answer/17492799 , https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html , https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html

## The signing key: back it up

**Play App Signing in two sentences.** Google keeps the real signing key of the game and signs what players download. You sign each upload with your own "upload key", which only proves that the upload comes from you.

**Why losing it is serious.** Without the upload key and its password, nobody can upload an update. Google can register a new upload key on request (Play Console, the Play app signing page, "Request upload key reset"), but until that is done the game is frozen. Google's page does not say how long a reset takes. So:
- Keep the keystore file and its password in **two** safe places that are not the build PC: a password manager, and an offline copy.
- The owner of the Play account should hold a copy, not only the builder.
- Never put the keystore or its password in the Git repository.

One consequence for testers: Google signs the Play version with a different key than the test builds had. A phone with an old test build must uninstall it before installing from Google Play, and that deletes its progress.

Source: https://support.google.com/googleplay/android-developer/answer/9842756

## Check the result in Play Console

After the upload: **Test and release > Latest releases and bundles**, click the bundle. This opens the app bundle explorer. On its details page check:

- [ ] Version code: the number you set. Version name: the store one.
- [ ] Target SDK: **36**.
- [ ] Permissions: **android.permission.VIBRATE** and nothing else. No INTERNET. No advertising ID permission.
- [ ] Native platforms: arm64-v8a is there.
- [ ] Memory page size: 16 KB is supported. No 16 KB warning on the release page.
- [ ] No errors on the release's "Preview and confirm" page.

The Android Developers Blog says the explorer shows whether a build meets the 16 KB rule. I could not see the explorer myself, so the exact labels may differ.
Source: https://support.google.com/googleplay/android-developer/answer/9006925 and https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html

Coming in February 2027, by Google's October 2026 announcement: new limits on memory use. Look at Android vitals in Play Console once the game has players.
Source: https://support.google.com/googleplay/android-developer/answer/18100766

---

# What I could not confirm from an official page

Be ready for these to look different on your screen.

1. **How long the identity check takes.** Google's pages give no number.
2. **The exact button and tab names** in Play Console for: the countries tab of a test track, the button testers press to join, the link you copy for testers, the labels inside the app bundle explorer. I worked from Google's help text, not from the screens.
3. **The Advertising ID question.** I know Play Console asks it. I could not find the page that gives its wording.
4. **Whether the Data safety form asks anything more after "No".** Google's page only says to choose No and go on. DATA-SAFETY.md has true answers for the extra questions in case they appear.
5. **The rating questionnaire's questions.** They are only visible inside Play Console. CONTENT-RATING.md gives facts, not answers, for that reason. How it scores the chests and the spin wheel is the part I am least sure of.
6. **A question about "appealing to children".** I remember one in the target audience form. Google's page today describes the rule (a listing that looks made for children can be refused) but not such a question.
7. **Google's list of tags.** It can only be seen inside Play Console.
8. **Whether a developer account's type can be changed later.** Two Google pages say different things.
9. **The date of the 16 KB rule.** Android's page today says 1 February 2027 for updates. An older Google blog post said 1 November 2025. The build should pass either way.
10. **Whether an organisation account is formally exempt from the test.** Google's page states the rule for personal accounts and does not mention organisations at all.
11. **Google Play Games on PC.** Google's create-app page says free games are offered there by default. I did not check where the switch is.
12. **Whether 2-Step Verification is required** or only recommended for the account. Turn it on either way.

---

# Sources

All read on 25 November 2026.

**Google Play Console Help**
- Testing requirement for new personal accounts: https://support.google.com/googleplay/android-developer/answer/14151465
- Target API level requirement: https://support.google.com/googleplay/android-developer/answer/11926878
- Getting started, fee, age: https://support.google.com/googleplay/android-developer/answer/6112435
- Account types: https://support.google.com/googleplay/android-developer/answer/13634885
- Information required for an account, and what is shown publicly: https://support.google.com/googleplay/android-developer/answer/13628312
- Identity verification: https://support.google.com/googleplay/android-developer/answer/10841920
- Accepted documents: https://support.google.com/googleplay/android-developer/answer/15633622
- Device verification: https://support.google.com/googleplay/android-developer/answer/14316361
- Trader status declaration: https://support.google.com/googleplay/android-developer/answer/17594752
- Verifying older accounts: https://support.google.com/googleplay/android-developer/answer/14177239
- Create and set up your app: https://support.google.com/googleplay/android-developer/answer/9859152
- The app dashboard: https://support.google.com/googleplay/android-developer/answer/9859454
- Category and tags: https://support.google.com/googleplay/android-developer/answer/9859673
- Preview assets (pictures): https://support.google.com/googleplay/android-developer/answer/9866151
- Metadata policy: https://support.google.com/googleplay/android-developer/answer/9898842
- Prepare your app for review (App content): https://support.google.com/googleplay/android-developer/answer/9859455
- User Data policy (privacy policy rules): https://support.google.com/googleplay/android-developer/answer/10144311
- Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
- Content ratings: https://support.google.com/googleplay/android-developer/answer/9859655
- Target audience and content: https://support.google.com/googleplay/android-developer/answer/9867159
- Financial features declaration: https://support.google.com/googleplay/android-developer/answer/13849271
- Health apps declaration: https://support.google.com/googleplay/android-developer/answer/14738291
- Payments policy (random items, odds): https://support.google.com/googleplay/android-developer/answer/9858738
- Setting up tests: https://support.google.com/googleplay/android-developer/answer/9845334
- Prepare and roll out a release: https://support.google.com/googleplay/android-developer/answer/9859348
- Publish your app, review times: https://support.google.com/googleplay/android-developer/answer/9859751
- Pre-launch report: https://support.google.com/googleplay/android-developer/answer/9842757
- Play App Signing: https://support.google.com/googleplay/android-developer/answer/9842756
- App bundle explorer: https://support.google.com/googleplay/android-developer/answer/9006925
- Technical quality requirements: https://support.google.com/googleplay/android-developer/answer/17492799
- Policy announcement, 29 October 2026: https://support.google.com/googleplay/android-developer/answer/18100766

**Android Developers**
- Android App Bundle: https://developer.android.com/guide/app-bundle
- 16 KB page sizes: https://developer.android.com/guide/practices/page-sizes
- Icon design specifications: https://developer.android.com/distribute/google-play/resources/icon-design-specifications
- 16 KB and the app bundle explorer (blog): https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html

**Others**
- ESRB ratings guide (definitions): https://www.esrb.org/ratings-guide/
- Godot 4.7, exporting for Android: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- Godot 4.7, Gradle builds: https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html
- GitHub Pages: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site
