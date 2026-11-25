# Store listing: ready-to-paste text

Checked against Google's own help pages on 25 November 2026.

Everything in a grey box is ready to copy. The number after each box is its length in characters, counted by a script, spaces and line breaks included.

Where it goes in Play Console:
- App name, short description, full description: **Grow users > Store presence > Store listings**, the main (default) listing.
- Category, tags, contact details: **Grow users > Store presence > Store settings**.
- Release notes: in the release itself (CHECKLIST.md, steps 11 and 16).

If a menu has another name, type the page name in the search box at the top of Play Console.

Google's limits: app name 30 characters, short description 80, full description 4,000.
Source: https://support.google.com/googleplay/android-developer/answer/9859152

---

## 1. App name (limit 30)

**Option A, the plain name. My pick.**

```
Skybound Defender
```
17 characters.

**Option B, with a short tagline.**

```
Skybound Defender: Sky Shooter
```
30 characters. This is exactly the limit, so do not add anything to it.

Why A: it is the name on the phone's home screen and in the game. One name everywhere is easier to remember. B tells a stranger the kind of game at a glance. Both are allowed. You can change the name later.

---

## 2. Short description (limit 80)

This is the one line people see under the name before they tap "read more".

**Option 1. My pick.**

```
Fly, shoot and defend your base from alien swarms. Six heroes, sixty stages.
```
76 characters.

**Option 2. About the fight.**

```
Steer your hero, pick power cards mid-fight and hold the dome against the swarm.
```
80 characters. Exactly the limit.

**Option 3. About the whole game.**

```
One-thumb shooter. Collect heroes, build a base, beat bosses. Plays offline.
```
76 characters.

---

## 3. Full description (limit 4,000)

Paste it as it is. Google Play shows plain text and keeps the line breaks. The small headings are written in normal letters on purpose (no shouting capitals).

```
The swarm is coming down, and your dome is the only thing in its way.

Skybound Defender is a portrait shooter you play with one thumb. Drag to fly your hero under the swarm. Your hero fires straight up while you steer, and every bug that slips past you hits the base below. Hold the shield, protect the hull, clear the waves.

In a fight
- Drag anywhere to fly. Dodge goo, lava and rivets, and catch the runners before they reach the base.
- Level up during a stage and pick one of three power cards: bursts, piercing rounds, ricochets, seekers, shrapnel and more.
- Every third hero card earns an evolution: a held beam, a wall of flak, lightning rods, shots that latch on and jump, two wingmen at your side.
- Each hero has one big ability on a cooldown, and the base has its own Core Pulse.
- After stage 3 you can switch on AUTO and let an autopilot fly. It is a little worse than a careful player.

Six heroes
Each hero has an element, an ability and four weapons of their own: a pistol, twin pistols, a rifle and a launcher.
- Rook, energy: the cadet who held the first dome
- Sparks, electric: a scrap-belt robot
- Cpt. Frost, ice: a penguin with medals
- Hollow, void: what is left of a pilot
- Nyx, dark: a night huntress
- Ember, fire: dragon-kin in a flight harness
Level them up, ascend them from Common to Mythic, fit chips into their weapons and bring a second hero along as wingmate.

Your base
Field up to four of nine buildings before the fight: Shield Generator, Repair Bay, Armory, Med Bay, Hull Plating, Hangar, Reactor, Radar and Refinery. Each one levels up, evolves at level 10, links with a partner building and adds a card of its own to the fight.

Six planets, sixty stages
Hive World, Scrap Belt, Magma World, Crystal World, Plasma Storm and Sentinel World. Insects, junk machines and lava creatures arrive in formations, with armoured, shielded, booster and healer variants among them. A mini-boss waits halfway through each planet and a boss at its end, including the Hive Mother, the Salvage Queen and the Caldera Queen. Each planet is weak to one element and resists another, so the hero you bring matters.

More ways to play
- Campaign with up to three stars a stage, and a tougher Elite Campaign
- Stage bounties: win a cleared stage again under one rule for a one-time reward
- Expedition: eight stops across a planet, with your cards and health carried from fight to fight
- A Daily Challenge and a themed Weekly Event
- Boss Rush and endless Horde
- Rank trials and element trials

Always something to work on
Daily and career quests, trophies, a collection book, a talent star map, a research lab, a patrol that gathers loot while you are away, a daily spin and a 30-tier season. Chests hold random rewards and open with keys or crystals. The odds are shown before you open one.

Good to know
- No ads.
- No account and no sign-in.
- Plays offline. No internet connection is needed.
- This version has no real-money purchases. Coins and crystals are earned by playing.
- Your progress is saved on your device only. Uninstalling the game deletes it.
- English only.
```
3,102 characters. That leaves room to add a line later.

**Keep it true.** Every sentence above was checked against the game's own files at build dev369. If the game changes, change the text:
- The day real-money purchases are added, replace the line "This version has no real-money purchases..." with a plain sentence that the game offers in-app purchases. Google's Payments policy says a listing must tell users when a feature costs extra. Source: https://support.google.com/googleplay/android-developer/answer/9858738
- The day ads, accounts or online features are added, remove the matching "Good to know" line.
- If a hero, planet, mode or building is renamed or removed, fix its line.

