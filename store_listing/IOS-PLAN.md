# iOS plan: getting the game onto the Apple App Store from a Windows PC

Researched on 25 November 2026 from Apple, Godot, GitHub and fastlane pages (links at the end).
Rules change. Every rule below has a source number like [A1]. Things I could not confirm are marked
"NOT CONFIRMED" and listed again in section 9.

---

## 1. The short version

**Recommended route**

1. Join the Apple Developer Program as an individual (99 US dollars a year). Only you can do this.
2. Do not buy or rent a Mac yet. Let GitHub's Mac build machines ("GitHub Actions macOS runners")
   build the game, sign it and send it to TestFlight when you press one button. The repository stays
   private. The free monthly allowance should cover it.
3. Test on a real iPhone through TestFlight, fix what iOS shows up, then submit to App Review.
   Keep an hourly cloud Mac (or a used Apple-silicon Mac mini) as plan B for the day something can
   only be solved with Xcode in front of you.

**Why this route**

- No hardware to buy and nothing to keep updated. GitHub's Mac image already has the Xcode version
  Apple demands today [G5][A1].
- An update every few weeks becomes: press "Run workflow", wait about 15 to 20 minutes, test, submit.
- Cost is about zero. A private repository on the free plan includes 12 US dollars of build time a
  month, and a Mac minute costs 0.062 US dollars [G1]. That is about 190 Mac minutes a month. My
  estimate is 12 to 20 minutes per build, so roughly 9 to 15 builds a month (the per-build time is
  an estimate, NOT CONFIRMED).
- The hard part is the first set-up (signing). Expect several failed runs in the first days. Failed
  runs also use minutes [G1].

**What it costs in total**

| Item | Cost | Needed? |
|---|---|---|
| Apple Developer Program | 99 USD a year [A2] | Yes |
| GitHub Mac build time | 0 USD inside the allowance, then 0.062 USD a minute [G1] | Yes |
| An iPhone to test on | You may own one. Otherwise a used one. | Yes, in practice |
| Cloud Mac by the hour or a used Mac mini | See section 3 | Only if plan B is needed |

**Realistic time from nothing to "live"**: 3 to 5 weeks. About one week of that is waiting for Apple.
The fastest possible is about 10 days. Details in section 7.

---

## 2. What Apple strictly requires

### 2.1 Apple Developer Program membership

- **Cost.** "The Apple Developer Program annual fee is 99 USD ... in local currency where
  available." [A2]
- **Who can join.** "you'll need an Apple Account with two-factor authentication turned on and be
  the legal age of majority in your region." [A2] Two-factor authentication means Apple sends a
  code to your phone each time you sign in.
- **Your name is shown publicly.** As an individual, "your personal legal name will be listed as
  the seller on the App Store. Do not enter an alias, nickname, or company name" [A2].
- **Two ways to enrol** [A2][A3]:
  1. On the web (works from Windows). Pay with your own card. Apple says: "you must use your own
     credit card ... If you do not, your enrollment will be delayed and you'll be asked for a copy
     of your government-issued photo identification." [A2]
  2. In the Apple Developer app. This needs "An iPhone or iPad with Touch ID, Face ID, or passcode
     enabled, or a Mac". You must "verify your identity using your driver's license or
     government-issued photo ID" (passports are accepted in most regions) [A3].
- **How long it takes.** Apple gives no fixed time for individuals. It says individuals "can review
  the license agreement and purchase a membership at the time of enrollment", and "If you haven't
  received a membership confirmation within 24 hours of your purchase, contact us." [A2]
  Plan for 1 to 3 days (my estimate, NOT CONFIRMED).
- **An organisation account** needs a company and more checks. You do not need one.

### 2.2 A Mac with Xcode, or something that stands in for one

