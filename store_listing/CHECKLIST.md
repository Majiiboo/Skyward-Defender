# Checklist: from today to a public Google Play listing

Rewritten 25 November 2026 for the launch plan: **ads from Google AdMob, sign-in with Google Play Games for cloud save and achievements, purchases later, and a second store (the App Store) after this one.** Every Google rule below was read on Google's own pages that day, and the link is next to it. Where something is my own advice or memory instead, it says so. Google changes the Play Console often. If a button has another name on your screen, type the page name into the search box at the top of Play Console, or open the link beside the step.

**The other files in this folder**

| File | What it is for |
|---|---|
| LISTING.md | The texts to paste: name, descriptions, release notes, category. They name no store, so they work on both. |
| PRIVACY-POLICY.md and privacy-policy.html | The privacy policy for the launch plan, and how to put it online. |
| DATA-SAFETY.md | The answers for the Data safety form: one set for today's build, one for the launch build. |
| CONTENT-RATING.md | The facts for the rating questionnaire, the ads declaration and the target age. |
| SCREENSHOTS.md | Picture sizes and the shot list. |

**Things only you can fill in.** They are written like this everywhere: [YOUR SUPPORT EMAIL].

| Placeholder | What it is | Where it is used |
|---|---|---|
| [YOUR SUPPORT EMAIL] | The public contact address (step 1) | Privacy policy (md and html), store contact details, release notes for testers, rating questionnaire, tester messages |
| [YOUR DEVELOPER NAME] / [YOUR DEVELOPER NAME AS SHOWN IN THE STORE] | The public name of your developer account (step 2) | Privacy policy (md and html), account sign-up |
| [DATE] | The day the privacy policy goes online, or was last changed | Privacy policy (md and html) |
| [YOUR GITHUB NAME] | Your GitHub user name | Only inside the website address |
| [YOUR PRIVACY POLICY URL] | The web address of the hosted policy (step 3) | Play Console (steps 8 and 10.1), the consent message in AdMob (step 17), the Data safety form (with `#delete` on the end), the link inside the game, later the App Store |
| [YOUR OPT-IN LINK] | The tester link Play Console gives you (step 13) | The message to your testers |

---

## The plan: two builds, one test

The game you want to launch does not exist yet. Today's build has no ads, no sign-in and no internet access. Waiting for the launch build before starting the test would waste weeks. So:

| | Build 1 | Build 2 |
|---|---|---|
| What it is | **Today's offline build** | **The launch build:** ads, sign-in, cloud save, achievements. It needs the INTERNET permission. |
| When | Now | When the builder has it ready |
| Where it goes | The closed test track | **The same closed test track, as an update** |
| Paperwork | The "today" answers | The "launch" answers, switched over **before** it is uploaded (step 18) |

Google allows this, and encourages it: its page says to keep updating the app during the closed test. The 14 days count how long your testers have been opted in, not which build they have, so an update does not restart them.

---

## The honest timeline

**With a new personal account, a public release on 1 December 2026 is not possible.**

Google makes every personal developer account created after 13 November 2023 run a closed test first: at least 12 testers, opted in for 14 days in a row. Only then may you ask for permission to publish. Until then the Production page is switched off.
Source: https://support.google.com/googleplay/android-developer/answer/14151465

**What is possible by 1 December:**
- Your developer account opened and, if Google's identity check is quick, verified.
- The privacy policy online.
- The store listing complete.
- Every declaration filled in, with the answers for today's build.
- Build 1 uploaded to the closed test and sent to Google for review.
- Your testers lined up, and your AdMob account opened.

**The earliest public date now depends on two clocks.** Call the day the closed test is live *and* your 12th tester has joined "day T".

| Clock | What it needs | Whose rule |
|---|---|---|
| 1. The 14 days | T + 14 days with 12 testers who stayed | Google's rule. |
| 2. The launch build | Build 2 on the test track, and in your testers' hands for about a week | My advice. Google asks, when you apply, whether testers used all the features. Ads and sign-in are features. |

You apply for production access when **both** clocks are done. Then:

| Step | How long | Where the number comes from |
|---|---|---|
| Google answers your application | Usually seven days or less, sometimes longer | Google's page. |
| You send the public release for review, Google approves it, it goes live | Up to seven days, or longer in exceptional cases, for some accounts | Google's page. |

In dates:
- **If build 2 is ready early in December:** day T on Thursday 3 December means the 14 days end on Thursday 17 December. Apply that day, and the game could be public between 24 and 31 December at the very best. A safe promise to yourself is **the first half of January 2027**.
- **If build 2 takes longer:** the 14 days will be long over. Then the date is simply: build 2 reaches your testers, plus about a week, plus two reviews. Roughly three weeks after the builder hands it over.

Do you have an older account, or a registered company? Read "If you have an older account or an organisation account" near the end first. It can change everything above.

---

# Part A. Start these today

These have waiting times that you cannot shorten. Steps 1 to 6 can all be started on the same day.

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
| For whom | A person: hobbyist, student, solo developer. Google says a personal account can earn money. | A registered business or organisation. |
| What Google checks | Your identity, your email and phone, and that you have a real Android phone. | The organisation: a D-U-N-S number (Google says getting one can take up to 30 days), organisation address, phone and website. |
| The 12 testers for 14 days | **Required** (account created after 13 November 2023). | Google's rule is written for personal accounts only. |
| Shown on Google Play | Developer name, your legal name, your country, the developer email. Your full address too once you sell through Google Play, or declare yourself a trader. | Organisation name, D-U-N-S number, address, email, phone. |

Do not open an organisation account to skip the test unless you really are a registered organisation with a D-U-N-S number. Google checks. And getting a D-U-N-S number takes longer than the test. Treat the choice as permanent: Google's pages do not agree on whether it can be changed later.

**Know this before you sign up: your legal name becomes public.** A personal account shows your legal name and country on the store page, next to the developer name you choose.

**Trader status.** Google now asks every new account, at sign-up, whether it is a "trader". This comes from European consumer law but Google asks everyone.
- A trader is someone acting for their trade, business or profession. Google names paid apps, in-app purchases and **apps paid for by ads** as signs of a trader. A hobby or other non-commercial activity is, in Google's words, unlikely to be one.
- A trader on a personal account must give a contact phone number, and the address is shown publicly. A trader must also give a terms-of-service link for each app.
- Google says declaring "non-trader" to avoid this, when you are one, can get the account closed.
- This is your decision, and I cannot make it for you. The facts: today's build earns nothing. **The launch build will earn money from ads, and purchases are planned after that.** So expect to be a trader from launch at the latest. Google says you can change the declaration at any time when what you do changes. Plan for your address and phone number becoming public.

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

