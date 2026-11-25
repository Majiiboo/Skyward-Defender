# Ads, sign-in, cloud save, achievements and purchases: the plan

Researched on 25 November 2026 from Google, Apple, Godot and the plugins' own pages (links at the end).
Rules and plugin versions change. Every fact has a source tag like [AD3]. Anything I could not check is
marked "NOT CONFIRMED" and listed again in part 7. Every number about time or money that is my own
guess is marked "(estimate)". Nothing was downloaded, installed or run for this plan.

---

## The short version

**What I recommend**

1. **Do not hold the first Google Play release for any of this.** Ship the offline game first.
   Google's ad service only fully approves a game that is already live in a store [AD4].
2. **Cloud save and achievements first, ads second, purchases third.** Cloud save costs nothing, has
   no legal paperwork of its own, and stops the worst review a game can get ("I lost everything").
3. **Ads: rewarded ads only.** The player taps "watch" to get a bonus. No forced ads, no banners, ever.
   Part 4 explains why and lists eight places for them, each with a daily limit.
4. **One plugin per job, each behind one small file of ours** (`ads.gd`, `cloud.gd`,
   `achievements.gd`, written with this plan). If a plugin dies, we swap it without touching the game.
5. **iOS gets the same features later**, with the iOS build itself (see IOS-PLAN.md). The iPhone side
   of Godot plugins is the thin part. I say so plainly in part 1.

**The order of work**

| Step | What | Plugin | Who |
|---|---|---|---|
| 0 | Decide: switch on Android's own backup? One setting, no plugin (part 5.7) | none | You decide, the lead flips it |
| 1 | Android: sign-in, cloud save, achievements | Google Play Games Services for Godot | You set up the console, the lead codes |
| 2 | Android: rewarded ads, the consent message, new privacy text | AdMob (Poing Studios) | You open AdMob, the lead codes |
| 3 | iOS: Game Center achievements, iCloud save, ads | GodotApplePlugins + the same AdMob plugin | After the iOS build works |
| 4 | Purchases: "ads removed" first, crystals after | Godot's Google Play Billing plugin, StoreKit on iOS | Last |

**What only you can do this week** (details in part 2)

1. Get one small website you control. It will hold three things: the privacy policy, a support page,
   and a file called `app-ads.txt`. All three stores and AdMob need it.
2. Open an AdMob account. It is free. Approval is usually within a day, rarely two weeks [AD5].
   Start it now because the later checks (identity, a letter by post) are slow.
3. In the Play Console, set up "Play Games Services" for the game, switch "Saved Games" on, and add
   yourself as a tester. Saved Games can take up to 24 hours to switch on [GP2].
4. Make three decisions (I give my advice with each): Android backup on or off (5.7), the revive ad
   yes or no (4.3), and that the game's privacy text may change to mention ads (3.8).
5. Send the lead the ID numbers these consoles give you (part 2.6). They are not passwords.
   Never send a password or a sign-in code to anyone.

**When could it be live** (all estimates)

- Cloud save and achievements on Android: 2 to 3 weeks after the lead starts (estimate). It can be
  tested before the game is public, so it may even be in the first public version.
- Ads on Android: about 2 to 4 weeks after the game is public on Google Play (estimate). AdMob reviews
  the live game ("typically 2-3 days" [AD4]), and the consent work and a Play update take the rest.
- First money in your bank: later than that. AdMob pays once the balance passes 100 US dollars and
  your address is confirmed by a posted letter, which can take 2 to 3 weeks to arrive [AD5].
- iOS: these features add 1 to 2 weeks to the iOS timeline in IOS-PLAN.md (estimate).

---

## Part 1. The plugins

A plugin is a ready-made add-on that lets the game talk to Google's or Apple's services. The game
stays GDScript. Godot 4.7 itself ships none of these inside the engine. The Godot manual documents
exactly one of them as "first-party": the Google Play Billing plugin [GD1].

### 1.1 The picks at a glance

| Job | My pick | Licence | Latest release | Does it say Godot 4.7? |
|---|---|---|---|---|
| Ads, Android and iOS | "AdMob" by Poing Studios [PL1] | MIT | v5.1.0, 13 Sep 2026 | Yes. Notes say "testing through 4.7.2", with Android files for 4.7.0, 4.7.1 and 4.7.2 |
| Ads, fallback | "godot-admob" by Cengiz [PL2] | MIT | v7.0, 27 May 2026 | Yes. "tested against and supports Godot version 4.7" |
| Play Games sign-in, achievements, saved games | "Google Play Games Services for Godot" [PL3] | MIT | v3.4.0, 20 Jul 2026 | Not named. Says "Godot 4.3+"; built with 4.5.1 |
| Google Play purchases | "GodotGooglePlayBilling" [PL4] | MIT | 3.3.0, 27 Jul 2026 | Not named. Says "Godot 4.2 and above". It is the one in Godot's own 4.7 manual [GD1] |
| Apple: Game Center, iCloud, StoreKit | "GodotApplePlugins" [PL5] | MIT | Automatic builds; newest 21 Oct 2026 | Not named. Its settings file says minimum 4.2 |
| Apple achievements only, fallback | "GameCenterKit" [PL6] | MIT | 1.0.1, Sep 2026 | Yes. "Godot 4.5–4.7" |

Notes on the dates: the release pages of [PL2], [PL3], [PL4] and [PL5] show day and month only. The
years are my reading from the Godot versions each note names. NOT CONFIRMED to the day.

**How sure am I that each works on Godot 4.7.2?**

- AdMob (Poing): fairly sure on Android. The author ships files made for 4.7.2. Medium on iOS: nobody
  has built this game for iOS yet.
- Play Games Services: likely, NOT CONFIRMED. Nothing on its pages names 4.7. Android plugins of this
  kind have kept working across Godot 4.2 to 4.6. Test it first, before any game code depends on it.
- Play Billing: likely. Godot's own 4.7 manual describes it [GD1].
- GodotApplePlugins: likely, NOT CONFIRMED. It is the least proven part of the whole plan.

### 1.2 Ads: "AdMob" by Poing Studios [PL1]

- **Who**: Poing Studios, a small studio. 656 stars and 1,143 changes on GitHub, 18 open problem
  reports (read today).
- **What it wraps**: Google's official Mobile Ads kit. On Android it uses Google's newer "Next-Gen"
  kit (version 1.4.0 in v5.1.0) [PL1][AD15]. On iOS, GoogleMobileAds 13.9.0.
