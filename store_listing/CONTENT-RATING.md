# Content rating: the facts you need to answer truthfully

Rewritten 25 November 2026 for the launch plan (ads, sign-in, internet). Checked against official pages that day.

You fill in the rating questionnaire yourself, in Play Console. It belongs to the rating bodies (IARC and its members such as ESRB and PEGI), and its exact questions can only be seen inside Play Console. So this file does not give you answers to tick. It gives you **the facts about the game**, so that whatever the question is, you can answer it truthfully.

**Two builds, two sets of facts.** Today's test build is offline. The launch build will have ads, sign-in and internet access. The game's *content* (the fighting, the chests, the wheel) is the same in both, and it was checked against the game's own files at build dev369. The facts about ads, internet and sign-in are marked **today** and **launch build**. The launch-build facts describe a plan: check them against the real build before you rely on them.

**Fill in the questionnaire once, now, for today's build. Take it again before the launch build goes onto any test track**, if one of your answers would be different. The internet and sign-in facts are the ones that may change an answer.

**Where:** Play Console > **Monitor and improve > Policy and programs > App content** > **Content rating** > **Start**.

**The steps Google describes:**
1. Enter an email address. The rating bodies use it to write to you. Use [YOUR SUPPORT EMAIL].
2. Choose the category. It is a **game**.
3. Answer the questions. **Save draft** if you want to stop and come back.
4. Read the ratings on the **Summary** page and click **Submit**.

**How long:** 15 to 20 minutes.

**Why it matters:** Google says an app without a rating may be removed, and that wrong answers can get an app removed or suspended. When the game's content or features change, you take the questionnaire again.

Source: https://support.google.com/googleplay/android-developer/answer/9859655 and https://support.google.com/googleplay/android-developer/answer/9859455

---

## The "Contains ads" label is not part of this questionnaire

The words "Contains ads" on a store page come from a separate declaration on the same App content page, called **Ads**.

| Build | Ads declaration |
|---|---|
| Today's test build | **No** |
| The launch build | **Yes**. Change it before that build is uploaded to the closed test. |

Google counts every kind of ad: videos the player chooses to watch, full-screen ads, banners, and ads for your own other games. It says a wrong answer here can get an app suspended.

Source: https://support.google.com/googleplay/android-developer/answer/9859455

---

## The facts, topic by topic

### Violence
- You steer a small cartoon hero and shoot upward at things that fly down toward your base.
- **What you shoot is never a human.** The targets are alien insects, flying junk machines, and creatures of rock and lava, plus their bosses (a giant insect queen, a crane machine, a living volcano).
- **How it looks:** energy bolts, ice, fire, lightning. A destroyed enemy breaks into pieces that tumble and fade. Enemies can be frozen, set alight, shocked or slowed, shown as colour and sparks.
- **No blood. No gore.** No wounds, no bodies left lying.
- **Your own hero can be hit** by goo, lava, rivets and falling debris. A health bar goes down, the edge of the screen flashes red, the phone buzzes. Some heroes are human-looking pilots in armour, the others are a robot, a penguin, a cloaked figure and a dragon-like character. If the hero's health or the base runs out, the fight ends on a results screen titled "BASE LOST". There is no death scene.
- The violence is constant (it is a shooter) but cartoon in style, against fantasy targets.
- Words in the game: "kills" as a counter, an ability named "Execute", one upgrade named "Blood Moon". These are names only. Nothing bloody is shown.

### Fear and horror
- Large insect bosses that lay eggs which hatch into small bugs. One hero is described as "what is left of a pilot" and looks like a hooded figure. One element is called "Dark".
- Nothing is meant to frighten. No jump scares, no horror scenes.

### Language
- No swear words, no crude humour. I searched the game's text.

### Sex and nudity
- None.

### Drugs, alcohol, tobacco
- None. There are medical-sounding names (Med Bay, Field Medic, a "medkit" supply drop, a "poisoned" effect from one boss). Nothing is a drug.

### Gambling with real money
- None. No money goes in, no money or anything of value comes out.

### Ads
- **Today:** none.
- **Launch build:** the game shows ads from Google AdMob. The plan is video ads that the player chooses to watch for an in-game reward, with full-screen ads between activities possibly added later.
- You do not choose the individual ads. You choose a ceiling: AdMob has a setting called **maximum ad content rating** (G, PG, T or MA), for the whole account or per app. Set it to match the rating this questionnaire gives the game, and no higher than **T**. Both stores require ads to suit the app's rating.
- If the questionnaire asks whether the game shows ads, or whether its ads could show things the game itself does not (alcohol, gambling, dating), answer from what you set in AdMob. A ceiling of G or PG, with the sensitive ad categories switched off in AdMob's blocking controls, is how you keep such ads out. No filter is perfect, so look at the ads yourself during the test.

Sources: https://support.google.com/admob/answer/7562142 and https://support.google.com/googleplay/android-developer/answer/9857753