Google requires a privacy policy link for every app. Follow **PRIVACY-POLICY.md**: fill in the three placeholders in privacy-policy.html, put it online as your GitHub "user site", test the address on your phone. The address is your **[YOUR PRIVACY POLICY URL]**.

Two things to know:
- **The policy already describes the launch build** (ads, sign-in). One short section in it, "Test and early versions", says that a version without those features collects nothing. That section is what keeps the page true while only build 1 exists. You delete it on launch day.
- **Use the "user site" kind of GitHub page**, as PRIVACY-POLICY.md says. The ad service will later look for a second file at the root of the same website (step 17).

You need the developer name from step 2 for this. If the account is not ready, do everything else and fill the name in last.

Source: https://support.google.com/googleplay/android-developer/answer/10144311

## Step 4. Find your testers now
*Your time: an evening of messages. Wait: people are slow. Start today.*

You need **12 real people** who each:
- have an Android phone and a Google account (a Gmail address is one),
- are willing to keep the game installed for at least two weeks and open it now and then,
- will tell you what they think.

**Ask 18 to 20.** Some will forget, some will leave. If you have exactly 12 and one drops out on day 10, a new person has to do their own 14 days.

Ask each one for **the email address of the Google account on their phone**. That exact address is what you enter in step 11. Family, friends, colleagues, people from a game community: all fine. Use real people. Do not pay for testers and do not make extra accounts yourself.

## Step 5. Give the builder their list today
*Your time: 5 minutes.*

Send the section **"What the builder needs"** (near the end of this file) to whoever exports the game. It has two parts: what build 1 must be, so the test can start, and what build 2 needs for ads and sign-in. Nothing can be uploaded until build 1 exists.

Also ask the picture builder for the icon, the feature graphic and the eight screenshots in **SCREENSHOTS.md**.

## Step 6. Open your AdMob account
*Your time: 15 minutes. Wait: Google says account verification typically takes up to 24 hours, and in rare cases up to 2 weeks. That is why this is a "today" step.*

AdMob is the Google service that supplies the ads and pays you for them. It is a separate account from Play Console.

1. Go to **admob.google.com** and sign in. Use the same Google account as for Play Console. (If you ever had an AdSense or AdMob account, Google says to use the Google account linked to that one.)
2. Choose your country. **Google says you cannot change it later.** It is the country you live in and get paid in.
3. Fill in the account details, accept the terms, click **Start using AdMob**.
4. Verify your phone number with the 6-digit code.
5. Enter your payment details: name, account type (individual), address.

That is all for today. You add the game to AdMob in step 17.

One rule to learn now, because it ends accounts: **never tap your own ads, and never ask anyone else to tap them.** The builder works with special test ads.

Source: https://support.google.com/admob/answer/7356219 and https://developers.google.com/admob/android/test-ads

---

# Part B. When your Play Console account is ready

Steps 7 to 10 must all be finished before Play Console lets you start the closed test.

## Step 7. Create the app
*Your time: 5 minutes.*

1. Play Console > **Create app**.
2. App name: `Starhold: Chibi Heroes`
3. If it asks for a package name, type exactly: `com.skybound.defender` . Google says a package name is permanent and can never be reused.
4. Default language: **English (United States)**.
5. App or game: **Game**.
6. Free or paid: **Free**.
7. Contact email: [YOUR SUPPORT EMAIL].
8. Tick the declarations (Developer Program Policies, US export laws) and accept the Play App Signing terms.
9. Click **Create app**.

One thing to look at afterwards: Google's page says free games are also offered on Google Play Games on PC by default. This game was made for a phone held upright. Look for a "Google Play Games on PC" setting and decide whether you want that.

Source: https://support.google.com/googleplay/android-developer/answer/9859152

## Step 8. Category, tags and contact details
*Your time: 5 minutes.*

**Grow users > Store presence > Store settings.** Fill in from **LISTING.md**, sections 5 and 6: Game, category Action, up to five tags, the support email.

**Fill in the website: [YOUR PRIVACY POLICY URL].** AdMob finds your app-ads.txt file through the website you enter here (step 17). Leave the phone number empty.

Source: https://support.google.com/googleplay/android-developer/answer/9859673 and https://support.google.com/admob/answer/9363762

## Step 9. The store listing
*Your time: 20 minutes, once the pictures exist.*

**Grow users > Store presence > Store listings**, the main listing. Google's limits: app name 30 characters, short description 80, full description 4,000.