---

## 4. Release notes (limit 500 per language)

Play Console shows a box with language tags in it. Keep the tags, put the text between them, each tag on its own line.
Source: https://support.google.com/googleplay/android-developer/answer/9859348

**For the closed test (step 11 of the checklist).** Replace the email first.

```
Test build of Skybound Defender. Thank you for helping.

Please try:
- The first ten stages of the Campaign
- Picking power cards and getting an evolution
- The Heroes page and the Base page
- The Store, the Quests and at least one other mode

Tell us about anything that breaks, looks wrong or is hard to understand: [YOUR SUPPORT EMAIL]

Please keep the game installed for the whole test.
```
390 characters with the placeholder. A normal email address keeps it well under 500.

**For the first public version (step 16).**

```
First release of Skybound Defender.

- Six heroes, each with an element, an ability and four weapons
- Sixty stages across six planets, with a boss at the end of each planet
- Power cards and evolutions in every fight
- A base of up to four buildings that you choose
- Campaign, Elite, Expedition, Daily Challenge, Weekly Event, Boss Rush, Horde and trials

No ads, no account, and it plays offline.
```
399 characters.

In Play Console the box looks like this once filled in:

```
<en-US>
First release of Skybound Defender.
(the rest of the text)
</en-US>
```

---

## 5. Category and tags

Set in **Grow users > Store presence > Store settings**.
Source: https://support.google.com/googleplay/android-developer/answer/9859673

- **App or game:** Game.
- **Category:** **Action**. You steer and shoot in real time, so this is the honest fit. **Arcade** is the second choice if you would rather sit next to simpler shooters. Pick one. Do not pick Strategy or Role Playing: the game has upgrades and a base, but what you do minute to minute is fly and shoot.
- **Tags:** Google lets you choose at most five, from its own list, and says to change them only when the game really changes. Click **Manage tags** and search the list for these words. Tick the ones that exist and clearly fit:
  1. shooter
  2. shoot 'em up
  3. tower defense (you defend a base; tick it only if the tag's description fits)
  4. roguelike (power cards chosen during a run; tick it only if offered and you agree it fits)
  5. sci-fi or space

  I could not see Google's tag list from outside Play Console, so these are search words, not exact tag names. If fewer than five fit, choose fewer. A stranger should understand each tag from the listing or the first minutes of play: that is Google's own test.

---

## 6. Contact details and other fields

| Field | What to enter | Note |
|---|---|---|
| Email | [YOUR SUPPORT EMAIL] | Required. Shown to everyone on the store page. Use the address from CHECKLIST.md step 1, not your private one. |
| Website | [YOUR PRIVACY POLICY URL] or leave empty | Optional. Shown publicly if filled in. The privacy policy page is good enough for now. |
| Phone | Leave empty | Optional. Shown publicly if filled in. |
| Privacy policy | [YOUR PRIVACY POLICY URL] | Goes in **App content**, not here. See PRIVACY-POLICY.md. |
| Developer name | [YOUR DEVELOPER NAME] | Set on the account, not on the app. It is public. It can differ from your legal name. The same rules apply as for the app name: no emoji, no capitals for effect, no "best" or "free". |
| Default language | English (United States), en-US | The game is English only. Do not add translated listings: a translated listing for an English-only game misleads people. |
| Contains ads | No | Declared in App content. |
| In-app purchases | None in this version | Nothing to set up. See the note under the full description for the day that changes. |

Source for the contact rules: https://support.google.com/googleplay/android-developer/answer/9859152

---

## 7. Check against Google's Metadata policy

I read the policy on 25 November 2026 and checked every text above against it.
Source: https://support.google.com/googleplay/android-developer/answer/9898842

| Rule | Result |
|---|---|
| App name at most 30 characters | 17 and 30. Passes. |
| No emoji, emoticons or repeated special characters in the name | None. Passes. |
| No capitals for effect in the name | Normal capitals only. Passes. |
| No words about store rank, price or promotion in the name ("best", "#1", "free", "sale", "new") | None. Passes. |
| The name describes what the app is | "Sky Shooter" in option B is accurate: it is a shooter. Passes. |
| Descriptions are clear, accurate and not misleading | Every claim was checked against the game files. Passes, as long as the game does not change. |
| No testimonials | None. Passes. |
| No lists of keywords, no repeated or unrelated keywords | The lists are of real heroes, buildings, planets and modes, each named once. Passes. |
| No claims the game cannot back ("best game ever") | None. No "best", "top", "#1", "most". Passes. |
| No capitals or special characters used to get attention | Headings are in normal letters. Bullets are single hyphens. Passes. |
| No profanity or content unfit for a general audience | None. Passes. |
| No other games, brands or famous names mentioned | None. Passes. |
| Short and to the point | 3,102 of 4,000 characters. Passes. |

One thing the policy page does not settle: it bans price and promotion words in the app name, the icon and the developer name, and does not say the same for descriptions. "No ads" and "Plays offline" appear only in the descriptions, as plain facts. I judge that safe. Keep such words out of the app name, the icon and the screenshots.

Also not copied: nothing above was taken from another game's listing.