- **Needs**: Godot 4.5 or newer. Android minimum version 24, build version 35. iOS 15 or newer [PL1].
- **How it is installed**:
  1. In Godot's AssetLib, search "AdMob", check the publisher is Poing Studios, download.
  2. Project Settings, Plugins: switch AdMob on. It downloads the Android and iOS parts by itself.
     If that fails: Project, Tools, AdMob Manager, "Download & Install".
  3. Project Settings, Admob, General: switch Android (and later iOS) on. Paste the AdMob App ID.
  4. Android: Project, "Install Android Build Template", and export with the Gradle build. The store
     preset of this game already uses the Gradle build.
  5. iOS: its export step sets up the Xcode project by itself [PL1].
- **How the game talks to it** (outline, from its README and docs):

```gdscript
MobileAds.initialize()                                   # once, after the consent step

var ad: RewardedAd
var cb := RewardedAdLoadCallback.new()
cb.on_ad_loaded = func(loaded: RewardedAd): ad = loaded
cb.on_ad_failed_to_load = func(err: LoadAdError): print(err.message)
RewardedAdLoader.new().load(unit_id, AdRequest.new(), cb)   # load one ahead of time

ad.show(OnUserEarnedRewardListener.new(func(item): pay_the_reward()))   # the reward callback
ad.destroy()                                             # when done, then load the next
```