- Xcode is Apple's building tool. It only runs on a Mac. The newest Xcode needs a recent macOS
  (Apple's table: Xcode 27 needs macOS Tahoe 26.6 or later) [A4].
- Uploading a build is also done with Mac tools: "you can upload a build using Xcode, Swift
  Playground, altool, or Transporter", and "Transporter is a macOS app" [A5].
- So a Mac is needed for the last step, but it does not have to be yours. Section 3 compares the
  ways to borrow one.

### 2.3 Which Xcode and iOS SDK Apple requires right now

- Since 28 April 2026: "Apps uploaded to App Store Connect must be built with Xcode 26 or later
  using an SDK for iOS 26, iPadOS 26, tvOS 26, visionOS 26, or watchOS 26." [A1]
  (SDK = the set of Apple files a build is made against.)
- Since 9 September 2026: "iOS and iPadOS apps uploaded to App Store Connect must target iOS 13 or
  later." [A1]
- Xcode 27 exists (27.2 is the newest full release on Apple's list) [A4]. Apple's requirements page
  does not yet say when Xcode 27 becomes mandatory. Apple has raised this bar every April in past
  years, so expect April 2027 (the date is NOT CONFIRMED).

### 2.4 What the Godot iOS export produces

- Godot does not make a finished iPhone app by itself. It makes an **Xcode project** (a folder
  Xcode can build). Xcode then builds and signs it [D1].
- Godot's manual says the export must be done "from a computer running macOS with Xcode installed"
  [D1]. The engine's own code shows that on Windows it still writes the Xcode project and warns:
  ".ipa can only be built on macOS. Leaving Xcode project without building the package." [D6]
  Either way the build itself needs a Mac.
- On a Mac, Godot can also run Xcode for you and produce the finished app file (.ipa). A switch in
  the export settings called "Export Project Only" chooses between the two: "If true, exports iOS
  project files without building an XCArchive or .ipa file." [D2]

### 2.5 Signing (proving the app is yours)

Three things, one line each:

- **Certificate**: a file that proves a build comes from your developer account.
- **Provisioning profile**: a file that ties together your app's identifier, your certificate and
  the permission to send the app to the App Store.
- **App Store Connect API key**: a "robot login" for build machines. It has a Key ID, an Issuer ID
  and a small file ending in .p8. It avoids typing your Apple password and phone codes into a
  build machine. fastlane lists "No 2FA needed" as the first benefit [F1].

Rules for the API key [A6]:

- "the Account Holder must request access to the API in App Store Connect." Requests are "reviewed
  and approved on a case-by-case basis." (Waiting time NOT CONFIRMED.)
- A team key needs the role "Account Holder or Admin" to create.
- "API keys are private and can only be downloaded once."

### 2.6 TestFlight (Apple's test channel)

- Testers install your build through the free TestFlight app on an iPhone or iPad [A7].
- Internal testers: "up to 100 App Store Connect users". External testers: "up to 10,000 people"
  [A7].
- "You can test a build for up to 90 days." [A7]
- External testers need a review first: "When you add the first build of your app to a group, the
  build gets sent to App Review ... A review is required only for the first build." [A7]
  Internal testing (you and people on your account) does not wait for that.

### 2.7 App Review

- Every new app and every update is checked by Apple before it goes live.
- Speed: "typically reviewing at least 50% of submissions in less than 24 hours and 90% in less
  than 48 hours." [A8]
- Most common problem: "over 40% of unresolved issues are related to guideline 2.1: App
  Completeness, which covers crashes, placeholder content, incomplete information, and more." [A8]

---

## 3. Building without owning a Mac: the four options

### 3.1 Comparison

| Option | Price today | Limits | Good for |
|---|---|---|---|
| (a) GitHub Actions Mac runner | Free in public repositories. Private: 12 USD of usage included a month on the Free plan (18 USD on Pro), then 0.062 USD per Mac minute [G1] | 3-core M1, 7 GB memory, 14 GB disk [G2]. A job may run 6 hours. 5 Mac jobs at once [G4]. No screen: you cannot click around in Xcode. | Repeatable builds and uploads |
| (b) Rented cloud Mac | MacStadium: Mac mini M2 109 USD a month, M4 149 USD a month [P1]. AWS: "per second with a 24-hour minimum allocation period" [P2] (hourly price NOT CONFIRMED). MacinCloud: about 1 USD an hour pay-as-you-go, and Scaleway "from 0.11 EUR an hour" (both from third-party pages, NOT CONFIRMED; their own pricing pages refused to load for me) | You get a real Mac desktop over remote control. Monthly plans cost more than a used Mac within months. | Hands-on debugging for a few hours |
| (c) Mobile build service with a free tier | Codemagic: "500 free build minutes" a month on a Mac mini M2 for individuals, then 0.095 USD a minute, 120-minute build limit [P3]. Bitrise Hobby: free, "500 build minutes a month on Linux or macOS, 1 private app", 90 minutes per build, a credit card must be verified [P4]. Xcode Cloud: "25 compute hours/month" included with the membership [A9] | Codemagic and Bitrise have helpers for signing and TestFlight, but no Godot recipe that I confirmed. Xcode Cloud starts with "configure a workflow in Xcode" [A9], so it needs a Mac to set up and expects the Xcode project in the repository. That is a poor fit for Godot. | A second choice if GitHub's set-up fights you |
| (d) A used Mac mini | Must be Apple silicon (M1 or newer). "Mac mini (M1, 2020)" is on Apple's list for macOS 27 [A10], and Xcode 27 needs macOS Tahoe 26.6 or later [A4]. Apple's US refurbished store lists an M4 Mac mini at 679 USD today [P5]. Used M1 prices are NOT CONFIRMED (check local listings). | One-time cost. You keep macOS and Xcode updated yourself. Needs a screen, keyboard and mouse. | Debugging on the device, long term |

Notes on (a), checked today:

- "The use of standard GitHub-hosted runners is free: In public repositories." [G1] Do not make the
  repository public just for this. It would publish all the code and all of Luna's art.
- The included amount "is expressed as a monetary amount, not a fixed number of minutes" [G1].
- The Mac images: `macos-26` (also `macos-latest`) and `macos-15`. There is also an `xcode-27`
  label. "All macOS 14 images retired from GitHub Actions on November 2, 2026." [G3]
- The `macos-26` image has Xcode 26.0.1, 26.1.1, 26.2, 26.3, 26.4.1, 26.5 and 26.6. The default is
  26.6. It also has fastlane 2.242.0 installed [G5]. Apple's rule is Xcode 26 or later [A1], so the
  needed Xcode is there.

### 3.2 My recommendation, and why

Use **(a) GitHub Actions** as the main road, with **(b) an hourly cloud Mac** as the emergency exit.

- You ship every few weeks. A scripted build is the same every time. No steps to forget.
- It costs nothing inside the allowance, and the code is already on GitHub.
- GitHub keeps Xcode current. When Apple raises the Xcode bar, we change one line.
- The weak point: you cannot see Xcode's screen. If the game misbehaves only on iOS and TestFlight
  crash reports are not enough, rent a cloud Mac for an afternoon, or buy a used Apple-silicon Mac
  mini then. Do not buy an older Intel Mac. The oldest Mac mini on Apple's macOS 27 list is the M1
  model from 2020 [A10].

### 3.3 The GitHub workflow, step by step

A "workflow" is a small text file in the repository (`.github/workflows/ios.yml`). It lists what the
Mac build machine must do. I can write it. You only add the secrets (step 2).

1. **One-time, on Windows, in the Godot editor.** Add an export preset named "iOS". Fill in the
   Team ID and the bundle identifier (section 4.1). Turn on "Export Project Only". Save.
   `export_presets.cfg` "can be safely committed to version control" [D3]. The credentials file
   `.godot/export_credentials.cfg` "should generally not be committed" [D3].
2. **One-time, on GitHub (only you).** Open the repository, then Settings, then Secrets. Add three
   secrets: the API Key ID, the Issuer ID, and the contents of the .p8 file. Paste them there
   yourself. Never paste them into a chat.
3. **The build machine starts** on `macos-26` and selects Xcode 26.6.
4. **It installs Godot.** It downloads the same Godot version you use on the PC (the macOS editor)
   and the export templates from Godot's official download page. It unpacks the templates into
   `~/Library/Application Support/Godot/export_templates/<version>/`. That folder is Godot's editor
   data folder on a Mac, which "contains export templates" [D4].
5. **It imports the project** without a window: `godot --headless --path . --import`. The first run
   must do this because the `.godot` folder is not in the repository. (This matches how the project
   is already tested on the PC. The Godot manual page I read does not mention this step.)
6. **It exports the Xcode project**: `godot --headless --path . --export-release "iOS" <output>`.
   "Exporting from the command line still requires an export preset" and the preset name "must be
   written within quotes if it contains spaces" [D3].
7. **Xcode builds and signs** (the `xcodebuild` tool). Two ways to sign:
   - **Way 1, try first: automatic signing with the API key.** Apple keeps the certificate in its
     cloud. Apple's own talk says: "you can use App Store Connect keys to sign in to xcodebuild
     without ever signing into Xcode", with the flags `-authenticationKeyIssuerID`,
     `-authenticationKeyID` and `-authenticationKeyPath`, and "xcodebuild still requires allow
     provisioning updates" [A11]. "Anyone with an Admin or Account Holder role on App Store Connect
     can cloud sign for App Store Connect distribution by default." [A11] So the key needs the
     Admin role. Nothing to renew each year.
   - **Way 2, the fallback GitHub documents: certificate and profile stored as secrets.** GitHub's
     guide stores the certificate (.p12 file), its password, the provisioning profile and a
     keychain password as secrets, and installs them into a temporary keychain on the build machine
     [G6]. fastlane can create and fetch these with the API key: its tools cert, sigh and match
     support API keys [F1]. fastlane's GitHub guide says to call `setup_ci`, because "Without this,
     the build could freeze and never finish." [F2]
8. **It uploads the build to TestFlight** with Apple's `altool` or fastlane's `upload_to_testflight`
   (pilot supports API keys [F1]). Apple forum posts report that uploading straight from
   `xcodebuild -exportArchive` with the key does not always work, so upload as its own step [A12].
   (I saw these posts as search summaries only.)
9. **Apple processes the build.** "You'll receive an email when this process is complete." [A5]
   Then it appears in TestFlight on your iPhone.

A sketch of the file, so you can see its size. **It has not been run. It is a starting point.**

```yaml
name: iOS build to TestFlight
on: workflow_dispatch              # started by pressing a button on GitHub
jobs:
  ios:
    runs-on: macos-26
    timeout-minutes: 45
    env:
      GODOT_VERSION: 4.7.2-stable  # must match the editor on the PC
      TEMPLATES: 4.7.2.stable
    steps:
      - uses: actions/checkout@v6
      - run: sudo xcode-select -s /Applications/Xcode_26.6.app
      - name: Install Godot and its export templates
        run: |
          # file names: check them on Godot's official download page
          curl -L -o godot.zip "https://github.com/godotengine/godot/releases/download/$GODOT_VERSION/Godot_v${GODOT_VERSION}_macos.universal.zip"
          curl -L -o tpl.tpz   "https://github.com/godotengine/godot/releases/download/$GODOT_VERSION/Godot_v${GODOT_VERSION}_export_templates.tpz"
          unzip -q godot.zip && unzip -q tpl.tpz
          mkdir -p "$HOME/Library/Application Support/Godot/export_templates/$TEMPLATES"
          mv templates/* "$HOME/Library/Application Support/Godot/export_templates/$TEMPLATES/"
      - name: Import, then export the Xcode project
        run: |
          ./Godot.app/Contents/MacOS/Godot --headless --path . --import
          mkdir -p build/ios
          ./Godot.app/Contents/MacOS/Godot --headless --path . --export-release "iOS" build/ios/game.xcodeproj
      - name: Build, sign, upload
        env:
          KEY_ID: ${{ secrets.ASC_KEY_ID }}
          ISSUER: ${{ secrets.ASC_ISSUER_ID }}
          KEY_P8: ${{ secrets.ASC_KEY_P8 }}
        run: |
          mkdir -p ~/.appstoreconnect/private_keys
          echo "$KEY_P8" > ~/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8
          AUTH="-allowProvisioningUpdates -authenticationKeyPath $HOME/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8 -authenticationKeyID $KEY_ID -authenticationKeyIssuerID $ISSUER"
          xcodebuild -project build/ios/game.xcodeproj -scheme game -configuration Release \
            -destination 'generic/platform=iOS' -archivePath build/game.xcarchive archive $AUTH
          # ci/ExportOptions.plist is a small settings file we add (it says: for the App Store)
          xcodebuild -exportArchive -archivePath build/game.xcarchive \
            -exportOptionsPlist ci/ExportOptions.plist -exportPath build/out $AUTH
          xcrun altool --upload-app -f build/out/*.ipa -t ios --apiKey "$KEY_ID" --apiIssuer "$ISSUER"
```

### 3.4 Known problems with Godot iOS builds on a build machine

1. **Team ID.** It "must be the 10-character code", not your name. A wrong value can cause a JSON
   parsing error [D1]. An empty one stops the export: "App Store Team ID not specified - cannot
   configure the project." [D6]
2. **Texture setting.** The export refuses without it: "ETC2/ASTC texture compression is required"
   [D6]. The project already has this on (`import_etc2_astc=true` in project.godot).
3. **Icon with see-through pixels.** Godot stops with "Icon (%s) must be opaque." [D6] The App Store
   icon must have no transparency.
4. **Xcode pointing at the wrong place.** Godot's manual lists this error and the fix:
   `sudo xcode-select -switch /Applications/Xcode.app` [D1]. The workflow does this in its first
   step.
5. **Signing mode mix-ups.** Apple forum posts note that `-allowProvisioningUpdates` only helps
   automatic signing. With manual signing the profile and identity must be passed to xcodebuild
   directly [A12] (search summaries only). Pick one way and stick to it.
6. **A live Apple-side upload bug.** A thread from this month: a Godot 4.7.2 game built with Xcode
   27.1 was refused on upload with "Invalid Signature ... not properly signed". A plain Apple test
   project failed the same way, and the Apple engineer wrote "It's good to confirm that this is
   purely an Apple issue." He pointed at team names with non-English letters. No fix was posted
   [A13]. Two consequences: build with Xcode 26.6 for now (it meets the rule), and be aware of this
   if your legal name contains accented letters.
7. **Xcode 27 and full-screen apps.** Godot's iOS template sets `UIRequiresFullScreen` to true
   [D7]. Apple says that with the iOS 27 SDK "UIRequiresFullScreen no longer opts your app out of
   resizing on either platform" [A14]. A portrait-only game may then be resized by the system.
   Staying on Xcode 26 avoids this for now. Watch Godot's release notes before moving to Xcode 27.
8. **Older reports.** Forum threads describe a Godot 4.6.2 build that would not launch on a phone
   with Xcode 26.4, and xcodebuild errors after export. They have no confirmed fix [X1]. Test early.
9. **Failed runs cost minutes.** "both attempts count" [G1]. Keep runs short while setting up.

---

## 4. What the Godot project itself needs for iOS

### 4.1 The iOS export preset (Project, Export, Add, iOS)

All names below are from Godot's own reference page for the iOS export [D2].

| Field | What to put | Why |
|---|---|---|
| App Store Team ID | Your 10-character Team ID from the Apple developer site | "Apple Team ID, unique 10-character string." [D2] |
| Bundle Identifier | A name like `com.yourname.gamename`. Only letters, digits, hyphens and periods [D1] | It is the app's permanent ID. "You can't change this property after you upload a build." [A15] |
| Short Version | Numbers and dots only, for example `1.0.0` | "Application version visible to the user." [D2] Not `1.0-dev369`. |
| Version | A number that goes up with every upload, for example the build number 369 | "Machine-readable application version" [D2] |
| Min iOS Version | I suggest `15.0` | Apple demands iOS 13 or later [A1]. Xcode 27 can only build for iOS 15 to 27 [A4]. Godot 4.7's own default is NOT CONFIRMED. |
| Targeted Device Family | "iPhone" for the first release (my advice) | The default is "iPhone & iPad" [D8]. See 4.4. |
| Export Project Only | On, for the build-machine route | The workflow runs Xcode itself. |
| Custom Features | `store` | The game hides its developer switches when this tag is present (`BuildInfo.store()`). |
| Capabilities, Access Wi-Fi | Off | The game is offline. |
| Capabilities, Performance A12 / Gaming Tier | Off | They block older iPhones [D2]. |
| Camera, microphone, photo library messages | Leave empty | The game uses none of them. |
| Privacy section | See 4.3 | Apple's privacy manifest. |

### 4.2 Icons and launch screen

- **App icon.** Give Godot one 1024 x 1024 PNG with no transparency. Godot has a field for the
  "App Store icon file" (`icons/app_store_1024x1024`) and a "Base icon used to generate other
  icons" (`icons/icon_1024x1024`). The other sizes (120, 180, 152, 167, 40, 58, 60, 76, 80, 87, 114
  pixels and more) are filled from it or from the project icon when left empty [D2].
  I checked `project.godot`: it has no project icon set. So Luna needs to supply this picture.
- **Launch screen** (the still picture while the game loads). Godot builds it from the boot splash.
  The fields `storyboard/custom_image@2x` and `@3x` "fallback to
  ProjectSettings.application/boot_splash/image" when empty, and a background colour can be set
  [D2]. Apple: "Starting in iOS 27 and iPadOS 27, a launch screen is required for App Store
  submission." [A14] Godot's export already makes one.

### 4.3 The privacy manifest Apple requires

- What it is: a small file inside the app named `PrivacyInfo.xcprivacy`. It records what data the
  app collects and why it uses certain system functions [A16].
- The rule: "Starting May 1, 2024, apps that don't describe their use of required reason API in
  their privacy manifest file aren't accepted by App Store Connect." [A17]
- **Does Godot generate it? Yes.** The export template contains `PrivacyInfo.xcprivacy` and fills
  it from the preset [D6]. The preset has these fields: `privacy/file_timestamp_access_reasons`,
  `privacy/system_boot_time_access_reasons`, `privacy/disk_space_access_reasons`,
  `privacy/user_defaults_access_reasons`, `privacy/active_keyboard_access_reasons`,
  `privacy/tracking_enabled`, `privacy/tracking_domains`, and a `privacy/collected_data/...` block
  [D2].
- What to choose: tracking off, no tracking domains, every "collected data" switch off. For the
  "access reasons", tick the reason that says the app only uses the function for its own files, its
  own settings and its own timing. From memory these are C617.1 (file times), 35F9.1 (system
  time), E174.1 (disk space) and CA92.1 (settings). Check them against Apple's list at set-up
  time [A17]. The exact codes are NOT CONFIRMED today.

### 4.4 Orientation, iPad, the notch

- **Orientation.** The project is set to portrait (`window/handheld/orientation=1`). Godot writes
  the matching iPhone and iPad orientation entries into the app from that setting [D6].
- **iPad.** If the preset says "iPhone & iPad", Apple requires iPad screenshots [A18] and the game
  must look right on an iPad's squarer screen. For the first release choose "iPhone". Fewer screens
  to test. Note the guideline: "iPhone apps should run on iPad whenever possible." [A19] Reviewers
  may open the game on an iPad in iPhone mode, so it must not break there. The game's "expand"
  stretch setting should cope, but test it.
- **Notch, Dynamic Island, home bar.** The game already reads the safe area
  (`DisplayServer.get_display_safe_area()` in `safe_area_margin.gd`). Godot's manual recommends
  exactly this for phones [D5]. On an iPhone there is also a thin "home bar" at the bottom. Check
  on a real iPhone that the bottom navigation and the fight buttons do not sit under it.
  (That this function is filled in on iOS is what I expect, but I did not find the sentence on
  the Godot page today: NOT CONFIRMED.)
- **No Back button.** iPhones have none. Every sheet needs a visible way to close. The game's
  sheets close on a tap outside, so this should be fine. Test it.

### 4.5 The GL Compatibility renderer on iOS

- What Godot says: Compatibility is "suited for low-end desktop and mobile platforms" and "uses
  OpenGL as the rendering driver" [D9]. For phones it needs a "GPU with full OpenGL ES 3.0
  support" [D10]. The translation layer ANGLE is only offered "on Windows and macOS" [D11]. So on
  an iPhone the game runs on Apple's own OpenGL ES. Godot's pages do not say this in one sentence.
  It is my reading of the three pages.
- What Apple says: OpenGL ES is marked deprecated since iOS 12.0 in Apple's documentation [A20].
  "Deprecated" means "still works, but Apple has stopped improving it and may remove it one day".
  In April 2026 an Apple engineer answered a Godot developer: "'deprecated' does not mean
  'banned.'" He recommended Metal for the long term and gave no removal date [A21].
- The review guideline says to "phase out any deprecated features, frameworks or technologies that
  will no longer be supported in future versions of an OS" [A19]. I found no rule that rejects
  OpenGL ES apps today, and no official promise that they pass either (NOT CONFIRMED).
- Godot's other choice on iOS is the Mobile renderer, which uses Apple's Metal. "Since Godot 4.7,
  Metal 4 is now used when supported" [D11]. Godot's code notes "Metal renderer require iOS 14+"
  [D8].
- Performance: I found no official warning about Compatibility being slow on iPhones. The iOS
  simulator even "supports only the Compatibility renderer" [D1].
- **Advice.** Ship the first iOS version with Compatibility, exactly as on Android. Fewer
  surprises. Keep "switch the iOS build to the Mobile renderer" as a known plan B. It would need a
  full look-over of the menus' blur and glass effects, because they were tuned on Compatibility.

### 4.6 Things in the game today that App Review would trip over

I looked through the project files for these. They are small, but each is a known rejection reason.

1. **"Google Play" is written in the game.** Lines in `hub.gd` (374) and `store.gd` (1127, 1349,
   1397, 1756) say things like "Opens with the Google Play release". Guideline 2.3.10: "don't
   include names, icons, or imagery of other mobile platforms or alternative app marketplaces in
   your app or metadata" [A19]. The iOS build needs different words.
2. **Paid packs shown as "coming soon" with placeholder prices** (`store.gd`). Guideline 2.1:
   "placeholder text ... and other temporary content should be scrubbed before submission" [A19].
   Hide every real-money tile on iOS until purchases truly work.
3. **The "Have a code?" box** (`store.gd`). Guideline 3.1.1: "Apps may not use their own
   mechanisms to unlock content or functionality, such as license keys" [A19]. A gift-code box is a
   known risk. Hide it on iOS for the first submission.
4. **Developer switches.** Guideline 2.5.19: "Don't include any hidden, dormant, or undocumented
   features" [A19]. The "store" feature tag (4.1) already removes them. Make sure the iOS preset
   has it.
5. **Privacy link and support address are empty** (`build_info.gd`: `PRIVACY_URL` and
   `SUPPORT_EMAIL` are ""). Apple wants the privacy policy link "within the app in an easily
   accessible manner" as well as on the store page [A19].
6. **Small wording.** The in-game Privacy sheet says "One permission: vibration". An iPhone has no
   such permission. Reword it for iOS.

---

## 5. App Store Connect paperwork for an offline game that collects nothing

App Store Connect is Apple's website where the store page is filled in.

### 5.1 The privacy "nutrition label"

- Apple's definition: "'Collect' refers to transmitting data off the device in a way that allows
  you and/or your third-party partners to access it" [A22].
- "Data that is processed only on device is not 'collected' and does not need to be disclosed"
  [A22].
- The game has no accounts, no ads, no analytics and no internet use. The save file stays on the
  phone. So the honest answer is: **no data is collected**. (The store page then shows a "Data Not
  Collected" label. I did not see that exact wording on the page I read: NOT CONFIRMED.)
- A privacy policy web address is still required: "Privacy Policy (Required): The URL to your
  publicly accessible privacy policy." [A22] and "Required for iOS and macOS apps" [A15]. One
  simple public web page is enough. It can say what the in-game Privacy sheet already says.

### 5.2 The age rating questions

Apple replaced its age ratings this year. The steps are now 4+, 9+, 13+, 16+ and 18+ [A23].
"Answer the age rating questions in App Store Connect honestly" [A19]. These are your answers to
give. Here is how the game maps, using Apple's own definitions [A23]:

| Question | Apple's definition | My suggested answer | Result |
|---|---|---|---|
| Cartoon or Fantasy Violence | "Physical conflict or harm of an exaggerated or fantastical nature that can easily be distinguished from real life." | Frequent. Shooting bugs and machines is the whole game. | 13+ ("Infrequent" would be 9+) |
| Guns or Other Weapons | "References to or depictions of guns, weapons, or objects that may cause bodily harm." | Frequent. Every hero carries a gun. | 13+ |
| Realistic Violence | "...involving humans in lifelike situations." | None | none |
| Gambling | "Betting or wagering using real money or in-game currency that may be exchanged for real money." | None | none |
| Simulated Gambling | "Betting or wagering without using real money or in-game currency that can be exchanged for real money." | See note 2 | 13+ if "Infrequent", and R 18+ in Australia |
| Loot Boxes | "Virtual containers that provide players with randomized virtual items for purchase." | See note 1 | 9+ in most places, 16+ in Australia, 18+ in Brazil |
| Contests, messaging, user content, advertising, web access | | None | none |

So expect **13+**. That fits the in-game text "not directed at children under 13".

Note 1, chests. Apple's definition says "for purchase". At launch nothing in the game costs real
money. Chests open with keys and crystals earned by playing. My reading: "No" is defensible at
launch, and it becomes "Yes" on the day crystals can be bought. Apple's page does not cover the
"earned currency only" case, so this is NOT CONFIRMED. Know what "Yes" does: Apple says "if you
identify your app as containing loot boxes through the age rating questionnaire, the age rating of
your app on the Brazil storefront will be updated to 18+" [A24], and in Australia loot boxes mean
16+ [A23].

Note 2, the daily prize wheel. One free spin a day is a gift, not a bet. But the game also sells up
to 3 extra spins for 30 crystals each (`spin.gd`). Paying a currency for a random prize is close to
a wager. If Apple reads it that way, the answer is "Infrequent simulated gambling": 13+ in general
and R 18+ in Australia [A23]. The simple way out is to drop the paid extra spins on iOS, or
everywhere. That is your call. How Apple classifies such a wheel is NOT CONFIRMED.

Also from Apple: store pictures must suit everyone. "make sure your app and in-app purchase icons,
screenshots, and previews adhere to a 4+ age rating even if your app is rated higher" [A19]. Cartoon
bug-shooting screenshots are fine. Avoid a picture of a gun aimed at a character's face.

### 5.3 Export compliance (the encryption question)

- Apple asks whether the app uses encryption (scrambling of data). The key is
  `ITSAppUsesNonExemptEncryption`. "Set the value to NO if your app—including any third-party
  libraries it links against—doesn't use encryption, or if it only uses forms of encryption that
  are exempt" [A25].
- Godot's iOS template already sets this key to false [D7]. So App Store Connect will not ask on
  each upload.
- The game sends nothing over the internet. Still, Apple says "it's your responsibility" to get
  this right [A26]. Answer "No" only while the game stays offline and has no encryption of its own.

### 5.4 Screenshots

General rules: 1 to 10 screenshots per size, in .jpeg, .jpg or .png, and "Images can't include
alpha channels or transparencies." [A18] They must "show the app in use, and not merely the title
art, login page, or splash screen." [A19]

Sizes in pixels, portrait [A18]:

| Screen | Accepted sizes | Apple's wording |
|---|---|---|
| iPhone with Dynamic Island, large | 1320 x 2868, 1290 x 2796 or 1260 x 2736 | "If screenshots with the accepted sizes aren't provided, scaled screenshots for iPhone with Face ID (large display) are used." |
| iPhone with Face ID, large | 1284 x 2778 or 1242 x 2688 | "Required if app runs on iPhone and screenshots for iPhone with Dynamic Island (large display) aren't provided" |
| iPhone with Dynamic Island, medium | 1206 x 2622 or 1179 x 2556 | The page's "Required device sizes" part says: "iPhone: At least one screenshot for iPhone with Dynamic Island (medium display)." |
| iPad 13-inch | 2064 x 2752 or 2048 x 2732 | "Required if app runs on iPad" |

The page names the large size in one place and the medium size in another. To be safe, make both:

1. A set of 5 to 8 at **1320 x 2868**.
2. The same set at **1206 x 2622**.
3. Only if the game also targets iPad: a set at **2064 x 2752**.

Apple scales the rest: "you only need to provide screenshots for the highest required resolution.
App Store Connect automatically scales them down" [A18]. App Store Connect will show a red mark on
any slot that is still mandatory. The project's own capture tool on the PC can produce these exact
sizes. No iPhone is needed for screenshots.

A new device family called iPhone Duo has its own optional sizes for now. "Starting in April 2027,
screenshots will be required for any app using the iOS 27.1 SDK or later." [A18] Not needed today.

### 5.5 App icon

One 1024 x 1024 pixel picture, no transparency, travelling inside the build (section 4.2). Apple
asks that the icon and the store pictures match the game so players are not confused [A19].

### 5.6 Other fields on the store page

From Apple's reference pages [A15][A27]:

- **Name**: 2 to 30 characters. It must be free on the App Store. Reserve it early by creating the
  app record.
- **Subtitle**: up to 30 characters.
- **Description**: up to 4000 characters, plain text. Required.
- **Keywords**: up to 100 bytes. "Names of other apps or companies aren't allowed." Required.
- **Support URL**: required. It "must lead to actual contact information".
- **Privacy Policy URL**: required.
- **Copyright**: required. For example "2026 Your Legal Name".
- **Category**: Games, with one or two sub-categories.
- **Countries**. Some places need papers: games offered in Vietnam need a game licence, and
  mainland China needs permit information for some apps [A15]. Untick China mainland and Vietnam for
  the first release.
- **EU trader status.** You must say whether you are a "trader" under the EU Digital Services Act:
  "Even if you don't distribute apps in the EU, you'll still need to declare a trader status."
  [A28] A trader's address, phone number and email are published on the store page in the EU
  [A28]. Apple's hint: "if you're a hobbyist and you developed your app with no intention of
  commercializing it, you may not be considered a trader", and revenue from In-App Purchases
  points the other way [A28]. Apple adds this "does not constitute legal advice". This is your
  decision. Once you sell crystals you are very likely a trader.

### 5.7 Review notes (a message to the reviewer)

Apple: "Include detailed explanations of non-obvious features ... in the App Review notes" [A19].
The notes field holds up to 4000 bytes [A27]. A draft you can adapt:

> This is an offline single-player game. No account, no sign-in, no ads, no analytics and no
> internet connection are used. There are no in-app purchases in this version. All chests, keys and
> crystals are earned by playing and cannot be bought. Odds are shown on each chest. The game was
> built with the Godot engine. Contact: (your email and phone).

Also fill in your contact phone in international form, with a leading plus sign [A27].

### 5.8 Common reasons a first game is rejected, and how to avoid each

| Reason (guideline) | How to avoid it |
|---|---|
| Crashes or bugs (2.1). Over 40% of unresolved issues are 2.1 [A8]. | Play the exact TestFlight build on a real iPhone first, start to finish of a session. |
| Placeholder or unfinished content (2.1) | No "coming soon" tiles, no empty texts, no test buttons. See 4.6. |
| Broken or missing links (2.1): "A link to user support with up-to-date contact information and a link to your privacy policy is required for all apps." [A8] | Put the two web pages online before submitting. Open both on a phone. |
| Incomplete review information | Fill in contact details and the notes in 5.7. |
| Screenshots that do not show the game in use (2.3.3) | Use real play screens. |
| Mention of another platform (2.3.10) | Remove every "Google Play" and "Android" from game and store text. |
| Name or keyword tricks (2.3.7) | No other games' names, no prices in the name. |
| Privacy policy missing in the app (5.1.1) | Fill `PRIVACY_URL` so the in-game button appears. |
| Own unlock codes or purchase stubs (3.1.1) | Hide the code box and paid tiles on iOS. |
| Hidden features (2.5.19) | Ship with the "store" tag so developer switches are gone. |
| Copycat (4.1): "Don't simply copy the latest popular app" [A19] | The game has its own art, names and systems. Keep it that way in the store text too. |
| Wrong age rating (2.3.6) | Answer as in 5.2. |

If Apple rejects: answer in App Store Connect, fix, resubmit. "Submit only one appeal per submission"
if you think they are wrong [A8].

### 5.9 One open legal point: age laws in some places

Apple now shares a player's age range with apps in places whose law demands it. Apple's Q&A says:
"In regions where legally required, you need to check the age of the people using your app with
the Declared Age Range API." and "For questions about your compliance obligations, consult your
legal counsel." [A29] Apple's news names Texas, Utah and Louisiana in the United States, plus rules
in Brazil, Australia and Singapore [A24]. I found no Godot support for this Apple function and no
official statement on whether a small offline game must use it (NOT CONFIRMED). Raise it with a
lawyer before a wide release, or at the latest before adding purchases.

---

## 6. If you add in-app purchases later

### 6.1 What Apple requires

1. **Use Apple's purchase system.** "If you want to unlock features or functionality within your
   app, (by way of example: subscriptions, in-game currencies, game levels ...), you must use
   in-app purchase." [A19] Apple's system is called StoreKit.
2. **Show chest odds before the purchase.** "Apps offering 'loot boxes' or other mechanisms that
   provide randomized virtual items for purchase must disclose the odds of receiving each type of
   item to customers prior to purchase." [A19] The game already prints odds on its chests. Keep
   them visible before the buy button, for every chest and for the wheel.
3. **Bought currency never expires, and purchases can be restored.** "Any credits or in-game
   currencies purchased via in-app purchase may not expire, and you should make sure you have a
   restore mechanism for any restorable in-app purchases." [A19] In practice: a "Restore
   Purchases" button in Settings for anything bought once and kept (a premium pass, a starter
   pack). Used-up crystals are not restorable.
4. **Purchases are reviewed too.** "make sure they are complete, up-to-date, visible to the
   reviewer and functional." [A19]
5. **A second agreement.** "To sell your apps on the App Store or offer In-App Purchases, the
   Account Holder must sign the Paid Apps Agreement." [A30] It comes with tax and bank forms.
   (The page I read links to them but does not spell out that they must be complete first:
   NOT CONFIRMED, though that is how it has always worked.)
6. **Apple's cut.** The Small Business Program gives "a reduced commission rate of 15% on paid
   apps and Apple In-App Purchases". "developers new to the App Store, can qualify" [A31]. You
   enrol separately.
7. **Age rating changes.** Loot boxes become a clear "Yes". Brazil then shows 18+ and Australia
   16+ (section 5.2).
8. **EU trader status** becomes a clear "yes, trader" (section 5.6).

### 6.2 Is there a StoreKit plugin for Godot 4?

- **Official.** The Godot project keeps a repository of iOS plugins that includes an in-app
  purchase plugin (a game reaches it under the name "InAppStore") [D12]. It is source code. Its
  README gives build commands for Godot 4.x and says "master branch is the current development
  branch and can introduce breaking changes" [D12]. Building it needs a Mac. The Godot 4.7 manual
  no longer has a page that explains using it. Only "Creating iOS plugins" remains [D13]. I could
  not confirm ready-made downloads or which StoreKit generation it uses (NOT CONFIRMED).
- **Community.** Godot's Asset Library lists several newer plugins built on Apple's current
  "StoreKit 2", for example one cross-platform purchases plugin (listed for Godot 4.3 and later,
  with releases in 2026), and two StoreKit-only plugins [X2]. I read only the listings, not the
  code. None is official.
- **Bottom line.** There is no official, install-and-go StoreKit plugin for Godot 4.7. Plan a few
  days to pick a community plugin, test purchases in Apple's sandbox, and keep the purchase code
  behind one small wrapper so the plugin can be swapped. The game stays GDScript. The plugin is a
  ready-built add-on file.

---

## 7. Timeline, from "no Apple account" to "live"

Waiting times are marked **WAIT**. Durations without a source are my estimates.

| When | What | Who |
|---|---|---|
| Day 0 | Create or pick your Apple Account. Turn on two-factor authentication. Enrol and pay 99 USD [A2]. | You |
| **WAIT** 1 to 3 days | Apple confirms the membership. Contact them after 24 hours of silence [A2]. Longer if they ask for photo ID. | Apple |
| Day 2 to 4 | In App Store Connect: accept the agreement, request API access (**WAIT**, "case-by-case" [A6]), create the API key, register the bundle ID, create the app record with the name. | You |
| Day 3 to 8 | Set up the GitHub workflow. Expect 2 to 5 working days of trial and error on signing. | Me, with your secrets |
| Day 8 | First build reaches TestFlight. **WAIT** minutes to an hour for processing (Apple gives no figure [A5]). | Apple |
| Week 2 | Play on a real iPhone. Fix iOS-only things: home bar, texts, the items in 4.6, heat and speed. Two or three more builds. | Both |
| Week 2 to 3 | Store page: screenshots, description, privacy page online, age rating, privacy label, trader status. | You, with my drafts |
| Submit | **WAIT** "50% ... in less than 24 hours and 90% in less than 48 hours" [A8]. | Apple |
| If rejected | Fix and resubmit. Allow 1 or 2 rounds, 1 to 2 days each. Common for a first app. | Both |
| Approved | Release. "it can take up to 24-hours for your app to appear on all selected storefronts." [A19] | Apple |

Total: **3 to 5 weeks** is realistic. **About 10 days** if nothing goes wrong.

For each later update: raise the build number, press the button, test on TestFlight, write "What's
New", submit, **WAIT** 1 to 2 days. Apple notes that for apps already on the store, "bug fixes will
not be delayed over guideline violations except for those related to legal or safety issues" [A19].

Each year: pay the 99 USD again. What happens to the app if the membership lapses is NOT CONFIRMED
from the pages I read. Assume it leaves the store.

---

## 8. Things only you can do, in the order to start them

Nobody else may do these. They involve your identity, your money or a legal promise in your name.

1. **Apple Account.** Your own email, your own phone number for the sign-in codes, your legal name.
   Never share the password or a code.
2. **Enrol in the Apple Developer Program** as an individual and pay 99 USD with your own card
   [A2]. Show photo ID if Apple asks. Start this first. It is the longest wait.
3. **Accept Apple's agreements** in App Store Connect. Only the Account Holder (you) can [A30].
4. **Request access to the App Store Connect API**, then create the team key. Download the .p8 file.
   It can be downloaded only once [A6]. Keep a safe copy.
5. **Put the three key values into GitHub Secrets yourself.** Do not send them to anyone, and not
   into a chat.
6. **Decide the permanent things**: the bundle identifier (it cannot change after the first upload
   [A15]), the store name, iPhone only or iPad too.
7. **Get an iPhone for testing**, install TestFlight, accept the test invitation.
8. **Publish two web pages you control**: a privacy policy and a support page with real contact
   details [A27]. Choose the support email.
9. **Make the legal declarations** in App Store Connect: the privacy answers, the age rating
   answers, the encryption answer, the content rights statement, the EU trader status [A28].
   I can draft every answer. You must be the one who confirms them.
10. **Choose countries and price** (free). Leave out mainland China and Vietnam at first.
11. **Press "Submit for Review"**, and answer Apple's messages if they write.
12. **Pay for GitHub build minutes** only if the free allowance ever runs out. Keep the repository
    private.
13. **Later, for purchases**: sign the Paid Apps Agreement, fill in the tax forms and bank account
    [A30], enrol in the Small Business Program [A31].
14. **Legal advice** on the age-law point in 5.9, when you get near a wide release or purchases.

---

## 9. What I could not confirm from an official source

1. Prices at MacinCloud and Scaleway. Their pricing pages refused to load for me. The figures come
   from third-party pages.
2. The hourly price of an AWS Mac. The official page states only the 24-hour minimum.
3. The price of a used M1 Mac mini.
4. How long individual enrolment takes. Apple says only to contact them after 24 hours.
5. How long Apple takes to approve the API access request.
6. The date Xcode 27 becomes mandatory. Not on Apple's requirements page yet.
7. That App Review accepts OpenGL ES apps. No rule against it, no promise for it, no removal date.
8. That the Compatibility renderer uses Apple's OpenGL ES on iOS. Godot's pages imply it but never
   say it in one sentence.
9. Godot 4.7's default "minimum iOS version".
10. That `get_display_safe_area` is filled in on iOS. Expected, but I did not see the sentence.
11. The workflow sketch in 3.3. It has not been run. The Godot download file names for 4.7.2 and
    the minutes per build are unchecked.
12. The privacy manifest reason codes in 4.3.
13. The exact label text "Data Not Collected".
14. How Apple classifies chests bought with earned currency, and a prize wheel with paid spins.
15. Whether the United States state age laws oblige this game, and Godot support for Apple's age
    function.
16. The official Godot purchase plugin's state: ready-made downloads, StoreKit generation. The
    community plugins were not inspected.
17. That tax and bank forms must be finished before purchases can go live (not spelled out on the
    page I read).
18. Whether the Xcode 27.1 "Invalid Signature" upload problem has been fixed.
19. Whether Xcode Cloud can be set up with no Mac at all. Apple's page says to start in Xcode.
20. Official Godot support at Codemagic or Bitrise.
21. What happens to a live app when the yearly membership is not renewed.
22. The forum posts cited as [A12] and [X1]. I saw them as search summaries and did not open them.
    (The two threads with Apple engineer replies, [A13] and [A21], I did read.)
23. Apple's "iOS 13 or later" rule and the Xcode 27 rows are quoted as the pages showed them today.
    I did not cross-check them against a second Apple page.

---

## 10. Sources

Apple (official)

- [A1] Upcoming requirements: https://developer.apple.com/news/upcoming-requirements/
- [A2] Program enrollment: https://developer.apple.com/help/account/membership/program-enrollment/ and https://developer.apple.com/support/enrollment/
- [A3] Enrolling in the Apple Developer app: https://developer.apple.com/help/account/membership/enrolling-in-the-app/
- [A4] Xcode versions and the macOS each needs: https://developer.apple.com/support/xcode/
- [A5] Upload builds: https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/
- [A6] App Store Connect API keys: https://developer.apple.com/help/app-store-connect/get-started/app-store-connect-api/
- [A7] TestFlight: https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/ and https://developer.apple.com/testflight/
- [A8] App Review: https://developer.apple.com/distribute/app-review/
- [A9] Xcode Cloud: https://developer.apple.com/xcode-cloud/
- [A10] Macs that run macOS 27: https://support.apple.com/127255
- [A11] Apple talk "Distribute apps in Xcode with cloud signing" (2021): https://developer.apple.com/videos/play/wwdc2021/10204/
- [A12] Apple developer forum threads on signing and uploading from build machines (community reports, not rules; seen as search summaries only): https://developer.apple.com/forums/thread/756119 , https://developer.apple.com/forums/thread/756929 , https://developer.apple.com/forums/thread/771841
- [A13] Forum thread "Invalid Signature" (Godot 4.7.2, Xcode 27.1), with Apple engineer replies: https://developer.apple.com/forums/thread/855725
- [A14] Technote TN3192, the full-screen key: https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key
- [A15] App information reference: https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/
- [A16] Privacy manifest files: https://developer.apple.com/documentation/bundleresources/privacy-manifest-files
- [A17] Describing use of required reason API: https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api
- [A18] Screenshot specifications: https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications/
- [A19] App Review Guidelines (last updated 16 October 2026): https://developer.apple.com/app-store/review/guidelines/
- [A20] OpenGL ES documentation (deprecated in iOS 12.0): https://developer.apple.com/documentation/opengles
- [A21] Forum thread "Metal, Vulkan, OpenGL & Godot" (April 2026), with Apple engineer replies: https://developer.apple.com/forums/thread/824902
- [A22] App privacy details: https://developer.apple.com/app-store/app-privacy-details/
- [A23] Age ratings values and definitions: https://developer.apple.com/help/app-store-connect/reference/age-ratings-values-and-definitions/
- [A24] News, 24 February 2026, age requirements in Brazil, Australia, Singapore, Utah, Louisiana: https://developer.apple.com/news/?id=f5zj08ey
- [A25] Complying with encryption export regulations: https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations
- [A26] Overview of export compliance: https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance/
- [A27] Platform version information (description, keywords, support URL, review notes): https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/
- [A28] EU Digital Services Act trader requirements: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/
- [A29] Age assurance developer Q&A: https://developer.apple.com/support/age-assurance/
- [A30] Sign and update agreements: https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements/
- [A31] App Store Small Business Program: https://developer.apple.com/app-store/small-business-program/

Godot (official)

- [D1] Exporting for iOS (4.7): https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html
- [D2] iOS export options reference: https://docs.godotengine.org/en/stable/classes/class_editorexportplatformios.html
- [D3] Exporting projects, command line: https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html
- [D4] Data paths: https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- [D5] DisplayServer reference (safe area): https://docs.godotengine.org/en/stable/classes/class_displayserver.html
- [D6] Engine source, shared Apple export code: https://github.com/godotengine/godot/blob/master/editor/export/editor_export_platform_apple_embedded.cpp
- [D7] Engine source, the iOS Info.plist template: https://github.com/godotengine/godot/blob/master/misc/dist/apple_embedded_xcode/godot_apple_embedded/godot_apple_embedded-Info.plist
- [D8] Engine source, iOS export plugin: https://github.com/godotengine/godot/blob/master/platform/ios/export/export_plugin.cpp
- [D9] Overview of renderers: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- [D10] System requirements: https://docs.godotengine.org/en/stable/about/system_requirements.html
- [D11] Internal rendering architecture: https://docs.godotengine.org/en/4.7/engine_details/architecture/internal_rendering_architecture.html
- [D12] Official iOS plugins repository: https://github.com/godotengine/godot-ios-plugins
- [D13] iOS plugins section of the manual: https://docs.godotengine.org/en/stable/tutorials/platform/ios/index.html

GitHub (official)

- [G1] Billing for GitHub Actions: https://docs.github.com/en/billing/concepts/product-billing/github-actions
- [G2] GitHub-hosted runners: https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- [G3] Runner images list: https://github.com/actions/runner-images/blob/main/README.md
- [G4] Actions limits: https://docs.github.com/en/actions/reference/limits
- [G5] What is on the macOS 26 image: https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md
- [G6] Installing an Apple certificate on macOS runners: https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications

fastlane (official)

- [F1] App Store Connect API in fastlane: https://docs.fastlane.tools/app-store-connect-api/
- [F2] fastlane on GitHub Actions: https://docs.fastlane.tools/best-practices/continuous-integration/github/

Prices (vendor pages)

- [P1] MacStadium: https://www.macstadium.com/pricing
- [P2] AWS EC2 Mac: https://aws.amazon.com/ec2/instance-types/mac/
- [P3] Codemagic: https://codemagic.io/pricing/
- [P4] Bitrise: https://bitrise.io/pricing
- [P5] Apple refurbished Mac mini (US): https://www.apple.com/shop/refurbished/mac/mac-mini

Community pages (not official, used only where marked)

- [X1] Godot forum threads on iOS export trouble (seen as search summaries only): https://forum.godotengine.org/t/godot-4-6-2-xcode-26-4-physical-ios-device-launch-fails/138380 and https://forum.godotengine.org/t/error-trying-to-export-to-ios/132918
- [X2] Godot Asset Library listings for purchase plugins: https://godotengine.org/asset-library/asset/4627 , https://godotengine.org/asset-library/asset/4096 , https://godotengine.org/asset-library/asset/5276