### Talking to other people
- **Today and launch build:** none. No chat, no messages, no friends list, no player names inside the game, no content made by players, no sharing buttons.
- **Launch build, one thing to know:** a player who signs in earns achievements on their platform profile (Google Play Games, or Game Center). Other people may see those achievements there, depending on that player's own profile settings. This happens on the platform, not in the game. The game has no leaderboards and does not ask for a friends list. If either is added later, this answer changes.

### Location
- The game never asks for location and never shows it to anyone.
- **Launch build:** the ad software sees the phone's IP address, from which a rough area such as the country or city can be estimated. That is used for ads. It is not "sharing your location with other users", which is what rating questionnaires ask about.

### Internet
- **Today:** the game does not use the internet at all.
- **Launch build:** the game uses the internet for two things: to load ads, and to talk to the platform's game service for sign-in, cloud save and achievements. The build needs the INTERNET permission. The game still has no browser and no search. Tapping an ad can open the store or a web page outside the game. The privacy policy link opens in the phone's own browser.

### Personal information
- The game itself asks for none: no name, no email, no birthday, no contacts.
- **Today:** nothing leaves the phone.
- **Launch build:** the ad software collects device identifiers, the IP address and how the app is used, for ads. If the player signs in, the platform's game service holds their player ID, saved game and achievements. See DATA-SAFETY.md. If the questionnaire asks whether the app shares users' personal information with third parties, the launch answer is that advertising data goes to the ad provider, and nothing goes to other players.

### Buying things with real money
- **Today and at launch: none.** The in-game currencies are coins and crystals. Both are earned by playing. Purchases with real money are planned for a later version.
- The game has a Season with a premium track. It is unlocked with crystals, not with money, and its rewards are fixed, not random.
- One thing to know before you answer: today the Store page **draws** seven tiles with money prices on them (crystal packs and a speed pack). They cannot be bought. I have asked for these to be taken out of the store build (CHECKLIST.md, "What the builder needs"). If they are still in the build you upload, your answer "no purchases" is still true, but a reviewer could be confused by the price tags. Get them removed.

---

## Three things you must think about honestly

### 1. Chests with random rewards

**What the game does:**
- The Store has three chests: Uncommon, Epic, Legendary.
- A chest gives a **random** reward: coins, upgrade parts, materials, crystals.
- Uncommon and Epic open with a **key** or with **crystals**, and each has one free opening a day. Legendary opens with crystals only.
- Keys and crystals are **earned by playing**. In this version neither can be bought with real money.
- **The odds are shown** on each chest, before you open it. Every tenth opening of an Uncommon or Epic chest gives a guaranteed better reward.
- Rewards stay in the game. They cannot be sold, traded or turned into money.

**How the questionnaire treats this, as far as an official page says:**
- ESRB publishes its definitions. Its label "In-Game Purchases (Includes Random Items)" is for random rewards bought **with real money, or with in-game currency that can itself be bought with real money**. Until crystals are sold, that definition does not describe the game.
- ESRB also says these labels do not change the age rating. They are shown next to it.
- **The day you sell crystals for real money, this changes.** Chests and extra spins are paid with crystals, so they become random items bought (indirectly) with money. You must take the questionnaire again before that version goes out.
- Both stores have their own rule that a game which gives random items from a purchase must show the odds before the purchase. The game already shows them. Keep it that way.

**What to do:** read each question as it is written. If a question asks only about purchases with real money, the true answer today is no. If a question asks about random rewards or "loot boxes" in general, without mentioning money, the true answer is **yes, the game has them, paid with a currency earned in play**. Answer the question that is asked.

Sources: https://www.esrb.org/ratings-guide/ , https://support.google.com/googleplay/android-developer/answer/9858738 , https://developer.apple.com/app-store/review/guidelines/

