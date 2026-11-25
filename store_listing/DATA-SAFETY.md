# Data safety form: the answers, question by question

Checked against Google's own help page on 25 November 2026:
https://support.google.com/googleplay/android-developer/answer/10787469

**Where:** Play Console > **Monitor and improve > Policy and programs > App content**. Find **Data safety** and click **Start**.

**Why you must do it even though the game collects nothing:** Google says every developer has to complete the form and give a privacy policy link, also when the app collects no user data. It is needed for the closed test already, not only for the public release. Only the internal test track is exempt.

**How long:** about 5 minutes.

---

## The two words Google uses

- **Collect** means: the app sends data off the phone. Data that is only handled on the phone and never leaves it does not count as collected.
- **Share** means: data that was collected is passed on to someone else.

The game never sends anything off the phone. It has no internet permission. So by Google's own definitions it collects nothing and shares nothing. The save file with your progress stays on the phone, which is exactly the case Google says does not count.

---

## The form, screen by screen

### Screen 1: Overview
Read it. Click **Next**.

### Screen 2: Data collection and security

| Question | Answer | Why |
|---|---|---|
| Does your app collect or share any of the required user data types? | **No** | Nothing leaves the phone. |

With "No", Google's help page says you simply go on. The questions about encryption and about deleting data are for apps that answered "Yes".

If Play Console shows you more questions anyway, here are the true answers:

| If it asks | Answer | Why |
|---|---|---|
| Is all of the user data collected by your app encrypted in transit? | Not applicable. If the form forces a Yes or No here, stop: go back and check that the first answer is "No". | Nothing is sent, so nothing is ever "in transit". |
| Which methods of account creation does your app support? | The app does not let users create an account. | There is no sign-in of any kind. |
| Do you provide a way for users to request that their data is deleted? | Not applicable. | We hold no user data. Players delete their own save by uninstalling the game or clearing its storage. |

I could not confirm from Google's page whether these three questions appear after a "No". The wording above is how I remember them, so it may differ on your screen.

### Screen 3: Data types
With "No" on screen 2 this screen should be skipped. If you ever see it, tick nothing. Here is each group and why the game does not touch it:

| Data type | Does the game collect or share it? | Why |
|---|---|---|
| Location | No | The game never asks where you are. No location permission. |
| Personal info (name, email, address, phone, user IDs) | No | No account, no sign-in, no forms. |
| Financial info (payment info, purchase history) | No | No real-money purchases in this version. |
| Health and fitness | No | Nothing of the kind. |
| Messages (emails, SMS, in-app messages) | No | No chat, no messaging. |
| Photos and videos | No | No camera, no gallery access. |
| Audio files (voice, music) | No | No microphone. The game only plays its own sounds. |
| Files and docs | No | The game reads and writes only its own save file. |
| Calendar | No | No access. |
| Contacts | No | No access. |
| App activity (what you do in the app, in-app search, installed apps) | No | Your progress is kept in the save file on the phone and is never sent anywhere. |
| Web browsing | No | No browser in the game. |
| App info and performance (crash logs, diagnostics) | No | The game has no crash-reporting or analytics tool. |
| Device or other IDs | No | The game reads no device ID and no advertising ID. |

### Screen 4: Data usage and handling
Skipped, because no data type is ticked.

### Screen 5: Store listing preview
Look at what players will see. It should say that the app collects no data and shares no data with third parties. Then click **Submit**. (If you want to finish later, **Save as draft**.)

---

## Three honest notes

1. **Crash statistics in Play Console are not "collected by the game".** After launch, Play Console shows you install counts and crash reports. Those come from Android and Google Play, from people who agreed to share diagnostics. No code inside the game sends them. Google's definition of "collect" is about what your app, and any library inside it, sends off the phone. The game sends nothing. If you ever feel unsure, read the "collect" definition on the page linked at the top.

2. **You are responsible for anything a library inside the game does.** Google's page says so. Today the game is built with the Godot engine and has no advertising, analytics or sign-in library inside it. If the builder ever adds one (an ad network, a crash reporter, Google Play Games, a billing library), the answers above are no longer true.

3. **The vibration permission is not data.** It only lets the phone buzz. It has no place in this form.

---

## When you must come back to this form

Redo it **before** you release a version that:
- sells anything for real money
- shows ads
- adds an account, cloud save, leaderboard, friends or chat
- uses the internet for anything at all
- adds analytics or crash reporting
- asks for another permission

Google says the form must always match what the app really does, and must agree with the privacy policy. Update PRIVACY-POLICY.md at the same time.

Source for that rule: https://support.google.com/googleplay/android-developer/answer/10144311