1. Paste the app name and a short description from **LISTING.md**.
2. Paste the full description, **version A** (the one for today's build). Version B replaces it in step 18.
3. Upload the icon, the feature graphic and the eight phone screenshots. Check them first against the list at the end of **SCREENSHOTS.md**.
4. Save.

I checked every text in LISTING.md against Google's Metadata policy: no emoji, no capitals for effect, no rank or price words, no claims the game cannot back, no keyword lists, no other products named.

Sources: https://support.google.com/googleplay/android-developer/answer/9859152 , https://support.google.com/googleplay/android-developer/answer/9866151 , https://support.google.com/googleplay/android-developer/answer/9898842

## Step 10. App content: the declarations
*Your time: 45 to 60 minutes for all of them.*

**Monitor and improve > Policy and programs > App content.** (Older pages call it Policy > App content.) Each item has a **Start** button. Do them in this order: Google wants the privacy policy, ads and app access done before the target audience form opens.

Fill in the **"Today's build"** column now. The last column shows what changes in step 18. Do not use it yet: a declaration must match the builds that are on your tracks.

| # | Item | Today's build (answer now) | Launch build (change in step 18) |
|---|---|---|---|
| 10.1 | **Privacy policy** | Paste [YOUR PRIVACY POLICY URL]. Save. | Same address. |
| 10.2 | **Ads** | **No.** | **Yes.** |
| 10.3 | **App access** (Google's help now calls it "Sign-in details") | Choose the option that says all of the app can be used without special access. Add no instructions. | Same, as long as the game can be played fully without signing in. |
| 10.4 | **Content rating** | Fill in the questionnaire yourself, with the facts in CONTENT-RATING.md. Category: game. Email: [YOUR SUPPORT EMAIL]. | Take it again if an answer changes (internet, sign-in). |
| 10.5 | **Target audience and content** | Tick **13-15, 16-17, 18 and over**. Nothing under 13. | Same. |
| 10.6 | **Data safety** | "Does your app collect or share any of the required user data types?" **No.** Then Next, and Submit. (DATA-SAFETY.md, Part 2) | **Yes**, and the answers in DATA-SAFETY.md, Part 1. |
| 10.7 | **Government apps** | **No.** The game is not made by or for a government. | Same. |
| 10.8 | **Financial features** | Tick **"My app doesn't provide any financial features"**. Save. | Same. |
| 10.9 | **Health apps** | Tick **"My app doesn't provide any health features"**. Save. | Same. |
| 10.10 | **News apps** | If asked: it is **not** a news app. | Same. |
| 10.11 | **Advertising ID** | If asked whether the app uses an advertising ID: **No.** | **Yes.** The ad software uses it. |
| 10.12 | Anything else on the page | Answer from the facts in this folder. If you declared yourself a trader in step 2, confirm it for the app here. | Look again. |

When every item shows as done, the Dashboard stops listing setup tasks.

Sources: https://support.google.com/googleplay/android-developer/answer/9859455 , https://support.google.com/googleplay/android-developer/answer/13849271 , https://support.google.com/googleplay/android-developer/answer/14738291 , https://support.google.com/googleplay/android-developer/answer/9867159 , https://support.google.com/googleplay/android-developer/answer/10787469

---

# Part C. The closed test, with today's build

Google has three kinds of test. Only one counts.

| Test | Who | Does it count for the 12 testers and 14 days? |
|---|---|---|
| Internal testing | Up to 100 people you name. Available within minutes. | **No.** Useful for a first try with two or three people. |
| **Closed testing** | People on your email list. | **Yes. This is the one.** |
| Open testing | Anyone. | Not available to you until you have production access. |

Sources: https://support.google.com/googleplay/android-developer/answer/9845334 and https://support.google.com/googleplay/android-developer/answer/14151465

## Step 11. Set up the closed test track
*Your time: 15 minutes.*

1. **Test and release > Testing > Closed testing.** Click **Manage track** on the track that is already there.
2. **Countries.** Open the countries / regions tab and add the countries your testers live in. If a tester's country is missing, Google Play tells them the app is not available. (I could not confirm the exact name of this tab from Google's page.)
3. **Testers tab > Create email list.** Give the list a name. Paste the testers' Google account addresses, separated by commas. **Save changes**, then **Create**. Tick the list so it is used for this track.
4. **Feedback URL or email address:** [YOUR SUPPORT EMAIL]. Testers see it on the page where they join.
5. **Save changes.**

## Step 12. Upload build 1 and send it for review
*Your time: 15 minutes. Wait: Google reviews the test release. Google says reviews can take up to seven days, or longer in exceptional cases, for some accounts.*

1. On the closed testing track click **Create new release**. (If the button is grey, a setup task from steps 7 to 10 is still open. The Dashboard shows which.)
2. **App signing:** on the first release Play Console asks you to set up Play App Signing. Take what it offers: Google makes and keeps the app signing key.
3. **Upload** the `.aab` file from the builder.
4. Release name: leave what Play Console fills in. Players never see it.
5. **Release notes:** paste the "closed test with today's build" text from LISTING.md, section 4, between the language tags.
6. **Next.** On the "Preview and confirm" page, read the errors and warnings. An error stops you. Send errors to the builder.
7. **Save.** Then open **Publishing overview** and send the changes for review. Google's page says changes are not sent by themselves.
8. While you wait: open **Test and release > Latest releases and bundles**, click the bundle, and check it against the list at the end of "What the builder needs".

Source: https://support.google.com/googleplay/android-developer/answer/9859348 and https://support.google.com/googleplay/android-developer/answer/9859751

## Step 13. Invite the testers
*Your time: 10 minutes, then reminders. Wait: Google says the join link can take several hours to start working after the first release is published.*

1. When the release is approved and published, go back to the **Testers** tab and copy the link for joining the test. This is **[YOUR OPT-IN LINK]**.
2. Send every tester this message:

```
Hi! I am about to release my game Starhold: Chibi Heroes on Google Play, and Google
asks me to test it with real players first. Could you help? It takes two minutes.

1. On your Android phone, open this link: [YOUR OPT-IN LINK]
   Be signed in with the Google account whose address you gave me.
2. Tap the button to become a tester.
3. Tap the link to Google Play on that page and install the game.
4. Please keep it installed for at least two weeks and play a little now and then.
   Please do not leave the test: if you leave, Google makes me start over.
5. Tell me what breaks or confuses you: [YOUR SUPPORT EMAIL]

If you had an earlier version of the game on your phone, uninstall it first.
An update with more features will arrive during the test. Thank you!
```

3. Keep a simple list: who has joined, on which day.

**What "opted in" means.** A tester is opted in when they have opened the link, signed in with the invited Google account, and pressed the button to join. Being on your email list is not enough. Installing the game comes after.

## Step 14. The 14 days: what counts and what breaks it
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
10. **A tester's country is not on the track** (step 11).

**What does not hurt:** uploading a newer build during the test. Google encourages it. Each upload needs a higher version code. The 14 days keep running. This is how build 2 arrives (step 19).

Look on the Play Console Dashboard for your progress toward the 12 testers and the 14 days. Google's page says you apply from the Dashboard. I could not confirm what the counter looks like, so keep your own list from step 13 as well.

**During the test, write things down.** You will need them in step 20:
- what testers told you, and how they told you (email, chat, in person),
- what you changed because of it,
- which parts of the game they did and did not try.

## Step 15. Read the pre-launch report
*Wait: Google says the report usually arrives within an hour of an upload, sometimes several hours.*

**Test and release > Testing > Pre-launch report.** Google installs the build on real phones and a robot taps through it for a few minutes. It reports crashes, slow starts and some accessibility problems.

Be realistic about it. Google's page says a game needs special preparation (a "game loop") to get a good report. Without one, the robot cannot really play. For this game, expect it to tell you that the build installs and starts on many phones, and little more. A crash on start is still worth knowing. Send anything red to the builder. Read it again after build 2.

Source: https://support.google.com/googleplay/android-developer/answer/9842757

---

# Part D. The launch build: ads and sign-in

Do steps 16 and 17 while the builder works on build 2. The builder needs things from them (IDs and settings), and you need things from the builder (two "fingerprints" and a list of the software added).

## Step 16. Set up Play Games Services
*Your time: 1 to 2 hours, best done together with the builder. Waits: Google says Saved Games can take up to 24 hours to switch on, testers get access within a couple of hours, and publishing takes up to 2 hours.*

Play Games Services is what lets players sign in with their Google Play Games profile, keep their save in the cloud and earn achievements. It has its **own section in Play Console**, separate from everything above: **Grow users > Play Games Services > Setup and management**.

1. **Create the project.** Open **Configuration**. Choose **"No, my game doesn't use Google APIs"**, enter the game's name, click **Create**.
2. **Properties.** Click **Edit Properties**. Only the display name is needed for testing. Before you can publish, the description, category and pictures must be filled in too. Google says the name and description should match your store listing.
3. **Credentials: the consent screen.** In the Credentials section click **Configure** and follow the link into Google Cloud. Google says the screen must be available to everyone who can get the game, that the list of permissions ("scopes") must include `games`, `games_lite` and `drive.appdata`, and that none of these needs extra verification. Publish the consent screen there. Back in Play Console click **Done**.
4. **Credentials: the Android credential.** Click **Add credential**, choose **Android**, then **Create OAuth client**. In Google Cloud choose application type **Android**, enter the name, the package name `com.skybound.defender`, and the **SHA-1 fingerprint**. Google says to copy that fingerprint from the app signing page of Play Console (the page reached from the first release, see "The signing key"). Create it, go back, choose it from the list, **Save changes**.
5. **A second credential for the builder.** Builds the builder installs straight onto a phone are signed with a different key than the ones from Google Play. Google recommends a second credential with that key's fingerprint and the same package name. The builder gives you the fingerprint.
6. **Saved Games.** In **Configuration > Edit properties**, turn **Saved Games** to **ON**, **Save**.
7. **Achievements.** Create them in the Achievements page of the same section. Google's checklist for Play Games asks for **at least 10 visible achievements**, at least 4 of them reachable within the first hour of play, each with its own name, its own description and its own 512 x 512 icon, and every one of them really obtainable. Agree the list with the builder, because the game must award each one.
8. **Testers.** Open **Testers** and click **Add testers**: add your own address first. Then open the **Release tracks** tab, click **Add tracks** and add your closed test track. Now everyone in the closed test can sign in.
9. **Do not press Publish yet.** That comes in step 21.

Sources: https://developer.android.com/games/pgs/console/setup , https://developer.android.com/games/pgs/console/enable-features , https://developer.android.com/games/pgs/console/publish , https://developer.android.com/games/pgs/quality

## Step 17. Set up the ads in AdMob
*Your time: about an hour. Waits: Google says app-ads.txt takes up to 24 hours to be checked. AdMob reviews the app itself only once it is public and linked to its store page, which it says typically takes 2 to 3 days.*

Sign in at **admob.google.com**.

1. **Add the game.** Add an app, platform Android. Say it is not listed on a store yet. AdMob gives the game an **app ID**. Send it to the builder.
2. **Create the ad unit.** Create a **Rewarded** ad unit for the game. AdMob gives it an **ad unit ID**. Send it to the builder. (If you later want full-screen ads between activities, that is a second ad unit, and the store texts and the privacy policy change: see the REWARDED row at the top of PRIVACY-POLICY.md and the table under version B in LISTING.md.)
3. **Create the consent message.** Go to **Privacy & messaging**, the European regulations card, **Create**. Select the game. Language English. Under "User choices" switch **Do not consent** ON, so that players get a clear way to refuse. Targeting: the countries subject to GDPR. Add [YOUR PRIVACY POLICY URL]. **Publish.** The builder's part is to show this message from inside the game.
   Why: for players in the European Economic Area, the United Kingdom and Switzerland, Google requires consent before personal data is used to personalise ads or identifiers are stored on the device. Since 2024 it serves personalised ads there only when that consent was collected with a certified tool. AdMob's own message is such a tool. Without consent, players there get ads that are not personalised.
4. **Set the ad ceiling.** In the blocking controls set the **maximum ad content rating**. Choose the level that matches the game's content rating, and no higher than T. See CONTENT-RATING.md.
5. **Put app-ads.txt on your website.** In AdMob open **Apps > View all apps > app-ads.txt > How to set up app-ads.txt** and copy your personal line. On github.com open the repository of your website (step 3), click **Add file > Create new file**, name it `app-ads.txt`, paste the line, **Commit changes**. It must then open at `https://[YOUR GITHUB NAME].github.io/app-ads.txt`. AdMob finds it through the website in your store settings (step 8).
6. **Do not mark the game as made for children.** The game is declared for ages 13 and over everywhere else.

What ads you will see during the test: AdMob says an app that has not been reviewed yet may get only limited ads. The builder checks the ads with test ads. Do not worry if real ads are rare before launch.

**The rules for the ads themselves** (Google's, and they shape what the builder builds):
- A video ad for a reward is shown **only after the player clearly chooses it**, with a button that says so.
- The reward is named **before** the ad. The player really gets it afterwards.
- The reward is something inside the game. Never money, never anything that can be cashed out.
- If the reward is random (a chest, a spin), the chances must be shown before the ad. Simpler: give a fixed reward.
- No ad may interrupt a fight. Google Play forbids full-screen ads that appear unexpectedly, during play or at the start of a level.

Sources: https://support.google.com/admob/answer/10113207 , https://support.google.com/admob/answer/13554116 , https://www.google.com/about/company/user-consent-policy/ , https://support.google.com/admob/answer/7562142 , https://support.google.com/admob/answer/9363762 , https://support.google.com/admob/answer/10564477 , https://support.google.com/admob/answer/7313578 , https://support.google.com/googleplay/android-developer/answer/9857753
(The exact button names in points 1 and 2 are from my own knowledge of AdMob. The pages above cover points 3 to 6.)

## Step 18. Switch the paperwork over, before build 2 is uploaded
*Your time: 45 minutes.*

Google's rule for the Data safety form: it must cover every build that is being distributed on any of your tracks. Treat the Ads and Advertising ID declarations the same way. So this is done **before** the upload in step 19, not after.

First ask the builder for **the list of all software added to build 2, with version numbers**. DATA-SAFETY.md explains why you need it.

Then, in **App content** (step 10), change:

| Item | New answer |
|---|---|
| **Ads** | **Yes.** |
| **Data safety** | **Yes**, and everything in DATA-SAFETY.md, Part 1. |
| **Advertising ID** | **Yes.** |
| **Content rating** | Take the questionnaire again if an answer changes. CONTENT-RATING.md marks the facts that are different in the launch build. |
| **App access** | Unchanged, as long as the game is fully playable without signing in. |
| **Target audience** | Unchanged: 13 and over. |

And outside App content:

| Where | Change |
|---|---|
| **Store listing** (step 9) | Replace the full description with **version B** from LISTING.md. First check its last five lines against the real build, using the table under it. |
| **Privacy policy page** | Nothing to change yet. It already describes build 2. Read it once against the real build, using the table at the top of PRIVACY-POLICY.md. |
| **The game itself** | The builder confirms: privacy policy link in Settings, "Privacy options" button in Settings, sign-in optional. |

Source: https://support.google.com/googleplay/android-developer/answer/10787469

## Step 19. Upload build 2 to the same test track
*Your time: 15 minutes. Wait: Google's review of the update.*

1. **Test and release > Testing > Closed testing**, the same track. **Create new release.**
2. Upload the new `.aab`. Its version code must be higher than build 1's.
3. **Release notes:** the "test update that brings sign-in and ads" text from LISTING.md, section 4.
4. **Next**, read errors and warnings, **Save**, then **Publishing overview** and send for review.
5. Check the bundle in **Test and release > Latest releases and bundles** against the build 2 list in "What the builder needs". **The permissions will now include INTERNET.** That is expected.
6. When it is approved, your testers get it as a normal update. Tell them it is there:

```
The update of Starhold: Chibi Heroes is out. It adds sign-in, cloud save, achievements and ads.
Please update the game in Google Play and try those four things.
Important: please do not tap on ads just to help me. That can get my ad account closed.
Tell me what breaks: [YOUR SUPPORT EMAIL]
```

**What you check yourself on your own phone:**
- [ ] The game starts and plays with the phone in flight mode.
- [ ] Without signing in, everything works and progress is kept.
- [ ] After signing in, progress appears on a second phone.
- [ ] An achievement pops up when earned.
- [ ] A video ad only starts after you press its button, and the reward arrives.
- [ ] In a European country (or with the builder's test setting), the consent screen appears before the first ad, and "Privacy options" in Settings opens it again.
- [ ] Settings has a working privacy policy link.

Leave build 2 with your testers for about a week before step 20, and collect what they say about ads and sign-in.

---

# Part E. Going public

## Step 20. Apply for production access
*Your time: 30 minutes. Wait: Google says usually seven days or less, sometimes longer. You get an email.*

When both clocks from the timeline are done, open the **Dashboard** and click **Apply for production**. Google asks three groups of questions. Answer from your notes. Write what really happened: Google can ask for more testing if the answers show the test was thin.

**Part 1, about your closed test**
- How easy was it to find testers? (You choose from a list.)
- Did testers use all the features? (Think of ads, sign-in, cloud save and achievements too.)
- Did they use the game the way real players will? What was different?
- What did they tell you, and how did you collect it?

**Part 2, about your game** (Google says this part is not shown publicly)
- Who is it for? A true starting point: players aged 13 and over who like action and shooter games with upgrades and collecting, on Android phones, in English.
- What makes it unique? A true starting point: a one-thumb portrait shooter in which you defend a base, not only yourself. You steer a hero, pick power cards that evolve during the fight, and choose the base's four buildings before it. Six heroes with different elements.
- How many installs do you expect in the first year? Choose the range you honestly expect. With no marketing plan, that is the lowest one.

**Part 3, about being ready**
- What did you change because of the test?
- Why do you think the game is ready?

If Google answers that more testing is needed, keep the closed test running, fix what it names, and apply again.

Source: https://support.google.com/googleplay/android-developer/answer/14151465

## Step 21. Create the public release
*Your time: 30 minutes. Waits: up to 2 hours for Play Games Services, then Google's review of the release: up to seven days or longer in exceptional cases, by Google's own page.*

**First, in this order:**
1. **Publish Play Games Services.** **Grow users > Play Games Services > Setup and management > Publishing**. The page lists anything still missing. Google says to publish it at least 2 hours before the game goes live, and to publish the consent screen in Google Cloud before that. If you forget, players who are not testers cannot sign in.
2. **Ask the builder to confirm** the build uses your real ad unit ID, not the test one.
3. **Check the store listing** shows description version B.

**Then the release:**
4. **Test and release > Production.** Open the countries / regions tab and choose where the game is offered.
5. **Create new release.** Add the build your testers used from your library, or upload a newer one with a higher version code.
6. **Release notes:** the "first public version" text from LISTING.md, section 4.
7. **Next**, read the errors and warnings, **Save**.
8. **Publishing overview:** send it for review.
9. If you want to choose the launch day yourself, switch on **managed publishing** before you send it. Then an approved release waits for your click. Without it, Google publishes as soon as it has approved. (Google's page explains what managed publishing does but not where the switch is. I know it from the Publishing overview page.)

Source: https://support.google.com/googleplay/android-developer/answer/9859348 , https://support.google.com/googleplay/android-developer/answer/9859751 , https://developer.android.com/games/pgs/console/publish

## Step 22. On launch day, and after
- **Delete the section "Test and early versions" from the privacy policy page**, and change its date. From now on every player has the build with ads and sign-in.
- **Link the game to its store page in AdMob.** AdMob then reviews it (Google says typically 2 to 3 days) and lifts the limit on ads. Check that app-ads.txt shows as found.
- Find the game on Google Play on your own phone. Read the listing as a stranger would.
- Check that the store page says "Contains ads", and that its Data safety box lists data, not "no data collected".
- Check your trader status is what is true now (step 2).
- Keep the upload key and its password safe (see the builder's list).
- **Before any version that sells something, adds another ad company, adds leaderboards or friends, or adds your own server or analytics:** update the privacy policy, the Data safety form, the content rating questionnaire and the store description first.
- Google raises the required Android version every year, with a deadline at the end of August. The builder will need a fresh export then.

---

# If you have an older account or an organisation account

**A personal account created before 13 November 2023.** Google's page says the testing rule does not apply to those accounts. Then the 14-day clock does not exist for you.
- First check the account is still alive. Google made older accounts verify themselves by a deadline, and removed the profiles of those that did not: https://support.google.com/googleplay/android-developer/answer/14177239
- Existing accounts must also declare trader status by 1 February 2027.
- **Still run the test.** With ads, sign-in and cloud saves in the launch build, a week or two with real testers is the only way to find the problems before strangers do. Use the closed track, or the internal one.
- A public date around 1 December would only be possible with today's offline build, sent to Google within a day or two, and it would still depend on Google's review. That is not the game you want to launch. Do not promise the date to anyone.

**An organisation account you already have.** The testing rule is written for personal accounts only, so it should not apply (see "What I could not confirm"). You will know at once: if the Production page is open and the Dashboard does not ask for a closed test, you are free of it. Check with the account's owner that this game belongs under that organisation's name, because that name is what the store will show.

**Opening a new organisation account now** is not a shortcut. You need a registered organisation and a D-U-N-S number first, and Google says that number can take up to 30 days.

---

# The same texts on the second store

LISTING.md was written so that its texts work on the App Store too. This is not a guide to that store: the separate research covers it. Only the points that touch the files in this folder:

- **No other platform may be named** in the app or in its listing there: no names, icons or pictures of other mobile platforms. That is why LISTING.md names no store, and why SCREENSHOTS.md forbids platform pop-ups in the pictures. It also means the iPhone build itself must not contain the words "Google Play" anywhere.
- **Its limits:** name 2 to 30 characters, subtitle 30, promotional text 170, description 4,000, keywords 100 bytes, "What's New" 4,000 (not shown for the first version). LISTING.md, section 8, has a subtitle and a keyword line that fit.
- **It requires** a privacy policy address, and a support address that leads to real contact details. The policy page serves for both.
- **Its rules for a game like this:** the privacy policy must also be reachable inside the app. People must be able to play without signing in. Tracking for ads needs the system's permission question first. Game Center player IDs must not be shown or passed on. Ads must suit the age rating and be easy to close. The odds of random items must be shown before a purchase. The privacy policy in this folder was written to these rules.
- **It has its own privacy questions and its own age-rating questions.** The facts in DATA-SAFETY.md and CONTENT-RATING.md are the facts to answer them with, but the forms are different.

Sources: https://developer.apple.com/app-store/review/guidelines/ , https://developer.apple.com/help/app-store-connect/reference/app-information , https://developer.apple.com/help/app-store-connect/reference/platform-version-information , https://developer.apple.com/app-store/user-privacy-and-data-use/

---

# What the builder needs

For whoever exports the game from Godot 4.7.2. Checked against the project at build dev369. There are two builds: build 1 starts the test, build 2 is the launch build.

## Build 1: today's game, as a store build

### The five changes the game needs

1. **A privacy policy link inside the game.** Both stores require the policy as a link in the store *and* as a link or text inside the app. The game has neither. Add a "Privacy policy" line to Settings > About that opens [YOUR PRIVACY POLICY URL] in the phone's browser. Use a link, not a copy of the text. Opening a browser link needs no internet permission.
   Source: https://support.google.com/googleplay/android-developer/answer/10144311
2. **Take the money prices off the Store page.** The Store's first tab draws seven tiles with dollar prices ($0.99 to $49.99: crystal packs, a starter pack, a speed pack). Tapping one shows "Opens with the Google Play release", and the same line is printed under them. On Google Play that sentence is false, and on the other store those words are forbidden. Hide those tiles and that line. The "Weekly bundle" tile marked SOON on the Offers page also describes a paid pack: take it out as well, or decide with the owner.
3. **Hide the DEV MODE switch.** Settings shows a "DEV MODE · UNLOCK EVERYTHING" switch at the top to every player. It is not tied to the developer flag. It must not be in a build that testers or the public get.
4. **Set a launcher icon.** The export preset has no launcher icons and the project has no icon, so the installed game shows the engine's default icon. Set the main icon (192 x 192) and the adaptive foreground and background (432 x 432) from the same artwork as the store icon.
5. **Give it a store version name.** The version name is "1.0-dev369". Players see it on the store page. Use something like "1.0.0". Keep the build label in Settings in step.

Changes 1 and 2 should be in build 1: the first is a store rule that applies to test tracks too, the second is a false sentence. The others must be in before the public release at the latest.

Not a store matter, but seen while reading: the "new enemy" card of the Wrecker still talks about grabbing "one of your turrets".

### What the build must be

| Requirement | What to do in Godot | Why |
|---|---|---|
| **An .aab, not an .apk** | Install the Android build template (Project menu), switch **Use Gradle Build** on in the Android export preset, set **Export Format** to the app bundle (AAB) choice. Today the preset has Gradle off and exports an APK. The first Gradle build downloads its tools, so the PC needs internet once. | Google Play takes only app bundles for new apps. |
| **Target API level 36** | Leave **Target SDK** empty, or type 36. Godot 4.7.2's own build file already targets 36 (I read the engine's build configuration for the 4.7.2 release). If Gradle asks for Android SDK Platform 36 or Build-Tools 36, install them. | Since 31 August 2026 a new app must target Android 16, API 36. The extension Google offered ended on 1 November 2026. |
| **Signed with a release (upload) key** | Keystore > Release, Release User, Release Password in the export preset. Export with **Export With Debug** switched off. The key that signs the test builds today can be used. | Google refuses debug-signed uploads. |
| **64-bit included** | Keep **arm64-v8a** ticked. It is. | Google requires 64-bit support for native code. |
| **16 KB memory pages** | Nothing to set. Godot 4.7.2 builds with Android Gradle Plugin 8.6.1 and NDK r29. Android's page says 8.5.1 and r28 or newer are 16 KB-ready by default. | Apps with native code that target Android 15 or higher must support 16 KB pages. Android's page adds that from 1 February 2027 updates without it cannot be released. |
| **A higher version code every upload** | Raise **Version > Code** each time. It is 369 now. | Play Console does not accept a version code it has seen before. (Long-standing behaviour. I did not re-read a Google page for it today.) |
| **Build 1: only the vibration permission** | Leave the permission list as it is: VIBRATE on, everything else off, internet off. | The "today" answers in the Data safety form say nothing leaves the phone. |
| **Developer flag off** | `BuildInfo.DEV` is false. Keep it false. | |

Sources: https://developer.android.com/guide/app-bundle , https://support.google.com/googleplay/android-developer/answer/11926878 , https://developer.android.com/guide/practices/page-sizes , https://support.google.com/googleplay/android-developer/answer/17492799 , https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html , https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html

## Build 2: the launch build

The engine has no ads and no Play Games support of its own. Both come as Android plug-ins, which need the Gradle build that build 1 already uses.

**Tell the owner exactly which software you add, with version numbers**: the ad software, the consent software, the Play Games software, and anything a plug-in brings with it. The owner's Data safety answers and the privacy policy are written for Google's ad software and Play Games Services only. Any extra ad company ("mediation"), analytics or crash tool makes them wrong. Check each one in the Google Play SDK Index.

### What changes in the export

| Item | What to do | Why |
|---|---|---|
| **INTERNET permission** | Switch **Internet** on in the export preset's permissions. | Ads and sign-in cannot work without it. |
| **Permissions the ad software adds** | Google's page says its ads software declares the advertising ID permission in its own manifest, which is merged into yours. From my own knowledge it also adds the network-state permission and a few whose names start with `ACCESS_ADSERVICES`. | So you know they are meant to be there. |
| **Nothing else** | No location, no contacts, no storage, no microphone, no notifications. If a plug-in adds another permission, find out why and tell the owner. | The policy says the game asks for none of these. |
| **The AdMob app ID** | In the manifest, from the owner (step 17). | The ad software will not start without it. |

### Ads: what the stores and AdMob require

| Requirement | Detail |
|---|---|
| **Consent before ads** | At every start, ask Google's consent software whether a consent screen is needed, show it if so, and request ads only once it says ads may be requested. Do not rely on a saved answer from an earlier run. |
| **A "Privacy options" button** | In Settings. Google's guide says to show a visible, working control that reopens the choices whenever the consent software says one is required. The privacy policy calls it **Settings, Privacy options**: keep that name, or tell the owner the new one. |
| **Test ads while developing** | Use Google's demo ad unit or register your phone as a test device. Replace the demo ID with the owner's real ad unit ID for release builds, and remove the test-device code. Never tap live ads. |
| **Rewarded ads only on request** | A button that clearly offers the ad and names the reward before it starts. The player can skip or dismiss the ad, and declining never blocks play. Give the promised reward every time. The reward is an in-game item only. |
| **Random rewards** | If an ad pays out a chest or a spin, the chances must be shown before the ad. Ask the owner first: the advice in CONTENT-RATING.md is fixed rewards. |
| **No ad in a fight** | No full-screen ad that appears unexpectedly, during play or at the start of a stage. If full-screen ads are ever added, they go between activities, are clearly ads and can be closed. Tell the owner before adding them: three documents change. |
| **Ad ceiling** | The owner sets the maximum ad content rating in AdMob. It can also be set in code. Do not mark requests as child-directed. |
| **No connection** | With no internet the ad button says ads are not available. The game itself keeps working. |

Sources: https://developers.google.com/admob/android/privacy , https://developers.google.com/admob/android/test-ads , https://support.google.com/admob/answer/7313578 , https://support.google.com/googleplay/android-developer/answer/9857753 , https://support.google.com/googleplay/android-developer/answer/6048248

### Sign-in, cloud save and achievements: what Google's checklist requires

| Requirement | Detail |
|---|---|
| **Check sign-in at start, quietly** | Start the Play Games software at launch and check whether the player is signed in. Google's checklist marks this as required. |
| **Sign-in stays optional** | The whole game must be playable signed out. The store listing, the privacy policy and the other store's rules all say so. |
| **Keep local progress** | If the player is not signed in, keep progress on the device and sync it when they sign in later. Google's checklist says so. |
| **Cloud save keyed to the player** | Use Play Games saved games. Google's checklist requires a cover image, a short description and a timestamp with each save, and that a save chosen in the Play Games app loads in the game. |
| **Which save wins** | When the phone and the cloud disagree, the game needs a rule (for example: the save with more progress, after asking the player). Agree it with the owner. A wrong rule deletes someone's game. |
| **At least 10 achievements** | Visible ones, 4 of them reachable in the first hour, each really obtainable. The owner creates them in Play Console (step 16) and gives you their IDs. |
| **Never show or reuse the player ID** | Not on screen, not in a log a player can see, not to any other service. **Never hand it, or anything else from Play Games, to the ad software:** Google's terms for Play Games forbid using its data for advertising. Do not ask for the friends list. |
| **Two fingerprints for the owner** | The SHA-1 of the key your own test installs are signed with, for the second credential in step 16. (The first fingerprint comes from Google.) |

Sources: https://developer.android.com/games/pgs/quality , https://developer.android.com/games/pgs/console/setup , https://developer.android.com/games/pgs/terms

### Sentences in the owner's documents that your build must keep true

- "You can play the whole game without signing in." and "You can play without an internet connection."
- "The ads are videos that you choose to watch." and "The game never makes you watch an ad to keep playing."
- "You can change your choice at any time in the game under Settings, Privacy options."
- "The game does not show your player ID to anyone." and "The game does not ask for your friends list."
- "We do not run any server for the game, and the game contains no analytics or tracking tool of our own."
- The game asks for no location, contacts, photos, camera or microphone.

If one of these cannot hold, say so before the build goes out. The documents change first.

### For the iPhone build, later

Not part of this checklist, but three things follow from the same documents: the system's tracking question must come before any ad is requested, sign-in goes through Game Center, and no text or picture in that build may name another platform.

## The signing key: back it up

**Play App Signing in two sentences.** Google keeps the real signing key of the game and signs what players download. You sign each upload with your own "upload key", which only proves that the upload comes from you.

**Why losing it is serious.** Without the upload key and its password, nobody can upload an update. Google can register a new upload key on request (Play Console, the Play app signing page, "Request upload key reset"), but until that is done the game is frozen. Google's page does not say how long a reset takes. So:
- Keep the keystore file and its password in **two** safe places that are not the build PC: a password manager, and an offline copy.
- The owner of the Play account should hold a copy, not only the builder.
- Never put the keystore or its password in the Git repository.

Two consequences:
- Google signs the Play version with a different key than the test builds had. A phone with an old test build must uninstall it before installing from Google Play, and that deletes its progress.
- The same Play app signing page shows the **SHA-1 fingerprint** of Google's key. Play Games sign-in needs it (step 16).

Source: https://support.google.com/googleplay/android-developer/answer/9842756

## Check the result in Play Console

After each upload: **Test and release > Latest releases and bundles**, click the bundle. This opens the app bundle explorer. On its details page check:

- [ ] Version code: the number you set. Version name: the store one.
- [ ] Target SDK: **36**.
- [ ] Native platforms: arm64-v8a is there.
- [ ] Memory page size: 16 KB is supported. No 16 KB warning on the release page.
- [ ] No errors on the release's "Preview and confirm" page.
- [ ] **Build 1, permissions:** **android.permission.VIBRATE** and nothing else. No INTERNET. No advertising ID permission.
- [ ] **Build 2, permissions:** VIBRATE, INTERNET, the network-state permission, the advertising ID permission, and possibly a few that start with `ACCESS_ADSERVICES`. **Anything else (location, contacts, storage, microphone, notifications): stop and find out which plug-in added it.**

The Android Developers Blog says the explorer shows whether a build meets the 16 KB rule. I could not see the explorer myself, so the exact labels may differ.
Source: https://support.google.com/googleplay/android-developer/answer/9006925 and https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html

Coming in February 2027, by Google's October 2026 announcement: new limits on memory use. Look at Android vitals in Play Console once the game has players.
Source: https://support.google.com/googleplay/android-developer/answer/18100766

---

# What I could not confirm from an official page

Be ready for these to look different on your screen.

**About Play Console**
1. **How long the identity check takes.** Google's pages give no number.
2. **The exact button and tab names** for: the countries tab of a test track, the button testers press to join, the link you copy for testers, the labels inside the app bundle explorer, the Achievements page of Play Games Services. I worked from Google's help text, not from the screens.
3. **The Advertising ID question.** I know Play Console asks it. I could not find the page that gives its wording.
4. **The account and deletion questions in the Data safety form**, and whether signing in with Play Games counts as "creating an account". DATA-SAFETY.md gives my reading and what to do if the form's help text says otherwise.
5. **The rating questionnaire's questions.** They are only visible inside Play Console. How it scores the chests and the spin wheel is the part I am least sure of.
6. **A question about "appealing to children".** I remember one in the target audience form. Google's page today describes the rule but not such a question.
7. **Google's list of tags.** It can only be seen inside Play Console.
8. **Whether a developer account's type can be changed later.** Two Google pages say different things.
9. **Whether an organisation account is formally exempt from the test.** Google's page states the rule for personal accounts and does not mention organisations at all.
10. **Google Play Games on PC.** Google's create-app page says free games are offered there by default. I did not check where the switch is.
11. **Whether 2-Step Verification is required** or only recommended for the account. Turn it on either way.
12. **The date of the 16 KB rule.** Android's page today says 1 February 2027 for updates. An older Google blog post said 1 November 2025. The build should pass either way.

**About ads and sign-in**
13. **The button names for adding an app and an ad unit in AdMob.** From my own knowledge, not from a page I read today.
14. **Whether app-ads.txt is required or only expected.** Google's page explains how to set it up and does not say what happens without it. Set it up.
15. **How many real ads an unpublished app gets.** Google says "limited". It gives no number.
16. **AdMob's payment steps** (when it pays, how it verifies your address). I did not read those pages. AdMob will prompt you.
17. **Which exact software the builder will use.** The Data safety answers and the policy are built on Google's published lists for its own ad software and for Play Games Services. Google says those lists are for the latest versions only.
18. **How saved games are deleted on an iPhone.** Apple's pages describe Game Center and iCloud storage, but I found no Apple page with the steps for one game's saved data. The sentence in the privacy policy is marked for the builder to check.
19. **Consent rules outside Europe.** The policy says the game asks "wherever else the law requires it". Some places, for example several US states, have their own rules about ads based on personal data. AdMob has message types for them. I did not read those pages. Ask before you advertise heavily there.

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
- Prepare your app for review (App content, the Ads declaration): https://support.google.com/googleplay/android-developer/answer/9859455
- User Data policy (privacy policy rules): https://support.google.com/googleplay/android-developer/answer/10144311
- Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
- Account deletion requirements: https://support.google.com/googleplay/android-developer/answer/13327111
- Ads policy (interstitials, advertising ID): https://support.google.com/googleplay/android-developer/answer/9857753
- Advertising ID: https://support.google.com/googleplay/android-developer/answer/6048248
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

**Google: ads (AdMob)**
- What the ad software collects (for the Data safety form): https://developers.google.com/admob/android/privacy/play-data-disclosure
- Publisher policies (what the privacy policy must disclose): https://support.google.com/admob/answer/10502938
- EU user consent policy: https://www.google.com/about/company/user-consent-policy/
- Certified consent tool requirement: https://support.google.com/admob/answer/13554116
- Consent software for apps: https://developers.google.com/admob/android/privacy
- Creating the consent message: https://support.google.com/admob/answer/10113207
- Rewarded ads policy: https://support.google.com/admob/answer/7313578
- Maximum ad content rating: https://support.google.com/admob/answer/7562142
- app-ads.txt: https://support.google.com/admob/answer/9363762
- App readiness and review: https://support.google.com/admob/answer/10564477
- Signing up: https://support.google.com/admob/answer/7356219
- Test ads: https://developers.google.com/admob/android/test-ads
- How Google uses information from apps that use its services: https://policies.google.com/technologies/partner-sites

**Google: Play Games Services**
- What the software collects (for the Data safety form): https://developer.android.com/games/pgs/data-collection
- Setting it up in Play Console: https://developer.android.com/games/pgs/console/setup
- Saved Games and other features: https://developer.android.com/games/pgs/console/enable-features
- Testers and publishing: https://developer.android.com/games/pgs/console/publish
- Quality checklist: https://developer.android.com/games/pgs/quality
- Terms of service (its data may not be used for advertising): https://developer.android.com/games/pgs/terms
- How players delete their Play Games data: https://support.google.com/googleplay/answer/9130646

**Android Developers**
- Android App Bundle: https://developer.android.com/guide/app-bundle
- 16 KB page sizes: https://developer.android.com/guide/practices/page-sizes
- Icon design specifications: https://developer.android.com/distribute/google-play/resources/icon-design-specifications
- 16 KB and the app bundle explorer (blog): https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html

**Apple**
- App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- User privacy and data use (tracking permission): https://developer.apple.com/app-store/user-privacy-and-data-use/
- If an app asks to track your activity: https://support.apple.com/en-us/102420
- Game Center and privacy: https://www.apple.com/legal/privacy/data/en/game-center/
- App information limits: https://developer.apple.com/help/app-store-connect/reference/app-information
- Version information limits: https://developer.apple.com/help/app-store-connect/reference/platform-version-information

**Others**
- ESRB ratings guide (definitions): https://www.esrb.org/ratings-guide/
- Godot 4.7, exporting for Android: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html
- Godot 4.7, Gradle builds: https://docs.godotengine.org/en/stable/tutorials/export/android_gradle_build.html
- GitHub Pages: https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site