**Random items, the day crystals are sold (added 5 Dec 2026, the fair-play pack; the lines also sit in legal.gd STORE_LABELS):**
- Recruit Beacons (hero shards) are random too, and can be opened with crystals. With chests and extra spins, they make the
  game one that "Contains in-app purchases, including random items" (Google Play; the IARC label "In-Game Purchases
  (Includes Random Items)"). Put that line in the listing and answer the questionnaire that way.
- Apple (guideline 3.1.1): the odds of each random item must be shown before it is bought. In the game: beacons = the
  Odds button beside OPEN (odds per rarity and per hero, the luck counter, the wanted hero, Marks, the last 100 results);
  chests = the chest's sheet; the spin = under the wheel.
- Belgium treats paid loot boxes as gambling. Where the phone is set to Belgium (nl_BE, fr_BE, de_BE), crystals cannot
  open a beacon or a chest or buy an extra spin; earned beacons, keys and the free spin still work (fair.gd).
- The EU asks that an item priced in a bought currency also shows its real-money price. Every crystal price then shows
  a small "≈ $X" worked out from the best-value crystal pack (fair.gd), as soon as crystals are sold.

### 2. The daily spin wheel

**What the game does:**
- A wheel with eight prizes: coins, upgrade parts, crystals, keys.
- **One free spin a day.** Up to three more spins a day, each costing 30 crystals.
- **Every spin wins something.** There is no empty slice.
- The odds of each slice are written under the wheel.
- No money goes in. Nothing that comes out can be turned into money.
- One honest detail: a paid spin can return less than the 30 crystals it cost. So the player does stake in-game currency on a chance result.

**How the questionnaire treats this, as far as an official page says:**
- ESRB describes "Simulated Gambling" as gambling without betting real cash, a label it says is typically given to imitations of casino gambling. It describes "Gambling Themes" as prominent pictures or activities that people connect with real-world gambling.
- Google's rating page names simulated gambling in the descriptions of age bands above the lowest ones (its examples sit in the 12-and-over bands). So a "yes" here can lift the rating.
- A daily prize wheel is not a casino game. But it is a wheel of chance, and extra spins cost in-game currency. Whether that counts is decided by the wording of the question and its help text, which I could not see.

**What to do:** when you reach the gambling questions, open the help text beside each one and compare it with the facts above. If the wording covers staking virtual currency on a game of chance, say yes. Do not talk yourself into "no" because you would like a lower rating.

**If the answer raises the rating more than you want:** the honest fix is to change the game (for example, make the wheel one free spin a day with no paid spins) and then take the questionnaire again. Never change an answer without changing the game.

Source: https://www.esrb.org/ratings-guide/ and https://support.google.com/googleplay/android-developer/answer/9859655

### 3. Ads that pay out a chest or a spin (launch build)

This one is new with the ads plan, and it is a decision for you and the builder.

If watching a video ad gives a **fixed** reward (say, 20 crystals), there is nothing more to think about. If watching an ad gives a **random** reward (a free chest, an extra spin of the wheel), two things follow:
- AdMob's rule for rewarded ads: a random reward is allowed only if the chance of each reward is shown **before** the ad starts, and every possible reward can be seen.
- It ties the ads to the two mechanics above, which are exactly the ones a rating body looks at.

AdMob's other rules for these ads: the player must clearly choose to watch (a button that says so), the reward must be stated before the ad, the reward must be something inside the game only (never money or anything that can be cashed out), and the player must get what was promised.

My suggestion: give fixed rewards for ads. It is simpler to explain, simpler to rate and simpler to keep within the rules.

Source: https://support.google.com/admob/answer/7313578

---

## What rating to expect

I will not tell you the rating: the questionnaire decides it, and each region's rating body applies its own rules to your answers.

What is likely: the only violence is cartoon shooting at insects, machines and monsters, with no blood. ESRB describes its lowest bands, "Everyone" and "Everyone 10+", as the ones that allow cartoon, fantasy or mild violence. So a rating in the lower bands is the usual outcome for a game like this. The things that could move it are your answers about the chests and about the wheel. Ads and sign-in do not change what the game shows, so by themselves they should not move the age rating, but they may add labels next to it.

If a rating looks wrong to you, Google says you can appeal to the rating body through the link in the certificate email you receive.

---

## Target audience and content

This is a different form on the same App content page. It asks which ages the game is **made for**. That is not the same as the content rating.

**My recommendation: tick 13-15, 16-17 and 18 and over. Tick nothing below 13.**

Why: the game was not designed for young children. It has chests with random rewards, a spin wheel, timers and many systems to read. And at launch it will have ads.

What a younger age would require, in two sentences: if you tick any group under 13, the game must follow Google's Families Policy, which among other things allows only ad software from Google's list of self-certified providers for those players, and any personal information from children must be declared and, where the law requires it, collected only with a parent's consent. Google then reviews the game as a product for children, which is a much stricter review than this game was built for.

Three more things:
- Google says the groups 13-15 and 16-17 may still count as children in some countries.
- **Tell the ad service the truth too.** In AdMob, do not mark the game as made for children. The privacy policy says the game is not directed at children under 13, and all three statements must agree: the store form, the ad service and the policy.
- **The art style needs care.** The heroes are small cartoon characters, and one is a penguin. Google says that if a store listing looks as if it is aimed at children (it names youthful animation and young characters in the pictures) while the app is not made for under-13s, it may reject the app. The fix it offers is to remove those elements from the listing, or to change the target age. So: lead the icon, the feature graphic and the first screenshots with action, bosses and the sci-fi base, not with the cute side. If the form asks whether the listing could appeal to children by accident, answer honestly.

Before you can fill in this form, Play Console wants the ads answer, the app access answer and the privacy policy link to be done.

Source: https://support.google.com/googleplay/android-developer/answer/9867159

---

## The other store has its own questionnaire

This file is about Google Play. The App Store asks its own age-rating questions in its own console. The facts above are the same facts: use them there too. That store's rules add that ads must suit the app's age rating, that full-screen ads must be clearly marked and easy to close, and that players must be able to report an unsuitable ad.

Source: https://developer.apple.com/app-store/review/guidelines/

---

## When to take the questionnaire again

Before you release, on any track, a version that:
- adds internet use, ads or sign-in (the launch build), **if** one of your answers would change
- sells anything for real money (crystals above all)
- gives chests or spins for watching ads
- adds chat, player names, leaderboards, friends or anything players can post
- changes the violence (blood, human enemies)
- changes how the chests or the wheel work
