# Data safety form: the answers, question by question

Rewritten 25 November 2026. Checked against Google's own pages that day.

**Where:** Play Console > **Monitor and improve > Policy and programs > App content**. Find **Data safety** and click **Start** (later: **Manage**).

There are two sets of answers in this file, because there will be two builds:

| Build | What it does | Which answers |
|---|---|---|
| **Today's test build** | Offline. No ads, no sign-in, no internet. | **Part 2** (short, at the end). Use these now. |
| **The launch build** | Ads from Google AdMob, sign-in with Google Play Games for cloud save and achievements, internet. | **Part 1.** Switch to these **before** that build is uploaded to any track except internal testing. |

**Why the timing matters.** Google keeps one form per app, and says it must cover every version that is being distributed at that moment, on every track. So the form changes when the first build with ads or sign-in goes onto the closed test track, not when the game goes public.

**Google's two words.** "Collect" means the app, or any software built into it, sends data off the phone. "Share" means collected data is passed on to another company. Data that only stays on the phone is neither.

Sources: https://support.google.com/googleplay/android-developer/answer/10787469 (the form) and https://support.google.com/googleplay/android-developer/answer/10144311 (it must match the privacy policy)

---

# Part 1. The launch build: ads and Play Games sign-in

## Where these answers come from

You are answering for software you did not write, so the answers come from what Google publishes about it:
- **Google's ad software (the Google Mobile Ads SDK, used by AdMob):** https://developers.google.com/admob/android/privacy/play-data-disclosure
  Google says this software automatically collects and shares, for advertising, analytics and fraud prevention: the IP address (which may be used to estimate general location), user product interactions (app launches, taps, video views), diagnostic information (launch time, hang rate, energy use), and device and account identifiers (the Android advertising ID, the app set ID and, where applicable, other identifiers of accounts signed in on the device). It says all of it is encrypted in transit.
- **Play Games Services:** https://developer.android.com/games/pgs/data-collection
  Google says this software automatically collects the player's gamer identity (gamer name, avatar) and analytics and diagnostics data, and, depending on which features the game uses, achievements and saved-game progress. It says the data is encrypted in transit and that players can delete it through their Play Games profile.

Two warnings from those pages:
- Google says the lists are for the **latest version** of each piece of software, and that **you alone are responsible** for your answers.
- The lists cover Google's software only. **Ask the builder for the exact list of software built into the launch build**, with version numbers. The game engine has no ads or Play Games support of its own, so the builder adds plug-ins. If a plug-in brings anything else along (another ad company, "mediation", an analytics or crash tool), the answers below are incomplete.

## Screen 1: Overview
Read it. Click **Next**.

## Screen 2: Data collection and security

| Question | Answer | Why |
|---|---|---|
| Does your app collect or share any of the required user data types? | **Yes** | The ad software and Play Games send data off the phone. |
| Is all of the user data collected by your app encrypted in transit? | **Yes** | Google states this for both. Only true while no other data-sending software is in the build. |
| Account creation (which ways of creating an account the app supports) | **My app does not allow users to create an account** | The game has no accounts of its own. Players sign in with a Play Games profile they already have. See the note below. |
| Do you provide a way for users to request that their data is deleted? | **Yes**, and paste `[YOUR PRIVACY POLICY URL]#delete` | That link opens the "how to delete it" section of the privacy policy, which names the game, explains each kind of data and gives the email address. |

**Note on the account question: this one is a judgment.** Google defines an app account as an identity that the developer provides to its users. This game provides none: the identity is the player's own Play Games profile, held by Google. That is why I read the true answer as "does not allow users to create an account". But I could not see the question's own help text, and Google's page does not mention Play Games at all. If the help text beside the question says that signing in with a Google or Play Games account counts, choose the sign-in option it names (I remember one called "OAuth") and paste the same `#delete` address into the "delete account" field. The address was written to satisfy that case too.

## Screen 3: Data types

Tick exactly these six. Tick nothing else.

| Group | Data type to tick | Because of |
|---|---|---|
| Location | **Approximate location** | Ads: the IP address may be used to estimate general location. Google's form says locations worked out from an IP address must be declared. |
| Personal info | **User IDs** | Play Games: the player's ID and gamer name. |
| App activity | **App interactions** | Ads: app launches, taps, video views. |
| App activity | **Other actions** | Play Games: achievements and saved game progress. Google's own definition of "Other actions" names gameplay. |
| App info and performance | **Diagnostics** | Ads and Play Games: launch time, hang rate, energy use, diagnostics. |
| Device or other IDs | **Device or other IDs** | Ads: the advertising ID and the app set ID. |

**Do not tick:** precise location, name, email address, address, phone number, any financial info, health, messages, photos and videos, audio, files, calendar, contacts, in-app search history, installed apps, other user-generated content, web browsing, crash logs. The game and this software do not send them.

## Screen 4: Data usage and handling

For each ticked type the form asks the same four things. Here are the answers.

### The four types that come from the ad software