- A second callback object, `FullScreenContentCallback`, tells us when the ad was closed or failed.
- **Consent** is in the same plugin (Google's "UMP", part 3). The README and the docs spell the calls
  differently (`ConsentInformation.request_consent_info_update(...)` in one,
  `UserMessagingPlatform.consent_information.update(...)` in the other). Check which one the
  installed version has. NOT CONFIRMED.
- **Testing on the PC**: it has "Editor Mock Ads", pretend ads inside the Godot editor [PL1].
- **Its native name** is `PoingGodotAdMob` on both phones. `ads.gd` uses that to know if ads exist.
- **Known problems**:
  - Version 5 (July 2026) was a big rewrite. The code line is young.
  - The Godot Asset Store page shows "The publisher has marked this version as unstable" [PL1].
  - How it shows Apple's tracking question: there is an "IDFA support" page I did not read.
    NOT CONFIRMED.
- **Why not the fallback first?** "godot-admob" [PL2] is good too. One "Admob" node, signals such as
  `rewarded_ad_user_earned_reward`, and it shows Apple's tracking question itself. It has one main
  author and fewer users (119 stars). Keep it as plan B. `ads.gd` hides which one is used.

### 1.3 Play Games: "Google Play Games Services for Godot" [PL3]

- **Who**: its original author still maintains it, inside a community group called
  godot-sdk-integrations. 284 stars, 10 open problem reports.
- **What it wraps**: Google's current kit, "Play Games Services v2" (play-services-games-v2 21.0.0).
- **How it is installed**: copy `addons/GodotPlayGameServices/`, switch the plugin on, export with
  the Gradle build, and type the game's Play Games ID into the Android export preset
  (field `godot_play_game_services/game_id`).
- **How the game talks to it** (read from its source files today):

```gdscript
GodotPlayGameServices.initialize()                 # once at start

var sign := PlayGamesSignInClient.new(); add_child(sign)
sign.user_authenticated.connect(func(ok: bool): ...)
sign.is_authenticated()                            # Play Games signs in by itself at launch
sign.sign_in()                                     # only for a manual button

var ach := PlayGamesAchievementsClient.new(); add_child(ach)
ach.unlock_achievement(id)
ach.set_achievement_steps(id, total_so_far)        # for the ones with a progress bar
ach.show_achievements()                            # Google's own achievements window

var snaps := PlayGamesSnapshotsClient.new(); add_child(snaps)
snaps.game_loaded.connect(func(snapshot): ...)     # null = no cloud save yet
snaps.conflict_emitted.connect(func(conflict): ...)   # both copies arrive
snaps.load_game("main", false)
snaps.save_game("main", "Stage 23", bytes, played_ms, progress_number)
```

- **Known problems** (from its README):
  - Sign-in fails silently when the Google "consent screen" is not published or you are not a tester.
  - A wrong fingerprint or package name gives "DEVELOPER_ERROR". The usual cause: the fingerprint of
    the Play Store signing key was forgotten (part 2.3).
  - The instructions for its calls live inside the code, not on a web page.
  - `save_game` has no place for a cover picture. Google's own checklist asks for one [GP5].
    Whether that matters for a small game is NOT CONFIRMED.

### 1.4 Google Play purchases: "GodotGooglePlayBilling" [PL4]

- **Who**: the same community group. It used to live under the Godot project itself. Godot's 4.7
  manual calls it a "first-party" plugin and explains it [GD1].
- **Why the version matters**: Google retires its billing kits on a timetable. Kit 7 could be used
  for new apps and updates until 31 August 2026 (extension to 1 November 2026). Kit 8 until
  31 August 2027. Kit 9 until 31 August 2028 [GP12]. Plugin 3.3.0 uses kit 9.1.0 [PL4]. Good.
- **How it is installed**: copy `addons/GodotGooglePlayBilling/`, switch it on, Gradle build.
- **How the game talks to it** (from Godot's manual [GD1]):

```gdscript
var billing := BillingClient.new()
billing.connected.connect(_on_connected)
billing.start_connection()
billing.query_product_details(["no_ads"], BillingClient.ProductType.INAPP)   # must come first
billing.purchase("no_ads")                         # the result arrives in a signal
billing.query_purchases(BillingClient.ProductType.INAPP)    # = "restore" on a new phone
billing.acknowledge_purchase(token)                # things kept for ever
billing.consume_purchase(token)                    # things used up, such as crystals
```

- **Known rule**: a purchase that is not acknowledged is refunded after three days [GD1].
- The manual spells one signal two ways (`on_purchase_updated` and `on_purchases_updated`). Check.

### 1.5 Apple: the thin part

There is no official, ready-to-install Apple plugin for Godot 4.7.

- **The official one** [PL7] (Game Center, the old StoreKit, iCloud) is source code only. You build
  it yourself on a Mac for your exact Godot version. Its README shows examples for Godot 4.4. It has
  31 open problem reports and no ready-made downloads. I do not recommend it.
- **My pick: GodotApplePlugins** [PL5].
  - Who: an open-source project on GitHub under the name "xibbon". 120 stars, 231 changes, 4 open
    problem reports. Ready-built files are made automatically on its Releases page.
  - What it covers: Game Center (sign-in, achievements, leaderboards, saved games), StoreKit 2 (the
    current Apple purchase system), iCloud key-value storage, Sign in with Apple.
  - What it does not cover: Apple's tracking question (that comes from the ads plugin).
  - Needs iOS 17 or newer. Its settings file says Godot 4.2 at least.
  - Installed by dragging its folders into `addons/`. Nothing to build.
  - It ships empty stand-ins for Windows. So the same game code runs on the PC and simply does
    nothing there. That suits a Windows workflow.
  - Outline of its calls (from its guides and class pages):

```gdscript
var gc := GameCenterManager.new()
gc.authentication_result.connect(_on_auth)         # Game Center sign-in
gc.authenticate()

# an achievement: set percent_complete (0 to 100) on a GKAchievement, then
GKAchievement.report_achievement([a], func(err): pass)

var kv = NSUbiquitousKeyValueStore.default_store() # iCloud key-value storage (part 5)
kv.set_data(bytes, "main");  var bytes = kv.object_for_key("main")

var store := StoreKitManager.new()                 # purchases
store.request_products(PackedStringArray(["no_ads"]))
store.purchase(product);  store.restore_purchases()
```

  - Known problems: the guides are partly unfinished (the saved-games chapter is half written, with
    small mistakes in the examples). The Game Center and iCloud permissions ("entitlements") must
    be added to the app. With our build-machine route that must be done through Godot's export
    settings. That step is NOT CONFIRMED.
- **Fallback for achievements: GameCenterKit** [PL6]. It names Godot 4.5 to 4.7 and iOS 14 or newer.
  Sign-in, leaderboards and achievements only. "It does not include saved games". Version 1.0.1 is
  marked unstable by its publisher.
- Other purchase plugins are listed in IOS-PLAN.md, part 6.2. I did not inspect them.

---

## Part 2. Accounts and set-up, in order

### 2.1 A website (do this first)

- Why: the privacy policy link, the support link and `app-ads.txt` all need a public address.
- **What app-ads.txt is**: a small text file that tells advertisers "this company is allowed to sell
  the ad space in my game". It protects against fakes [AD3].
- **Where it must be**: at the top of the developer website named in the store listing. Example:
  `https://example.com/app-ads.txt`. On Google Play the site goes in the store listing contact
  details. On the App Store it is the "marketing URL" [AD3].
- **What is in it**: one line that AdMob gives you to copy. It looks like
  `google.com, pub-0000000000000000, DIRECT` with your own number [AD3].
- **Waiting**: AdMob can take "up to 24 hours" to find and check it [AD3].
- A page inside someone else's site (a sub-folder) does not work. The file must sit at the top of
  the address. Google suggests its free "Firebase Hosting" if your site cannot do that [AD3].
- Cost: a domain name is about 10 to 15 US dollars a year (estimate). Free hosting exists.

### 2.2 AdMob (Google's ad service)

1. Sign up at admob.google.com with a Google account. Free. Approval typically takes up to 24
   hours and rarely up to 2 weeks [AD5].
2. Choose "individual". The account type cannot be changed later [AD5].
3. Enter payment details. Without them the account is not ready [AD5].
4. Add the app. Before the game is public, add it as "not yet in a store". Link it to the Play
   listing the day it goes live. Linking starts AdMob's review of the game by itself [AD4].
5. Create the ad units: one "Rewarded" unit for Android now, one for iOS later. A unit is just an
   ID. We can split into one unit per placement later, for better reports.
6. Put the `app-ads.txt` line on your website (2.1).
7. In "Privacy & messaging", create the messages from part 3: European regulations, US states, and
   for iOS the tracking explainer.

Waiting times and money [AD4][AD5]:

- App review: "Reviews typically take 2-3 days". Until then "apps may experience limited ad serving".
- Identity check: asked first. Then a letter with a 6-digit PIN is posted to your address once the
  balance reaches 10 US dollars. It can take 2 to 3 weeks. You have 4 months to type it in.
- Payment: monthly, around the 21st, once the balance is over 100 US dollars.
- Tax forms: asked in the payments area. Which form depends on your country. NOT CONFIRMED.

**Test ads. This rule protects the account.**

- While building, the game must only show Google's test ads. Google publishes fixed test IDs [AD1][AD2]:

| | Android | iOS |
|---|---|---|
| Rewarded | `ca-app-pub-3940256099942544/5224354917` | `ca-app-pub-3940256099942544/1712485313` |
| Interstitial (not used by us) | `ca-app-pub-3940256099942544/1033173712` | `ca-app-pub-3940256099942544/4411468910` |

- Google's warning: "If you click too many ads without being in test mode, you risk your account
  being flagged for invalid activity." [AD1]
- So: never tap a live ad in your own game. Do not ask friends or family to tap ads. `ads.gd` uses
  the test IDs in every build except the store build.
- Your own phone can also be registered in AdMob as a "test device". Then even the store build shows
  test ads on it. New test devices start working "within 15 minutes" to "24 hours" [AD2].

### 2.3 Play Games Services (in the Play Console)

These steps are from Google's set-up page, read today [GP1].

1. Play Console, your game, then **Grow users, Play Games Services, Setup and management,
   Configuration**.
2. Answer "No, my game doesn't use Google APIs". Type the game's name. Create.
3. It asks for an **OAuth consent screen**. That is the Google page that says which app is asking to
   sign in. Follow the link, fill it in, and **publish it**. Google: "Without this step, the public
   audience won't be able to use any of the Play Games Services features."
4. **Add credential**, type "Android". It needs the package name and the **SHA-1 fingerprint**. The
   fingerprint is a short code that identifies the key the game is signed with.
   - For the store version: copy the SHA-1 from the Play Console's own "app signing" page. Google
     re-signs store builds with its key, so this is the one that counts.
   - For builds installed straight from the PC: make a second credential with the fingerprint of
     the key those builds use. Google advises two credentials for this reason.
5. **Testers** tab: add your own Google account. Google: "Remember to add yourself as a tester, or
   the Play Games SDK won't work for your user account." Access starts "within a couple of hours".
6. **Edit properties**, turn **Saved Games** to ON, save. "it may take up to 24 hours" [GP2].
7. Achievements: create them on the Achievements page, one by one or all at once from a zip file
   (part 6). Icons are 512 x 512 [GP4].
8. Before the game goes public: press **Publish** for the Play Games Services project. Google lists
   forgetting this as a common mistake [GP1].

What the lead needs from you: the **Project ID**. It is the long number at the top of the
Configuration page. Cost: nothing beyond the Play developer account.

Good to know: with today's Play Games kit, sign-in happens by itself when the game starts. "Play
Games Services doesn't require a manual Sign in button." Players without a Play Games profile are
asked to make one [GP6]. Google allows delaying that question to a calmer moment, with a line in
the app's Android settings file. I advise after stage 3. Whether the plugin offers that line is
NOT CONFIRMED.

### 2.4 Apple (when the iOS build exists)

1. Membership and app record: see IOS-PLAN.md.
2. On the Apple developer site, open the game's App ID and switch on **Game Center** and **iCloud**
   (key-value storage) [PL5].
3. In App Store Connect, open the app, **Game Center**, add the achievements: a reference name, an
   ID, points, a title, two descriptions (before and after earning) and a picture [AP4].
4. "Achievements must be approved before they are available to players." They are reviewed by
   Apple together with a version of the game [AP4].
5. Add the iOS app in AdMob. Make its rewarded ad unit. Put its App ID in the plugin settings.

The exact clicks for switching Game Center on for a version are NOT CONFIRMED. Apple's page for
that did not load for me.

### 2.5 Payments and tax, before any money can flow

| Money from | What must be set up | Where |
|---|---|---|
| Ads | AdMob payment details, identity check, address PIN, tax form | AdMob, Payments [AD5] |
| Purchases on Google Play | A Google payments profile for selling. NOT CONFIRMED today | Play Console |
| Purchases on the App Store | The Paid Apps Agreement, bank and tax forms | App Store Connect (IOS-PLAN.md 6.1) |

- Ad money is not shared with the app stores. Google Play and Apple take their cut only from
  purchases.
- Google Play's cut: the page I read lists 15% on the first 1 million US dollars a year for
  enrolled developers, and a new fee layout that started on 30 June 2026 in the US, UK and EEA
  [GP13]. The table was hard to read. Treat "15% to 30%" as the range and check the page when
  purchases are built. NOT CONFIRMED in detail.
- Apple's cut: 15% in the Small Business Program (IOS-PLAN.md 6.1).

### 2.6 What to hand to the lead (none of these are secrets)

- The Play Games **Project ID** (a number).
- The AdMob **App ID** for Android, later for iOS (looks like `ca-app-pub-...~...`).
- The **rewarded ad unit IDs** (look like `ca-app-pub-.../...`).
- The Google Play **achievement IDs**, after they are created.
- The address of the privacy policy page.

---

## Part 3. Consent and policy: what changes the day ads go in

Today the game collects nothing. With ads, Google's ad kit sends data from the phone. That brings
legal duties and store forms. This part lists them. It is not legal advice.

### 3.1 Europe, the UK and Switzerland: Google's consent message

- The rule: to show personalised ads to people there, the game must ask for consent with a
  Google-certified consent tool. In force since 16 January 2024 (EEA and UK) and 31 July 2024
  (Switzerland) [AD9].
- Without it: "Only traffic from a certified CMP is eligible for personalized ads." Other traffic
  "may be eligible for non-personalized ads or limited ads" [AD9]. That means less money.
- The easy way: Google's own free tool. You design the message in AdMob, "Privacy & messaging". The
  plugin shows it through Google's "UMP" kit. Google's messages are certified [AD9].
- What the game must do [AD8]:
  1. Ask Google for the consent state at **every start**. "You should request an update of the
     user's consent information at every app launch."
  2. Show the form when Google says it is needed.
  3. Load no ad until Google says ads may be requested.
  4. When Google says so, show a **"Privacy options"** button in Settings so the player can change
     their mind. Google: "add a visible and interactable UI element".

### 3.2 United States: the state privacy laws

- AdMob has a second message type, "US state regulations". It gives players in the listed states a
  way to opt out of the sale or sharing of their data.
- The list on AdMob's page today: California, Colorado, Connecticut, Delaware, Florida, Indiana,
  Iowa, Kentucky, Maryland, Minnesota, Montana, Nebraska, New Hampshire, New Jersey, Oregon, Rhode
  Island, Tennessee, Texas, Utah, Virginia. A "select all" choice adds new states by itself [AD10].
- More states are coming in 2027 according to Google's pages [AD10]. Tick "select all".

### 3.3 iPhone: Apple's tracking question (App Tracking Transparency)

- The rule: "you need to receive the user's permission through the App Tracking Transparency (ATT)
  framework in order to track them or access their device's advertising identifier." [AP1]
- When: any time you choose, but the ad kit only gets the identifier after the question was shown
  and answered yes [AP1]. Google advises waiting for the answer "prior to loading ads" [AD11].
- If the player says no: the identifier "will be all zeros and you may not track them" [AP1]. Ads
  still show. They are less targeted and earn less (estimate).
- Not allowed: locking a feature behind a yes, or paying a reward for a yes [AP1].
- Allowed: a short honest screen of our own before Apple's question [AP1].
- The game also needs a one-line reason text for Apple's box, and a list of ad-network codes in
  the app's settings file. Google's own code is `cstr6suwn9.skadnetwork` [AD11]. The plugin should
  write these. Check it. NOT CONFIRMED.
- My advice: ask once, after stage 3, with one honest sentence first. Never at the first start.

### 3.4 Children

- The game is for 13 and over. In the Play Console, tick only 13-15, 16-17 and 18+.
- A real risk for this game: Google can reject an app that says it is not for children but whose
  listing appeals to them. Its example is "youthful animation or young characters in the graphic
  assets" [GP8]. The chibi heroes are close to that. Keep the store pictures on the action (bugs,
  fights, the base), not on cute close-ups.
- If Google decided children are in the audience, ads would have to follow its Families rules [GP8].
- In AdMob: do **not** mark the game "child-directed". That switch is a legal statement, and "abuse
  of this setting may result in termination of your Google Account" [AD12]. It also turns
  personalised ads off.
- Do set the **maximum ad content rating**. The choices are G, PG, T and MA [AD12]. I advise T
  (teen). Then no adult-themed ads appear in a 13+ game.
- Google's newest ad kit is replacing the two child switches with one "age treatment" setting
  [AD12]. The lead should use whichever the plugin offers.

### 3.5 Google Play forms to change

1. **App content, Ads**: answer yes. "Apps that contain ads show a 'Contains ads' label on their
   store listing." Giving a wrong answer is a policy violation [GP9].
2. **Data safety**: you must list what the ad kit collects, because the form covers "data collected
   and handled through any third-party libraries or SDKs" [GP10]. Google's own list for its ad kit
   [AD13]:
   - the phone's IP address (which gives a rough location),
   - what the player taps and views in ads,
   - performance data (start time, hangs, energy use),
   - the advertising ID and other device identifiers.
   - Purposes: advertising, analytics, fraud prevention. Sent encrypted.
   - That page is for the older ad kit. The newer kit our plugin uses has its own page, which I
     did not read. NOT CONFIRMED that the list is identical.
3. **Advertising ID**: Android 13 and later need a line in the app for the advertising ID. The ad
   kit adds it by itself [GP11]. The Play Console also asks whether the game uses the advertising
   ID. Answer yes, for advertising. (That question was not on the page I read. NOT CONFIRMED.)
4. **Internet permission**: today the export preset has internet switched off. The ad and Play
   Games kits bring their own permission lines. The lead checks the finished build.
5. **Cloud save on that form**: Google says an app need not declare data a user uploads straight
   to their own Google Drive when the app's maker never sees it [GP10]. Play Games saved games
   work like that. Whether Google reads it the same way is NOT CONFIRMED.

### 3.6 Play's own rules for ads [GP7]

- Not allowed: full-screen ads that appear unexpectedly, for example "Ads that appear during game
  play at the beginning of a level".
- Not allowed: full-screen ads "that are not closeable after 15 seconds".
- "This policy does not apply to rewarded ads which are explicitly opted-in by users."
- Our rewarded-only design is on the safe side of every one of these.

### 3.7 Apple forms to change

- **Privacy label**: no longer "no data collected". Google lists what its iOS ad kit collects:
  device ID, advertising data, rough location, product interactions, performance and crash data
  [AD14]. If tracking is used, some of it goes under "Data Used to Track You".
- **Privacy manifest**: the ad kit brings its own since version 11.2.0 [AD14]. Our own manifest
  (Godot's export fields, IOS-PLAN.md 4.3) must then say tracking is on and list the tracking
  web addresses. NOT CONFIRMED which addresses.
- **Age rating**: the questionnaire has an advertising question. The answer becomes yes. What that
  does to the rating is NOT CONFIRMED.

### 3.8 What the privacy policy must say once ads are in

Today's policy can say "nothing leaves your phone". That becomes untrue. The new one needs:

1. That the game shows ads through Google AdMob, and that Google receives: the advertising ID, the
   IP address (rough location), how you interact with ads, and performance data.
2. Why: to show ads, to measure them, to stop fraud. With consent, to personalise them.
3. How to change your choice: the "Privacy options" button in the game, and the phone's own
   settings (reset or delete the advertising ID on Android, the tracking switch on iPhone).
4. A link to Google's own page on how it uses such data.
5. Cloud save: that your progress file is stored in **your own** Google Play Games or iCloud
   account, and that the developer has no server and cannot read it.
6. Achievements and sign-in: handled by Google Play Games or Apple Game Center.
7. That the game is not directed at children under 13.
8. Your rights, how to ask for deletion, and a contact address. Google's form asks "Does your app
   provide a way for users to request deletion of their data?" [GP10]
9. Later: purchases are handled by Google Play or Apple.

The in-game Privacy sheet must change in the same update.

---

## Part 4. Ad design: money without one-star reviews

### 4.1 The rule

**Rewarded ads only. No interstitials. No banners. No ad when the game opens.**

A rewarded ad is one the player chooses: "Watch a short ad, get X". An interstitial is a
full-screen ad the game pushes at the player between screens.

### 4.2 Why no interstitials, in plain words

1. **The store rules leave them almost no legal place in this game.** Not during play, not at the
   start of a level [GP7]. Not when the app opens or closes, and "no more than one interstitial ad
   after every two user actions" [AD7]. What is left is the moment after the end screen. That is
   exactly when the player decides whether to play once more.
2. **They drive players away.** Figures from one public analysis of several casual and mid-core
   games, November 2025 data, measured with Unity's ad-quality tool [X1]:
   - Interstitials: up to about 10% of players gone the next day on Android, and over 15% on iPhone.
   - Rewarded ads: mostly under 2% on Android and under 1% on iPhone.
   - "Interstitial ads consistently drive higher churn than rewarded videos across platforms."
   - The lowest loss was in the mid-core game. It is one consultant's data set, with no sample sizes.
3. **Bad ad moments cost the best players.** A Deloitte study with Google AdMob (10 June 2025,
   7,000 players, five countries) found: "One in 5 gamers surveyed abandon a game due to low-quality
   ad experiences", and repeated disruptive ads push 52% to quit. Heavy players are "among the
   highest spenders" [X2].
4. **Players prefer the choice.** An ad company's claim, repeated by Unity: players prefer rewarded
   ads to interstitials about 4 to 1 [X3]. It is a vendor's figure. Treat it as a hint.
5. **This game is built for rewarded ads.** It has coins, crystals, power tokens, timers and
   refreshes. Each is something a player may gladly watch 30 seconds for.
6. **Fights last 1 to 3 minutes.** A forced ad after each would mean an ad every two minutes.

What interstitials would add: one more income line, usually paid less per view than rewarded ads
(4.6). In a mid-core game that hopes to sell things later, I judge it not worth the reviews.

### 4.3 Where rewarded ads fit

| # | Placement | Where it is offered | What it gives | A day | Wait between |
|---|---|---|---|---|---|
| 1 | double | Win screen | Twice the coins of that fight | 5 | 2 min |
| 2 | revive | The hero or the base falls | Get up once with half health. Once a fight. Standard stages only | 3 | none |
| 3 | refresh | A card pick, after the free refresh | One more refresh, in place of paying run coins. Once a fight | 4 | none |
| 4 | energy | The "Not enough power" box | +15 power tokens | 3 | 30 min |
| 5 | chest | The free Uncommon chest, while its timer runs | Open it now | 2 | 60 min |
| 6 | spin | The Daily Spin, after the free spin | One more spin | 1 | none |
| 7 | patrol | The Patrol collect window | Twice the coins of that collect | 2 | 60 min |
| 8 | crystals | A small tile in the Store | +5 crystals | 3 | 30 min |

And **at most 12 ads a day in total**, whatever the mix. All these numbers are first guesses
(estimates). They live in one table in `ads.gd` and can be tuned in a minute.

Notes on single rows:

- **Revive is your call.** It is usually the best-earning placement in games like this (estimate).
  But you decided that health must not come back for free. An ad is not free, and it is once a
  fight. Still, it softens a loss. Keep it out of Bounties, Trials, Boss Rush and the Daily
  Challenge, where the hardship is the point. If it feels wrong on the phone, drop it. The other
  seven stand without it.
- **The spin**: AdMob allows random rewards if the chances are shown first and every chance is above
  zero [AD6]. The wheel already shows its chances. This ad spin could replace the first paid extra
  spin, which IOS-PLAN.md flagged as a risk with Apple.
- **Crystals**: keep it small. 15 a day at most. Crystals are what you will sell later.
- **Not on daily quests, not on the season pass.** Those stay clean. No "watch to skip a quest".

### 4.4 Rules that keep it fair (and inside AdMob's policy)

1. **Always say what you get before the ad.** AdMob requires "clear, accurate and conspicuous
   disclosure of the action(s) required and reward(s) offered", and the ad may only start after the
   player "affirmatively and unambiguously opts in" [AD6]. One button: "Watch: x2 coins".
2. **Pay only when the ad kit says "reward earned".** If the player closes early: no reward, no
   penalty, and the offer stays.
3. **Never during a running fight.** The in-fight offers (revive, refresh) come when the game is
   already stopped.
4. **No offers in the first session.** Start after stage 5 is cleared, when the free stages end.
5. **A refused offer costs nothing.** AdMob: skipping "must not impede or interfere with the normal
   usage" [AD6]. No nagging pop-ups. The offer is a button, not a window that opens by itself.
6. **Rewards stay inside the game.** Never money, gift cards or anything that can be passed on [AD6].

### 4.5 No connection, no ad

- The game must stay fully playable offline. It does: the ad code is asked "can you show one?" and
  answers no.
- **When there is no connection or no ad is ready: hide the offer.** No grey dead button, no error
  message. The normal way stays (pay run coins for a refresh, wait for the chest, buy power with
  crystals).
- One ad is loaded ahead of time, so a tap starts it at once. After each ad the next one loads.
- If an ad fails after the tap (rare): nothing is counted, nothing is paid, the offer stays. A small
  line "No ad right now" is enough.

### 4.6 What it may earn (estimates only)

- Ad income is counted per 1,000 ads watched. Public vendor reports for 2026 disagree, so read
  these as rough ranges [X4]:
  - United States, rewarded video: about 10 to 25 US dollars per 1,000 views. iPhone is at the
    upper end. One source quotes about 16 on Android and 20 on iPhone.
  - United States, interstitial: about 5 to 15 US dollars per 1,000.
  - Most other countries pay much less. Western Europe and Japan are below the US. Countries such
    as India and Brazil are often a small fraction of it. (From memory. NOT CONFIRMED today.)
- A feel for scale: 1,000 daily players in the US who each watch 2 ads are 2,000 views a day. That
  is about 20 to 50 US dollars a day (estimate). The same players elsewhere: a few dollars.
- A new, small game also gets fewer and cheaper ads at first. Do not plan spending on this money.

### 4.7 The "ads removed" purchase

- With no forced ads there is nothing to remove in the usual sense. So sell it as a **pass**: every
  bonus above is claimed with one tap and **no ad**, with the same daily limits.
- Bought once, kept for ever, restored on a new phone. Price idea: 4.99 to 7.99 US dollars
  (estimate).
- It should be the first purchase we build. One product, simple to test, and liked by players.
- It works offline. The save remembers it (`"no_ads": true`), and the store is asked again whenever
  there is a connection. `ads.gd` already knows this switch.
- Players who own it never see the consent message for ads or Apple's tracking question, because no
  ad is ever loaded for them.

---

## Part 5. Cloud save design

### 5.1 The idea in four sentences

The whole progress is one small file on the phone (5 to 30 KB). The phone's file stays the master.
A copy is kept in the player's own Google or Apple account. The copy is only used when a phone
starts with less progress than the cloud has.

### 5.2 Where the copy lives

| | Android | iPhone |
|---|---|---|
| Service | Play Games Services "Saved Games" | iCloud key-value storage |
| Whose account | The player's Google account (Play Games profile) | The player's Apple account (iCloud) |
| Size limit | "each saved game file has a maximum size of 3 MB" [GP3] | 1 MB in total, 1 MB for one entry, 1,024 entries [PL5] |
| Our file | under 1% of the limit | about 3% of the limit |
| Offline | "can still read and write ... when the player's device is offline", synced later [GP3] | Kept on the phone and synced later (NOT CONFIRMED on Apple's page) |
| Sign-in | Automatic at start [GP6] | None needed. It uses the phone's Apple account |

**Which Apple service is "the right one" today?** There are three, and the answer has two parts.

1. **GameSave** is Apple's new answer, new in iOS 26. It "uses iCloud Drive to synchronize your
   application's save data across devices" and "handles common save syncing scenarios like conflict
   resolution and offline play" [AP3]. Apple's design guide mentions it for games (read in a search
   summary only). But it needs iOS 26 or newer, and no Godot plugin I found offers it. Not usable
   for us today.
2. **GameKit saved games** is the older way. Still current. The player "must have an iCloud account
   and enable iCloud Drive" [AP2]. Our Apple plugin has it, half documented. This is plan B.
3. **iCloud key-value storage** is the simplest. One entry holds our whole file. Our plugin has it,
   fully documented with an example [PL5]. **This is my pick for this game today.** Apple means it
   for small data, and 30 KB is small.

Look at GameSave again in a year.

### 5.3 When to send the save up

1. After every finished fight (win or loss), once the save is written.
2. When the game goes to the background. The game already has a hook for that moment (`AppGuard`).
3. Not more often than every few minutes otherwise. Google: "keep the frequency to once every few
   minutes, not on every button click" [GP5].
4. Only if the save changed since the last upload.

### 5.4 When to fetch the cloud copy

1. At the very first start after installing.
2. Right after sign-in succeeds.
3. At every start, quietly. If the cloud copy is the same or older, nothing happens.

### 5.5 The rule when the two copies differ

Two numbers are compared:

- **Progress score**: stages cleared, hero levels and pilot XP rolled into one number. All three only
  ever go up while playing.
- **Saved time**: when that copy was last written (a new entry in the save, `saved_at`).

| Situation | What happens |
|---|---|
| Nothing in the cloud | Keep the phone's save and send it up. |
| The phone is new: no stage cleared, no XP | Take the cloud copy. Nothing is lost. |
| The phone is at least as far **and** at least as new | Keep the phone's save and send it up. The everyday case. |
| The cloud is further **and** newer | Take the cloud copy. The player went on playing on another device. |
| One is further, the other is newer, or a time is missing | **Ask the player.** |

The question shows both copies in one line each ("This phone: Stage 23, saved today 14:05" and
"Cloud: Stage 31, saved two days ago"), with two equal buttons. No timer, no default.

**Never destroy quietly.** Before a cloud copy replaces the phone's save, the phone's save is copied
to a spare file (`skybound_save.before_cloud.json`) and kept. The game's existing backup
(`skybound_save.bak`) stays as it is. So the worst case can always be undone by hand.

Google asks for the same care: "your game shouldn't automatically overwrite any data" and
recommends showing both copies "so the player can make an informed decision" [GP3].

This rule is written and ready in `cloud.gd` (the function `choose`). It is not connected yet.

### 5.6 No connection

- Nothing changes for the player. The phone's file is the master.
- Uploads wait. Both services send later by themselves once there is a connection.
- No sign-in, or the player refuses a Play Games profile: the game works as today, with no cloud.
  Settings can show one line: "Cloud save: off. Sign in to Play Games to protect your progress."

### 5.7 A free safety net on Android: the phone's own backup

- Android has "Auto Backup". It copies an app's files to the user's Google Drive, up to 25 MB, about
  nightly. It puts them back "whenever the app is installed", also on a new phone set up from a
  backup [GP14]. It costs nothing and needs no plugin.
- **In this project it is switched off today** (`user_data_backup/allow=false` in both Android
  export presets). Godot describes the switch: "allows the application to participate in the backup
  and restore infrastructure" [GD2].
- It is no substitute for real cloud save. It only runs when the phone is idle on Wi-Fi, it only
  restores at install time, and it knows nothing about two devices.
- My advice: switch it on in the same update as cloud save, not before. Then the rule in 5.5 already
  handles a restored old save. Your decision.
- iPhones restore app files from the phone's own backup in a similar way. Whether Godot's save
  folder is part of it is NOT CONFIRMED.

### 5.8 Moving between Android and iPhone

**Not possible with these saves alone.** The Android copy is in Google's account and the iPhone copy
in Apple's. They cannot read each other. Google says the same: for progress "across Android, iOS,
and web, use Sign in with Google" together with your own account system [GP6]. That means running
a server. It costs money and brings real privacy duties.

Options for later, if players ask:

1. A small server with Sign in with Google and Sign in with Apple. Proper, but a project of its own.
2. A "move my save" button that hands the save file to the phone's share menu. No server. Clumsy.

For 1.0, say it honestly on the store page: progress is saved per platform.

---

## Part 6. Achievements

### 6.1 The limits of the two stores

| | Google Play Games | Apple Game Center |
|---|---|---|
| How many | Up to 400. At least 10 visible ones [GP4][GP5] | Up to 100 [AP4] |
| Early ones | At least 4 that anyone earns in the first hour [GP5] | no rule found |
| Points | 5 to 200 each, in steps of 5. At most 2,000 in total [GP4] | At most 100 each, 1,000 in total [AP4] |
| With a progress bar | "Incremental": up to 10,000 steps [GP4] | Any achievement can show a percentage |
| Texts | Name up to 100 letters, description up to 500 [GP4] | Title, plus one description before and one after earning [AP4] |
| Picture | 512 x 512, PNG or JPEG. One picture. Google greys it while locked [GP4] | 1024 x 1024, PNG or JPEG, RGB [AP4] |
| After going live | Cannot be deleted. Type and hidden-or-not are fixed [GP4] | "can't be deleted and the point value can't be changed" [AP4] |

Google's own advice [GP5]: do not hand out more than one in the first five minutes, avoid ones that
depend on luck, make the long ones take at least ten sessions, and use colourful pictures.

So: **one list for both stores**. Each entry is worth at most 100 points in steps of 5, and the list
totals 790, which leaves 210 Apple points for future planets and heroes. Pictures: Luna paints each
once at 1024 x 1024. We shrink it to 512 for Google. That is a Luna brief of 30 small pictures.

### 6.2 The thirty

"Bar" = the store shows progress toward it.

| # | Name | How to earn it | Bar | Points |
|---|---|---|---|---|
| 1 | First Light | Win your first fight | | 5 |
| 2 | Boss Down | Defeat your first boss | | 10 |
| 3 | Something New | Take an evolution in a fight | | 10 |
| 4 | Pest Control | Destroy 500 enemies | yes | 10 |
| 5 | Hive World Secured | Clear every stage of the Hive World | | 15 |
| 6 | Scrap Belt Secured | Clear every stage of the Scrap Belt | | 20 |
| 7 | Magma World Secured | Clear every stage of the Magma World | | 25 |
| 8 | Crystal World Secured | Clear every stage of the Crystal World | | 30 |
| 9 | Plasma Storm Secured | Clear every stage of the Plasma Storm | | 40 |
| 10 | Sky Defender | Clear the Sentinel World: all 60 stages | | 60 |
| 11 | Untouchable | Win 10 stages without taking damage | yes | 25 |
| 12 | Rising Star | Earn 90 stars | yes | 25 |
| 13 | Every Last Star | Earn all 180 stars | yes | 50 |
| 14 | Elite Wings | Clear Elite stage 10 | | 30 |
| 15 | Wingmates | Own 3 heroes | | 15 |
| 16 | Full Squadron | Own all six heroes | yes | 40 |
| 17 | Living Legend | Raise any hero to Legendary | | 40 |
| 18 | Shape Shifter | Take 25 evolutions | yes | 20 |
| 19 | Triple Threat | Take 3 evolutions in one fight | | 20 |
| 20 | Stronger Together | Take a bond in a fight | | 10 |
| 21 | Stacked Deck | Pick 500 power cards | yes | 20 |
| 22 | Bounty Hunter | Win 10 stage bounties | yes | 25 |
| 23 | Hold the Line | Survive 20 waves in Horde | | 30 |
| 24 | Rush Hour | Win a Boss Rush | | 25 |
| 25 | Expedition Leader | Win an Expedition | | 20 |
| 26 | Stargazer | Chart a full constellation (10 stars of the star map) | yes | 20 |
| 27 | Sky Chart | Chart all four constellations | yes | 50 |
| 28 | Exterminator | Destroy 10,000 enemies | yes | 40 |
| 29 | Giant Slayer | Defeat 25 planet bosses | yes | 30 |
| 30 | Fortress | Raise a base building to level 10 | | 30 |

- The first four are the "first hour" ones Google asks for. Only number 1 comes in the first minutes.
- None depends on luck. All can still be earned whatever the player chose earlier.
- The numbers (500, 10,000, 25 and so on) are first guesses (estimates). Fix them before going live.
  Afterwards they are hard to change.
- Four of them need small new counters in the fight code (evolutions, bonds, the most evolutions in
  one fight, Boss Rush wins). The list and these notes are in `achievements.gd`.
- Later ideas, kept out on purpose: one or two hidden surprises, a "no ability used" win, a
  collection-book one, hero-specific ones.
- Google keeps achievements earned offline and sends them later [GP4]. For Apple that is
  NOT CONFIRMED, so the game should also remember what it has reported and try again.

---

## Part 7. What I could not confirm

1. That the Play Games plugin and GodotApplePlugins run on Godot 4.7.2. Neither names 4.7.
2. The years of some release dates (pages show day and month only).
3. Which of two spellings the AdMob plugin's consent calls use, and how it triggers Apple's
   tracking question.
4. That the AdMob plugin writes the iOS settings lines (reason text, ad-network codes) by itself.
5. How Game Center and iCloud permissions are added to the app through Godot's export settings
   alone, without opening Xcode.
6. The exact clicks to switch Game Center on for a game version (Apple's page did not load).
7. The iCloud key-value limits from Apple's own page (it did not load). The numbers come from the
   plugin's guide and match long-standing Apple documentation.
8. Whether iCloud key-value storage needs "iCloud Drive" switched on by the player.
9. That the Play Games checklist item about a cover picture matters for a small game.
10. Google's data list for the **newer** ad kit, and the exact Data safety answers for Play Games
    saved games.
11. The Play Console's advertising-ID question (not on the page I read).
12. Which tax form AdMob asks for, and Google Play's payments profile steps for selling.
13. Google Play's current fee table in detail (the page changed in 2026 and was hard to read).
14. What the advertising answer does to Apple's age rating.
15. Ad income figures. They come from vendor blogs that disagree. Per-country numbers outside the US
    are from memory.
16. Whether an iPhone backup includes Godot's save folder.
17. The three new GDScript files were not run or checked by Godot (nothing was run for this plan).
    They use only plain language features. The lead should run the smoke test once.
18. From memory, not checked today: the Play developer account fee, Google's rule about a tester
    group before a first public release, and the test App IDs for AdMob.
19. Read only as search summaries of the official pages, not the pages themselves: AdMob's sign-up
    and payment figures [AD5], the list of US states [AD10], and Apple's point limits and picture
    size for achievements (the second link of [AP4]). Check them on the live pages before relying
    on a number.
20. Whether Apple keeps achievements earned offline and sends them later.

---

## Part 8. Sources (all read on 25 November 2026)

Google AdMob and Google's ad kit (official)

- [AD1] Test ads, Android: https://developers.google.com/admob/android/test-ads
- [AD2] Test ads, iOS: https://developers.google.com/admob/ios/test-ads
- [AD3] app-ads.txt: https://support.google.com/admob/answer/9363762
- [AD4] App readiness: https://support.google.com/admob/answer/10564477
- [AD5] Getting started, payments, thresholds, PIN: https://support.google.com/admob/answer/15948559 , https://support.google.com/admob/answer/2772208 , https://support.google.com/admob/answer/2772302
- [AD6] Rewarded ads policy: https://support.google.com/admob/answer/7313578
- [AD7] Disallowed and recommended interstitial placements: https://support.google.com/admob/answer/6201362 , https://support.google.com/admob/answer/6201350
- [AD8] Consent kit (UMP), Android: https://developers.google.com/admob/android/privacy
- [AD9] Certified consent tool requirement: https://support.google.com/admob/answer/13554116
- [AD10] US state regulations messages: https://support.google.com/admob/answer/10862202 and https://support.google.com/admob/answer/14126918
- [AD11] iOS privacy strategies (tracking question): https://developers.google.com/admob/ios/privacy/strategies
- [AD12] Targeting: child-directed, age of consent, ad content rating: https://developers.google.com/admob/android/targeting
- [AD13] Data the Android ad kit collects (for Play's form): https://developers.google.com/admob/android/privacy/play-data-disclosure
- [AD14] Data the iOS ad kit collects (for Apple's label): https://developers.google.com/admob/ios/privacy/data-disclosure
- [AD15] Next-Gen ad kit for Android: https://developers.google.com/admob/android/next-gen

Google Play and Android (official)

- [GP1] Set up Play Games Services: https://developer.android.com/games/pgs/console/setup
- [GP2] Enable features (Saved Games): https://developer.android.com/games/pgs/console/enable-features
- [GP3] Saved games: https://developer.android.com/games/pgs/savedgames
- [GP4] Achievements: https://developer.android.com/games/pgs/achievements and https://developer.android.com/games/pgs/integrate-achievements
- [GP5] Quality checklist: https://developer.android.com/games/pgs/quality
- [GP6] Platform authentication (sign-in): https://developer.android.com/games/pgs/signin
- [GP7] Play ads policy: https://support.google.com/googleplay/android-developer/answer/9857753
- [GP8] Target audience and content: https://support.google.com/googleplay/android-developer/answer/9867159
- [GP9] Prepare your app for review (ads declaration): https://support.google.com/googleplay/android-developer/answer/9859455
- [GP10] Data safety form: https://support.google.com/googleplay/android-developer/answer/10787469
- [GP11] Advertising ID: https://support.google.com/googleplay/android-developer/answer/6048248
- [GP12] Billing kit timetable: https://developer.android.com/google/play/billing/deprecation-faq
- [GP13] Service fees: https://support.google.com/googleplay/android-developer/answer/112622
- [GP14] Auto Backup: https://developer.android.com/identity/data/autobackup

Apple (official)

- [AP1] User privacy and data use (tracking question): https://developer.apple.com/app-store/user-privacy-and-data-use/
- [AP2] GameKit saved games: https://developer.apple.com/documentation/gamekit/saving-the-player-s-game-data-to-an-icloud-account
- [AP3] GameSave: https://developer.apple.com/documentation/gamesave
- [AP4] Game Center achievements: https://developer.apple.com/help/app-store-connect/configure-game-center/manage-achievements/ and https://developer.apple.com/help/app-store-connect/reference/game-center/achievements/
- [AP5] iCloud key-value storage (did not load for me): https://developer.apple.com/documentation/foundation/nsubiquitouskeyvaluestore

Godot (official)

- [GD1] Android in-app purchases, 4.7 manual: https://docs.godotengine.org/en/stable/tutorials/platform/android/android_in_app_purchases.html
- [GD2] Android export options: https://docs.godotengine.org/en/stable/classes/class_editorexportplatformandroid.html

The plugins

- [PL1] AdMob by Poing Studios: https://github.com/poingstudios/godot-admob-plugin , releases https://github.com/poingstudios/godot-admob-plugin/releases , docs https://poingstudios.github.io/godot-admob-plugin/latest , Asset Store https://store.godotengine.org/asset/poingstudios/admob/ , Asset Library https://www.godotengine.org/asset-library/asset/2063
- [PL2] godot-admob: https://github.com/godot-mobile-plugins/godot-admob , Asset Library https://godotengine.org/asset-library/asset/2548 (Android) and https://godotengine.org/asset-library/asset/3178 (iOS)
- [PL3] Google Play Games Services for Godot: https://github.com/godot-sdk-integrations/godot-play-game-services , Asset Library https://www.godotengine.org/asset-library/asset/2440
- [PL4] GodotGooglePlayBilling: https://github.com/godot-sdk-integrations/godot-google-play-billing , docs https://godot-sdk-integrations.github.io/godot-google-play-billing
- [PL5] GodotApplePlugins: https://github.com/xibbon/GodotApplePlugins , class pages https://xibbon.github.io/GodotApplePlugins/index.html , Asset Library https://godotengine.org/asset-library/asset/4552
- [PL6] GameCenterKit: https://store.godotengine.org/asset/keremvatandas/gamecenterkit/ , https://github.com/keremvatandas/godot-ios-gamecenter
- [PL7] Official Godot iOS plugins (source only): https://github.com/godotengine/godot-ios-plugins

Other public sources (not official; used only where marked)

- [X1] PocketGamer.biz, 24 March 2026, ad quality and player churn: https://www.pocketgamer.biz/what-our-data-reveals-about-ad-quality-and-player-churn-in-mobile-games/
- [X2] Deloitte with Google AdMob, 10 June 2025: https://www.deloitte.com/us/en/about/press-room/deloitte-improve-mobile-game-advertising.html
- [X3] Unity blog on rewarded ads and retention: https://unity.com/blog/understanding-the-impact-of-rewarded-ads-on-iap-retention-and-engagement
- [X4] Ad income estimates (vendor blogs, they disagree): https://blog.playio.co/mobile-game-ecpm-benchmarks-2026 , https://tenjin.com/blog/ad-mon-gaming-2026/ , https://appodeal.com/the-mobile-ecpm-report-updated-q4-2024-view
