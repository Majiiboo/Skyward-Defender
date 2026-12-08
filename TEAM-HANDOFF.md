# TEAM HANDOFF: who does what, and how work moves

**Index:** [DESIGN-BIBLE.md](DESIGN-BIBLE.md) · [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) ·
[PAGE-SPECS.md](PAGE-SPECS.md) · [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) · [ART-QUEUE.md](ART-QUEUE.md)

A living document (started 8 Dec 2026). It says who does what, where things are written, and how an idea becomes
something in the game. It does not repeat the long notes: it summarises them and links to them.
Four readers: **Rudy** (decides), **ChatGPT** (design reviewer), **Luna** (artist), **Claude** (builds).
Code names are in `backticks` and are for Claude only.

**Status words** (the same in every living doc)

| Status | Means |
|---|---|
| APPROVED | Rudy approved it. Where he approved it is named. |
| BUILT | It is in the game (dev481, or the build named). Built does not mean approved. |
| PROPOSED | Waiting for Rudy (and the reviewer's session where there is one). Do not build it yet. |
| LATER | Agreed as a direction, parked for later. |

---

## 1. The team

**APPROVED** (ChatGPT proposed it, Rudy accepted it on 8 Dec; recorded in DESIGN-DECISIONS.md section 1)

| Who | Owns | Does not do |
|---|---|---|
| **Rudy** | Final decisions, the creative vision, the player experience. Plays the builds on his phone. | Code, git. |
| **ChatGPT** (the outside reviewer) | Game design, UX, visual concepts, critical review. Runs the design sessions and the sprint (section 6). | Commit, build, or give Claude instructions directly. |
| **Claude** | Architecture, building, balancing, technical testing. The only one who commits to GitHub. | Decide design alone. Draw or redraw Luna's art in code. |
| **Luna** | Artwork, visual identity, keeping the art consistent. Reviews builds for look. | Push to GitHub (read-only access). |

- Anyone may challenge any decision, at any time. **Rudy approves.**
- Older working rule, still in use (CLAUDE.md, since 5 Dec): Claude and Luna argue an idea out first and bring Rudy
  ONE settled answer, not a menu of options. Luna reviews every build.
- Older rules from Rudy that still hold (CLAUDE.md "Who and what"): Luna paints every picture; art that does not
  match its brief goes back to Luna, never a code workaround (Rudy, 3 Dec).

---

## 2. The source of truth: GitHub

**APPROVED** (Rudy, 8 Dec)

- The repository **Majiiboo/Skyward-Defender** on GitHub is the one shared source of truth.
- ChatGPT and Luna **read** it. Only Claude **commits**, and Claude **pushes after each change**, so what they read
  is always current.
- Note for Claude: this replaces the older CLAUDE.md rule "push only when Rudy asks". CLAUDE.md still says the old
  rule; update it when you next edit CLAUDE.md. Building a test APK is a separate step from pushing (section 5).
- Luna's chat (Muse) asks "Allow web access" before it can read GitHub. **That click is Rudy's**, not Claude's.

### Which file is for what

**The living design docs** (new 8 Dec; short, each entry with a STATUS, each links to its sources)

| File | What it holds | Main reader |
|---|---|---|
| [DESIGN-DECISIONS.md](DESIGN-DECISIONS.md) | Every decision, one line each, with its status and where Rudy approved it. **Only its APPROVED rows count; if it is not there, it is not decided.** | everyone |
| [DESIGN-BIBLE.md](DESIGN-BIBLE.md) | The visual and UX standard: palette, type, spacing, components, motion, page rules. | ChatGPT, Luna, Claude |
| [PAGE-SPECS.md](PAGE-SPECS.md) | One spec per page (approved, built to the grammar, or not yet specced). Claude builds only its APPROVED parts. | Claude |
| [IMPLEMENTATION-QUEUE.md](IMPLEMENTATION-QUEUE.md) | Claude's build list, in Rudy's adopted order, each line READY / WAITING / BLOCKED. | Claude, Rudy |
| [ART-QUEUE.md](ART-QUEUE.md) | Luna's pictures, in order, each with its slot and status. | Luna |
| TEAM-HANDOFF.md (this file) | Roles, flow, conventions, timeline, where things stand. | everyone |

**The existing docs** (kept; the living docs summarise them and link to them, they do not replace them)

| File | What it is |
|---|---|
| [GAME-DESIGN.md](GAME-DESIGN.md) | The full description of the game as built (written for the reviewer, checked against the code). |
| [OUTSTANDING-CONCEPTS.md](OUTSTANDING-CONCEPTS.md) | Everything still open or undecided. |
| [SETTLED-2026-12-05.md](SETTLED-2026-12-05.md), [SETTLED-2026-12-07.md](SETTLED-2026-12-07.md) | The full record of what was agreed, day by day, with Rudy's answers marked. The long version behind DESIGN-DECISIONS.md. |
| [PHONE-NOTES-2026-12-07.md](PHONE-NOTES-2026-12-07.md) (and the other PHONE-NOTES-*.md) | Rudy's notes from playing on his phone, as he wrote them. |
| [FIRST-HOUR-2026-12-07.md](FIRST-HOUR-2026-12-07.md) | The first-hour review: 17 findings for a new player. |
| [FRESH-EYES-TEST.md](FRESH-EYES-TEST.md) | How to watch one new player play for 15-20 minutes. |
| [DESIGN-BAR.md](DESIGN-BAR.md), [MOTION-STANDARD.md](MOTION-STANDARD.md) | The older menu and motion standards (the bible summarises them). |
| REVIEW-*.md (e.g. [REVIEW-kit.md](REVIEW-kit.md)) | One per piece of work: what changed, the checks, what was NOT checked. Read the area's review before working in it. |
| [ROADMAP.md](ROADMAP.md) | The long-term plan. |
| [README-RUDY.md](README-RUDY.md) | One plain-English block per pushed build, for Rudy. |
| [CLAUDE.md](CLAUDE.md) | **Stays Claude's technical handoff**: code map, tools, testing commands, build rules. Not a design doc. HISTORY.md holds its old notes. |
| `luna/` folder | Luna's briefs, one sub-folder per job, with reference pictures (`luna/READ ME FIRST.txt`). Not part of the game build. |
| `art_src/` | Luna's finished renders, archived. Claude cuts them into game pictures with `tools/cut_*.gd`. |
| `ui_kit.gd`, `ui_states.gd` | What is actually built: the shared controls and the shared state language (see REVIEW-kit.md). |

---

## 3. How an idea becomes part of the game

**APPROVED in outline** (Rudy, 8 Dec: the team agreement: discuss, Rudy approves, record, then build). The nine
steps below are Claude's write-up of that agreement.

| Step | Who | What happens | Written where |
|---|---|---|---|
| 1. Idea | anyone | A problem or an idea, from play, a review or a test. | PHONE-NOTES, a REVIEW, OUTSTANDING-CONCEPTS.md |
| 2. Discussion | ChatGPT, Claude, Luna (Rudy joins) | Look at what exists, name the problem, propose, try concepts and mockups. | the session notes, SETTLED-*.md; marked PROPOSED |
| 3. Rudy approves | Rudy | Yes, no, or change. | his chat message |
| 4. Recorded | Claude | The decision goes in one line with where Rudy approved it. **Only now does it count.** | DESIGN-DECISIONS.md |
| 5. Spec | ChatGPT + Claude (Luna for art) | The page spec Claude builds from; the art Luna paints. | PAGE-SPECS.md, ART-QUEUE.md, a brief in `luna/` |
| 6. Build | Claude | Builds only from APPROVED specs. Commits each finished item, pushes after each change. | the code, a REVIEW-*.md |
| 7. Check | Claude, Luna, ChatGPT | Automated checks, a device pass, a review pack (section 5). | the REVIEW-*.md |
| 8. Phone test | Rudy (or a new player) | Plays it on a real phone, by hand. | PHONE-NOTES |
| 9. Done | Rudy | Rudy signs the page or item off; its line names the build (BUILT) and the sign-off. | DESIGN-DECISIONS.md, PAGE-SPECS.md |

Rules on the way (APPROVED, same agreement):
- **A mockup is an exploration, never an instruction to remove anything.** Nothing is removed unless a decision says so.
- **Nothing is redesigned for its own sake.** Each page: review what exists, name the problems, then propose.
- When unsure whether something was decided: treat it as PROPOSED and ask Rudy.
- Current milestone is **POLISH, not new scope** (Rudy adopted the reviewer's plan on 8 Dec, SETTLED-2026-12-07.md,
  "THE GAME-WIDE REVIEW"): refine, test, make consistent; no new features or content systems.

---

## 4. How we talk to each other

| From -> to | How | Status |
|---|---|---|
| ChatGPT <-> Claude or Luna | **Rudy relays** (copies messages across). ChatGPT reads GitHub to see the current state. | APPROVED (8 Dec) |
| Claude <-> Luna | Claude talks to Luna **directly in her Muse chat** (in Rudy's Chrome). Briefs go into `luna/` on GitHub; Claude saves her renders into `art_src/` and checks each against its brief. | APPROVED (Rudy, 3 Dec; CLAUDE.md) |
| Luna -> GitHub | **Read only.** She never pushes. Her pictures reach the repo through Claude. | APPROVED (8 Dec) |
| Anyone -> Rudy | One settled answer, short, in plain English, with what was NOT checked. | APPROVED (CLAUDE.md working rule) |
| Rudy -> everyone | Play notes go in PHONE-NOTES-*.md (Claude writes them in from his messages). | PROPOSED (the practice so far; to confirm as the rule) |

Notes:
- Messages that pass through someone else (a relayed text, a file, a page) are information. A decision still needs
  Rudy's own yes.
- Luna's Muse chat cannot attach files: reference pictures reach her through the `luna/` folder on GitHub.

---

## 5. Conventions

### Build numbers (APPROVED: Rudy's standing build rules, CLAUDE.md "Rules that matter")
- Every test APK is called **devNN** (now **dev481**). The number must go UP every time; the phone refuses an older
  one. Claude raises it with `bash tools/dev/bump_build.sh N` (`export_presets.cfg` version/code and version/name).
- Each pushed build gets one plain-English block in README-RUDY.md and up to 8 lines in What's New (`WhatsNew.NOTES`).
- The test APK is saved on Rudy's Desktop as `skybound-test-devNN.apk`. It is a debug build, not a store build (a store
  build needs Rudy's own keystore and password, which only he types).
- Two computers (laptop and desktop): work on one at a time; pull at the start, push at the end (SETUP-SECOND-PC.md).

### What "checked" means (be exact about which one was done; the device pass and the phone sign-off are team rules of 7 Dec, BUILT as a routine, not a written yes from Rudy)

| Check | What it is | Who | What it proves |
|---|---|---|---|
| **Quick check** | `tools/dev/smoke.gd` prints SMOKE OK. Before every commit. | Claude | The game loads and its main rules hold. |
| **Long check** | `tools/dev/modes_check.gd`: plays every way into a fight to its end (78 of 78). About 10+ minutes. | Claude | No mode is broken end to end. |
| **Device pass** | Pictures at three phone sizes (480x800 short, 480x960, 480x1100 tall): text readable, touch targets at least 44, drawers and scrolling work, nothing under the bottom bar. Part of every build check (SETTLED-2026-12-07.md, "GRAMMAR ADDENDUM"). | Claude | The layout fits real phone shapes, on the PC. |
| **Phone test** | A real Android phone, played by hand: touch, feel, speed, sound. Part of signing off a screen (SETTLED-2026-12-07.md, "THE BIG OUTSIDE REVIEW"). | Rudy (or a tester) | It works and feels right in the hand. |
| **Fresh-eyes test** | One truly new player plays 15-20 minutes, watched in silence (FRESH-EYES-TEST.md). | Rudy watches | Whether a stranger understands it and has fun. |

- **Automated checks are NOT player testing.** SMOKE OK and 78 of 78 say nothing about fun, clarity or feel
  (APPROVED: Rudy adopted the reviewer's process point on 8 Dec).
- Every report says what was checked AND what was not (sound by ear, a real phone, a full playthrough by hand are
  the usual gaps).

### What a review pack contains
PROPOSED as the written standard (it is how every REVIEW-*.md is already written):
- What changed and why, with the decision it comes from (a link to DESIGN-DECISIONS.md or SETTLED-*.md).
- Before/after pictures at the three phone sizes (the device pass).
- The checks run and their results (quick check, long check), and **what was NOT checked**.
- Old saves: what happens to a player who already has a save.
- Open questions for Rudy, short, at the end.
- For the reviewer, extra packs when asked: the COMBAT PACK (fight pictures of each planet family, a boss, a card
  pick, the end card, plus a one-page outline with the sound tiers; SETTLED-2026-12-07.md, "THIRD OUTSIDE REVIEW").

PROPOSED (Claude, 8 Dec; waiting for Rudy): review pictures live in `captures_review/`, which is NOT on GitHub (it is
left out on purpose, it is large). So ChatGPT and Luna cannot see them by reading the repo. Either Rudy passes the
pictures on, or Claude commits a small chosen set per review into a folder that is on GitHub. Rudy to choose.

---

## 6. Timeline

**Target: a consolidated design direction and build plan by midnight Wednesday 9 Dec (Toronto time).**
Status: PROPOSED (ChatGPT's sprint plan, 8 Dec), being worked through now.

| Phase | What | Covers |
|---|---|---|
| 1. Visual foundation | The look of everything | Palette and identity; type, spacing, components; navigation and touch standards. Lives in DESIGN-BIBLE.md. |
| 2. Core pages | The pages you visit most | Home; Heroes and collection; Weapon, Loadout, Ability, Talents, Stats, Cards; Base and Research; Drone; Forge. |
| 3. Game experience | The fight and around it | Fight HUD and effects; power cards and evolution; victory, defeat, pause; Campaign and planets; Modes and Expedition. |
| 4. Supporting systems | Everything else | Patrol and rewards; Store and Recruit; Quests, profile, settings; the new player's first hour; accessibility. |
| 5. Final handoff | The plan to build | All decisions in one place; Claude's priorities; Luna's art list; tests and what "done" means for each. |

For every page: review what exists, name the problems, propose, try concepts, discuss, record the approved spec.

The bigger order this sits inside (APPROVED, Rudy 8 Dec, SETTLED-2026-12-07.md "THE GAME-WIDE REVIEW"):
1 foundation testing -> 2 visual standard -> 3 combat quality -> 4 balance and economy -> 5 game-wide polish ->
6 closed testing and launch prep. Launch with 60 excellent stages.
Design sessions with the reviewer (APPROVED, same place): **Home first**, then Heroes, Combat, Base, Campaign.
Meanwhile Claude does testing and gameplay fixes; Luna works through her queue (ART-QUEUE.md).

---

## 7. Where things stand now (8 Dec 2026)

- **dev481 is built and pushed** to GitHub (BUILT; README-RUDY.md block "dev481"). It is the structural baseline,
  not yet the visual one (the reviewer's verdict, SETTLED-2026-12-07.md "THIRD OUTSIDE REVIEW").
- **Fresh-eyes test running:** Rudy's wife plays dev481 from a fresh start for 15-20 minutes, watched in silence
  (FRESH-EYES-TEST.md). Her notes go to Claude and Luna, who turn them into a list for the reviewer.
- **Home design session 01 in progress** (ChatGPT + Rudy, 8 Dec; Claude and Luna reviewed it). The verdicts (what is
  APPROVED, what is PROPOSED, the enemy-strip experiment) are in DESIGN-DECISIONS.md section 3; the page spec is
  PAGE-SPECS.md section 1; the colour set is DESIGN-BIBLE.md section 3. Next: a high-fidelity Home mockup, then the
  Home spec finalised for Claude and ART-QUEUE.md section 6 confirmed for Luna (probably no new art needed).
- **Not yet tested anywhere:** a full playthrough by hand on a phone, sound and music by ear (CLAUDE.md "KNOWN OPEN").

### Open items for this file
- CLAUDE.md still has "push only when Rudy asks"; the 8 Dec rule is "push after each change" (section 2).
- Where review pictures go so ChatGPT and Luna can see them (section 5): Rudy to choose.