Approximate location, App interactions, Diagnostics, Device or other IDs.

| Question | Answer |
|---|---|
| Is this data collected, shared, or both? | **Both.** Google's page says its ad software collects and shares it. |
| Is this data processed ephemerally? | **No.** |
| Is this data required, or can users choose whether it's collected? | **Required** (users cannot turn it off). |
| Why is this data collected? | **Advertising or marketing**, **Analytics**, **Fraud prevention, security, and compliance**. (The Play Games diagnostics fall under Analytics too: Google says it uses them to improve its software.) |
| Why is this data shared? | **Advertising or marketing**, **Analytics**, **Fraud prevention, security, and compliance**. |

About "Required" for Device or other IDs: Google's page says collection of the advertising ID is optional, because a user can delete it. It does not say that of the app set ID. Google's form says to answer "required" if any version requires the data. "Required" is the answer that cannot turn out to be an understatement.

### The two types that come from Play Games

User IDs, Other actions.

| Question | Answer |
|---|---|
| Is this data collected, shared, or both? | **Collected only.** It goes to Google to be stored under the player's own account, for the player. It is not passed to another company. |
| Is this data processed ephemerally? | **No.** |
| Is this data required, or can users choose whether it's collected? | **Users can choose.** It only happens if the player signs in. This must stay true: the game must be fully playable signed out. |
| Why is this data collected? | **App functionality.** For User IDs also **Account management**. |

"Collected only" is my reading of Google's definitions (handing data to the service that stores it for the user is not "sharing"). Google's Play Games page describes how the data moves but does not tell you which box to tick.

## Screen 5: Store listing preview
Check that the preview shows: data shared for advertising (location, app activity, app info and performance, device IDs), data collected (the same, plus personal info), encrypted in transit, and that deletion can be requested. Then **Submit**.

## What players will then see on the store page
A "Data safety" box that says the game shares and collects data, with the types above. That is normal for a game with ads. It must not say "no data collected" once the launch build is out.

## Three related declarations on the same App content page

Change these at the same moment as this form:

| Declaration | Launch build answer |
|---|---|
| **Ads** | **Yes**, the app contains ads. |
| **Advertising ID** | **Yes**, the app uses an advertising ID. If it asks why: advertising or marketing, analytics, fraud prevention. (I could not find Google's page with the exact wording of this question.) |
| **Privacy policy** | The address stays the same. The page behind it must already describe ads and sign-in, which the policy in this folder does. |

## When you must come back to Part 1

Redo the form **before** you release a version that:
- sells anything for real money. Purchases add **Financial info > Purchase history**. Check what Google publishes about its billing software first.
- adds another ad company or ad "mediation"
- adds analytics, crash reporting or a server of your own
- adds leaderboards, friends or anything players can post
- asks for location or any other new permission
- updates the ad software or Play Games software to a version whose published list has changed

---

# Part 2. Today's offline test build

Use these answers while the only build on your tracks is the offline one.

**Why you must fill the form in at all:** Google says every developer has to complete it and give a privacy policy link, also when the app collects no user data. It is needed for the closed test already. Only the internal test track is exempt.

**How long:** about 5 minutes.

| Screen | Question | Answer | Why |
|---|---|---|---|
| 2 | Does your app collect or share any of the required user data types? | **No** | The build has no internet permission. Nothing can leave the phone. The save file stays on the phone, which Google says does not count as collecting. |
| 3 and 4 | (skipped) | | With "No", Google's page says you simply go on. |
| 5 | Store listing preview | **Submit** | It should show that no data is collected and none is shared. |

If Play Console shows more questions after "No", the true answers for this build are:

| If it asks | Answer |
|---|---|
| Is all of the user data collected by your app encrypted in transit? | Not applicable: nothing is sent. If it forces a Yes or No, go back and check the first answer is "No". |
| Account creation | The app does not let users create an account. |
| Do you provide a way for users to request that their data is deleted? | Not applicable: nothing is held. Players delete their save by uninstalling the game. |

For this build the other declarations are: **Ads: No. Advertising ID: No.**

Two notes that hold for both builds:
- **Crash statistics in Play Console are not "collected by the game".** They come from Android and Google Play, from people who agreed to share diagnostics. Google's definition of "collect" is about what your app, and the software inside it, sends off the phone.
- **The vibration permission is not data.** It has no place in this form.

---

# What I could not confirm

1. **The exact wording of the account and deletion questions.** Google's help pages describe them but do not print them. The wording above is how I remember them.
2. **Whether Play Games sign-in counts as "creating an account".** See the note under Screen 2.
3. **Whether Play Games data is "shared" or only "collected".** My reading is "collected only".
4. **Which box Google wants for the gamer picture (avatar)** that Play Games handles. I left it out: it is a picture the player chose in Play Games, not something the game sends.
5. **Whether the form asks anything more after "No"** (Part 2).

When in doubt between two answers, choose the one that declares more. Declaring a little too much does no harm that I know of. Declaring too little is what Google acts on: its page says wrong answers can lead to enforcement.
