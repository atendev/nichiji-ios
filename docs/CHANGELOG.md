# Changelog

All notable changes, ordered newest-first. Every commit gets a version bump.

---

## v1.0.0
- Prepare the App Store build. Add a privacy manifest (no tracking, no data collected, App Group and app `UserDefaults` reasons) to the app and the widget, App Store export options, a `make appstore` target that archives Release, and an `appstore` CI input that uploads it. Bump the version to 1.0.0 and refresh the EDRDG data to 2026-11-27. Add the support and privacy site in `site/` as a Cloudflare Worker for nichiji.com, not yet deployed. The listing gets the 6,407 kanji count and the Draw and Scan review notes, pending the user's final review. The search dataset test now expects 19,017 words after the JMdict refresh. Add `make screenshots` and a manual `Screenshots` workflow that take six of the seven 6.9" App Store screenshots on a CI simulator (the lock screen widget shot is taken by hand on a phone): a `Screenshots` build configuration (Release plus a `SCREENSHOTS` flag, in no shipping build) seeds a fixed learner and clock, and a UI test attaches one PNG per shot, checked at 1320 × 2868. Nothing was built or run on the Linux host; CI is the check. Not tagged

## v0.40.2
- Collapse groups in the Known kanji picker, now that it lists every level. Each group header has a chevron button that hides or shows its kanji, with Expanded or Collapsed for VoiceOver, as in Dictionary. Select all stays a separate button beside it. Groups start expanded and the collapsed set is not saved. Onboarding's Known kanji step uses the same picker and gets the same headers. Nothing was built or run on the Linux host; CI is the check. Not tagged

## v0.40.1
- Fix four things from a device run. The first onboarding slide, Welcome to Kanji style, moved at an angle because the progress header was inserted mid-slide and shrank the pager; the header's space is now kept on Welcome, hidden. The Serif and Gothic cards no longer rewrap their text when picked, since the checkmark's space is always reserved. The Known kanji picker lists every level instead of only the learner's level and easier ones, as one flat lazy list of tile rows like Dictionary browse; `KnownKanjiScope` and its tests are gone. The stroke start dot is smaller (radius 2.75 viewBox units, from 4.5 with a 6-unit halo) and draws on top of the current stroke on the card and in the stroke player. Nothing was built or run on the Linux host; CI is the check. Not tagged

## v0.40.0
- Honour the iPhone's Bold Text setting. With it on, every interface font steps one weight up in the app and the widgets: Regular to Medium, Medium to Bold, and Bold stays Bold because it is the heaviest bundled file. The font tokens read a new `BoldTextStore`, so views re-render when the setting changes. The app seeds the store at launch and `honoursBoldText()` keeps it in step with the `legibilityWeight` environment value. The widget root uses `honoursBoldTextInWidget()`, which sets the store while its body runs, because `onChange` cannot be relied on in a widget snapshot. The app saves the last Bold Text value it saw in the App Group `UserDefaults` and reloads the widget timelines when the value changes. A toggle made while the app was closed reaches the widgets at their next timeline render, or at the next app launch if that comes first. Typed search text steps from Regular to Medium. The big kanji fonts are unchanged. Nothing was built or run on the Linux host; the widget path needs a device check. Not tagged

## v0.39.0
- Add a kanji style setting and heavier English text. Settings gains a `Kanji style · Serif` row that opens a screen with a serif and a gothic card, each showing 直, and onboarding gains a step after Welcome with the same two cards (serif preselected). The style changes the big kanji displays, the Practice guide and the home screen and lock screen widgets; kanji inside interface text stay as they are. The choice lives in the App Group `UserDefaults` and the app reloads the widget timelines when it changes. Existing learners keep serif. Gothic draws in the system Japanese font (Hiragino Sans W3), not a bundled Zen Kaku Gothic New with kanji: that file adds about 2 MiB to the app and again to the widget, which puts the widget bundle at 11.1 MiB (5.1 MiB data, 6.0 MiB fonts) against the 8 MiB Shared budget. With the fallback the widget bundle is 9.18 MiB with fonts counted (9.12 MiB before this change, plus the Bold file); the budget check in `build.py` counts dataset files only. English text now picks its font file by weight, so the 32 pt and 64 pt numbers draw in a new `ZenKakuGothicNew-Bold` (69 KB) instead of Regular, and body and callout use Medium. The "weights at most 500" rule and its clamp are gone. Not tagged

## v0.38.1
- Draw kanji with Japanese glyph shapes on a phone set to English. Shippori Mincho and Zen Kaku Gothic New (Regular and Medium) are now bundled as subset files in the app and the widget, and `UIAppFonts` registers them in both, so the design-token fonts no longer fall back to the system font. A shared `japaneseTypesetting()` modifier tags system-font text as Japanese at the app root and the widget root. The Dictionary search field's typed text uses a new `nichijiTypedBody` font whose fallback list names Hiragino Sans, since a UIKit-backed field takes its kanji fallback from the device language. `BundledFontsTests` checks each face is registered and that typed kanji fall back to Hiragino Sans. 直, 骨 and 角 were checked on a device. Not tagged

## v0.38.0
- Collapse Dictionary levels and stop the browse list jumping back up. Each level header is now a button that hides or shows its kanji, with a chevron and Expanded or Collapsed for VoiceOver. The browse list is one flat lazy list of fixed-height rows instead of a lazy grid nested in a lazy stack, whose guessed heights made the scroll offset snap to the top. Not tagged

## v0.37.1
- Upload to TestFlight only when asked. CI's new `testflight` input is off by default, so a plain run only tests. Under a wayfinder master session, children skip CI, the master tests each merged batch, and only its final run at session end uploads. Not tagged

## v0.37.0
- Ship device builds through TestFlight instead of sideloading. `project.yml` sets team `68DPHWR5V5`, adds an Internal configuration (Release plus the `DEV_UNLOCK` flag), signs Internal and Release manually with the `Nichiji App Store` and `Nichiji Widget App Store` profiles because automatic signing refuses a distribution identity on archive, and declares no non-exempt encryption. The app gets its icon: an `AppIcon` asset catalog with the light and dark brand icons rendered from `docs/design-system/assets/Brand`, since App Store validation rejects a bundle without one. The widget's version and build number now follow the app's. CI's `testflight` job replaces the unsigned IPA job: it imports the Apple Distribution certificate and both profiles from secrets, archives Internal with the run number as the build number, and uploads an internal-testers-only build with the App Store Connect API key. `make ipa` becomes `make testflight`, and `tools/signing/testflight-wizard.sh` makes the certificate, the profiles and their secrets. Not tagged

## v0.36.1
- Stagger the first reviews of kanji marked known. Marking a whole level, from onboarding, the known-kanji picker or a level pick, no longer puts every mark in the same day's review. A batch comes due ten kanji a day starting on the day it is marked, in sorted kanji order, and kanji already in study do not take a slot. A single hand mark from kanji detail stays due today, and a later level pick starts its own batch today. Not tagged

## v0.36.0
- Add the Jinmeiyō and Hyōgai levels to the app. Both level ladders now end with Jinmeiyō ("Name kanji") and Hyōgai ("Beyond the lists"), in onboarding, Settings, the known-kanji picker, Dictionary browse, the level footers and Stats. On the JLPT ladder Jinmeiyō holds the 559 kanji with no N-level; on the Jōyō ladder it holds all 806. Hyōgai holds the 3,465 others. Every kanji sits on exactly one rung per ladder. The study pool now reads index entries, so the widget decodes one record for a Hyōgai kanji. The Details card gets a Classification row. The 32 Jinmeiyō kanji with no stroke SVG show "No stroke order for this kanji" in detail, Practice and handwriting matching instead of an empty pad. The Sources totals follow the bundle. `DictionarySearchIndexCostTests` logs the search-index build time and memory. Not tagged

## v0.35.2
- Fix the dataset contract counts after the fold. 1,282 kanji have no example word, 4,024 have no JLPT level, and none lacks an English meaning, since all 25 that did were compatibility ideographs.

## v0.35.1
- Fix the kanji dataset and handwriting ranking after the Jinmeiyō and Hyōgai merge. The generator now folds the 57 KANJIDIC2 compatibility ideographs (U+F9xx and U+FAxx) into their unified twin, since Swift compares them as equal and the id set collapsed to 6,407. The bundle is 6,407 kanji: 2,136 Jōyō, 806 Jinmeiyō and 3,465 Hyōgai, and 32 Jinmeiyō lack a stroke SVG. The handwriting matcher adds a rarity prior of 0.02 per classification step, so a common kanji beats a rare look-alike over the 6,375 templates.

## v0.35.0
- Generate the Jinmeiyō and Hyōgai kanji. `make dataset` now builds 6,464 kanji: the 2,136 Jōyō, 863 Jinmeiyō (every KANJIDIC2 grade 9 or 10 kanji) and 3,465 Hyōgai (the other JIS X 0208 kanji). Every record and index entry gains `classification` (`joyo`, `jinmeiyo`, `hyogai`), decoded by the new `KanjiClassification`. The list is now ordered by frequency, then common-word count, then strokes, then code point. 89 Jinmeiyō kanji ship with no stroke SVG, and 93 new KanjiVG stroke-count mismatches join the allow-list. The size budgets rise to 8 MB Shared and 24 MB app (5.1 and 16.8 MiB now), words.json grows to 19,025, and 1,339 kanji have no example word. The app does not offer the new levels yet, so Dictionary browse lists them in its last Jōyō group until the app ticket lands

## v0.34.1
- Fix known kanji in onboarding. The Known kanji step now marks the easier levels each time it becomes the active step, since the pager built it before the learner picked a level and it never re-ran. Saying you know a kanji, by level, in the picker or on the detail page, now starts it learning and due today so it shows in flashcards, instead of putting it at known. The detail page's quiet "I know this" is now a primary "Start learning this kanji" button at the bottom, with "Stop learning this kanji" to undo it before the first review. The You screen's Known count now counts only kanji that reached the known stage. Kanji marked known before this change stay as they are.

## v0.34.0
- Fit library and cropped photos on the frozen photo screen. A camera shot still fills the screen; a library photo, and any crop (a cropped shot included), is now shown whole at its own shape, centred on the camera base, so a square or landscape photo is no longer zoomed in to the full height with its sides cut off. The boxes, their tap targets, the scan sweep and the Highlights layer use the same photo rect in both modes. Pan and zoom now treat the photo's own rect as 1x: a letterboxed photo cannot be panned into its bars, and a filled shot's cut-off sides can now be reached by zooming in. The geometry is `PhotoFit.photoFrame` and `PhotoOrigin.fitMode`, covered by `PhotoFitModeTests`.

## v0.33.0
- Pan and zoom the frozen photo. Pinch zooms from 1x to 4x about the pinch point, a drag pans while zoomed and cannot take a photo edge inside the screen, and a double-tap toggles between 1x and 2.5x. The kanji boxes, their 44 pt tap targets and the Highlights toggle follow the zoom, and a box tap still opens detail (it waits out the double-tap window). Zoom waits for the sweep to settle, rides on top of the sheet's peek, half and full pose, and resets on a new photo and after a crop rescan. Reduce Motion snaps the double-tap. The geometry is `PhotoZoom`, covered by `PhotoZoomTests`.

## v0.32.0
- Fix the Crop photo fit and drag the whole frame. Crop draws the photo whole at its own shape, centred, with the frame and corners on the visible photo, for portrait, square and landscape photos alike. Dragging inside the frame now moves it without resizing, stopping at the photo's edges, and the corners still resize. VoiceOver gets four "Move frame" actions. The hint now reads "Drag the corners to resize the frame, or drag inside it to move it". Crop now covers the whole screen as a full-screen cover, so the photo fits the screen and not the scan screen's layout. Close ticket 082

## v0.31.0
- Build Save to Photos for the scanned photo. A labelled Save option joins Highlights at the top right of the frozen photo. It writes the current photo to Photos with add-only access (asked on the first tap) and shows a "Saved to Photos" toast with a green check for about 1.8 s, "Photos access is off" with Open Settings when access is denied, or "The photo couldn’t be saved." on a write error. Save is hidden for an uncropped library photo. `NSPhotoLibraryAddUsageDescription` is added, and the camera usage string, the Privacy screen, `DESIGN.md`, the listing and the policy draft now say the photo is saved only when you tap Save.

## v0.30.0
- Add Crop to the scanned photo. A labelled Crop option opens the photo at full size with the rest dimmed, a frame with thirds lines, and four draggable corner handles with 44 pt targets that VoiceOver can nudge. Done cuts the frame out, makes it the frozen photo and reads it again with the sweep; Cancel returns to the results. Crop also shows after an empty or failed read and works again on a cropped photo

## v0.29.0
- Build the scan results sheet. The photo now sits behind a sheet that rises to half about 1.9 s after the shutter and moves between peek, half and full by drag, snapping to the nearest state (a drag over 40 pt always moves one). Half and full show a 3-column tile grid with each kanji's short meaning and a NEW tag or a green check, a "New only" switch, and "Nothing new here…" when it empties the grid. Full brings the tab bar back and shows the "Scan" header with a photo row. Reduce Motion snaps with no animation. This replaces the old results panel
- Close ticket 079

## v0.28.1
- Silence the camera shutter and lock the app to portrait. Scan now grabs a frame from the live video feed instead of taking a photo capture, which skips the shutter sound iOS forces on phones sold in Japan and South Korea; the frame is turned upright and saved as a JPEG. A pending capture now resolves to nil if the session stops. The app supports portrait only on iPhone and iPad (iPad runs full screen) until a landscape layout exists

## v0.28.0
- Build the frozen photo, scan sweep and highlights. The shot now freezes full screen while a vermilion scan line sweeps down it with the pill "Scanning for kanji…", looping until the read is done and then finishing its pass as each kanji's box fades in. Every kanji found gets a red (new) or green (started) box, mapped from the image to the view under aspect-fill; a tap opens that kanji's detail, with at least a 44 pt tap region and the nearest box winning on overlap. X at top left removes the photo and returns to the camera, and a labelled Highlights option shows or hides the boxes (hidden after a Live Text read). Reduce Motion drops the line and crossfades the boxes. Crop and Save stay hidden until their tickets land
- Close ticket 078

## v0.27.0
- Build the scan entry and viewfinder. "Scan a kanji" now sits beside "Draw a kanji" under the Dictionary search bar (stacked at accessibility text sizes), and opens the camera by pushing it onto the Dictionary's navigation stack with the nav and tab bars hidden, instead of a full-screen cover. The viewfinder gets the design's corner-bracket reticle, hint pill, neutral shutter, library button, flash toggle and dark overlay colors, and the shutter flashes white for about 0.2 s (off under Reduce Motion). Kanji detail opened from a result keeps "Scan results" as its back label
- Close ticket 076

## v0.26.2
- Improve the handwriting matcher's accuracy. A stroke with no partner now costs 0.35 instead of 0.6, so a drawing with a stroke too many or too few ranks its kanji higher. On the 104 drawn samples the matcher moves from 79.8% to about 85.6% top-1 and from 92.3% to 94.2% top-5, and on the 30 whose stroke count differs from KanjiVG from 53% to 77% top-1. Each search does the same work per drawing, since the stroke window and assignment size are unchanged. The CI floor rises to 82% top-1 and 91% top-5, with a second floor of 70% and 80% for the mismatched drawings (30 drawings, so each is 3.3 points). The constant was picked on that one learner's fixture and sits on a plateau from 0.3 to 0.45, and no drawings from other learners exist yet to confirm it
- Close ticket 071

## v0.26.1
- Add the camera scan design package to `docs/ui-reference/camera/`, and replace the Dictionary and kanji detail reference sources with the package's edited copies
- Open tickets 075 to 081 to rebuild photo lookup to that design, with the release build now behind them

## v0.26.0
- Build the photo lookup camera. Photo lookup now opens Nichiji's own full-screen camera in place of the system picker, so one shutter tap reads the photo with no "Use Photo" step. The shot stays frozen behind a results panel with Retake, and the camera has tap to focus, a flashlight, a library button, and states for denied access and no camera
- Close ticket 074

## v0.25.0
- Build photo lookup. A Pro button under "Draw a kanji to search" opens a sheet that takes a photo or picks one, reads it on device with Vision and falls back to Live Text under four characters, and lists each bundled kanji found once in a grid under the photo. A tile opens kanji detail, and "New to you" hides started kanji. Locked taps open the paywall. `project.yml` gains the camera usage string
- Close ticket 073

## v0.24.7
- Update the privacy copy and label: with ML Kit gone, the five in-app lines, the listing's "Data Not Collected" row and description, and the privacy policy all stay true, so none change. The only leftover was a stale model-download comment in `DictionaryView`, now reworded
- Close ticket 069

## v0.24.6
- Remove ML Kit from handwriting search. The KanjiVG matcher is now the only recognizer, so opening "Draw to search" only loads its templates and nothing downloads. `MLKitHandwritingModel`, the `OnDeviceHandwritingModel` seam and its factory, the recognizer source and the Debug "Recognizer" footnote are gone, along with their tests and test double. New tests check that the templates load once and that the app's model loads the bundled templates
- Remove CocoaPods. The `Podfile` is gone, `make generate` runs only XcodeGen, `make build`, `test` and `ipa` use `Nichiji.xcodeproj` again, and CI no longer installs CocoaPods or prints `Podfile.lock`
- `DESIGN.md` drops the ML Kit privacy exception, the model download and the third-party SDK line. The matcher's accuracy floor stays at 76% top-1 and 89% top-5
- Close ticket 070

## v0.24.5
- Decide whether handwriting search keeps ML Kit: v1.0 drops ML Kit, runs handwriting search on the KanjiVG matcher alone and keeps "Data Not Collected". New tickets: "Remove ML Kit from handwriting search" (blocks the privacy copy ticket and the release build), "Improve the handwriting matcher's accuracy" and "Collect handwriting drawings from other learners". The copy and release build tickets drop their ML Kit work.
- Close ticket 068

## v0.24.4
- Find what ML Kit sends to Google: the SDK keeps ink on the device but sends Google diagnostics and a per-install ID by default, with no documented iOS opt-out, so "Data Not Collected" no longer holds. Findings and the replacement privacy label and copy are in `.plan/assets/ml-kit-privacy.md`. New tickets: "Decide whether handwriting search keeps ML Kit" and "Update the privacy copy and label".
- Close ticket 064

## v0.24.3
- Decide the Japanese localization: v1.0 ships in English only, for an English-reading learner in the Japan storefront, and every Japanese surface moves past v1.0. `CONTEXT.md` gains a Learner entry. A new ticket, "Check kanji glyphs outside the bundled fonts", blocks the release build in its place.
- Close ticket 062

## v0.24.2
- Git-ignore the `.claude/` folder, so Claude Code's local worktrees and settings stay out of commits.

## v0.24.1
- Start the sideloaded IPA with Pro already unlocked. The dev unlock defaulted to off, so the toggle had to be flipped by hand. The Settings toggle still turns it off, and Debug builds keep the old default.

## v0.24.0

- Fix "Draw a kanji to search" opening an empty sheet on the first tap once Pro is unlocked. `DictionaryView` now presents the sheet with `.sheet(item:)` over `DrawSearchPresentation`, so the sheet gets the model as its argument instead of reading separate optional state. The pad clears when the sheet closes, so the next open starts empty
- Picking a level marks every still-new kanji in the easier levels as known: JLPT N3 marks N5 and N4, and Jōyō grade 3 marks grades 1 and 2. Level picks are the onboarding Known kanji step, a level or system change in Settings, and Start on the level-complete screen. A daily order change or a custom pool edit marks nothing
- `KanjiProgress.wasHandKnown` tells hand marks from automatic ones. It defaults to true, so marks from v0.23 stay hand marks. Each level pick removes automatic marks outside its easier levels, so moving down frees the new level's kanji for Today. Hand marks stay. `LearnerStore.syncAutoKnown` and `AutoKnownLevels` do the work, and `ServiceContainer.applyLevelPick` runs it before the re-pick
- The onboarding step says easier levels are already marked, and its buttons wait until the marks are saved
- The Known kanji picker lists the learner's level and every easier one, in onboarding and in Settings alike: JLPT N3 lists N5, N4 and N3, and Jōyō grade 3 lists grades 1 to 3. With the custom pool active it lists every group. Typed search still reaches every level. `KnownKanjiScope` is now one rule, and `KnownKanjiPickerView` has no `scope` parameter
- Close ticket 066

## v0.23.0

- Add known kanji. A learner can mark kanji they already read, so Today starts at the first kanji they do not know. A marked kanji is stored as stage known with no review date and no log row, so it never makes a study day or a streak. `KanjiProgress.declaredKnownAt` tells it apart from a kanji that graduated through review
- Add the Known kanji picker: a skippable onboarding step after level selection (current level only), a "Known kanji" row in Settings > Learning (every group), and a text field that shows typed kanji exactly, or searches readings and meanings across every level so kanji outside the learner's level can be picked. Kanji already in study are dimmed
- Kanji detail gets "I know this" for new kanji and "Not known after all" for marked ones, which replaces Forget it for them
- Known counts apart from Learned: the You tiles, By level bars, Learned grid, Needs attention and the level-complete figure leave marked kanji out, and "Your kanji" shows "N learned · M known". Milestones still count logged learning only
- Close ticket 065

## v0.22.1
- Build the unsigned IPA with a `DEV_UNLOCK` flag so the sideloaded artifact shows the Settings dev unlock toggle. Debug builds keep it too; a signed App Store archive does not set the flag.

## v0.22.0

- Add handwriting search. A Pro "Draw a kanji to search" button under the Dictionary search bar opens the "Draw to search" sheet (pad, five matches, Undo, Clear), and a match fills the search bar. Locked, the button opens the paywall
- `HandwritingTemplateMatcher` ports the prototype KanjiVG matcher, with templates built at runtime from the bundled stroke SVGs. A CI test holds it to 76% top-1 and 89% top-5 on 104 drawn samples
- On device, ML Kit Digital Ink (`ja`) takes over once its model downloads, kept to shipped kanji, with the matcher as fallback. ML Kit comes through CocoaPods for devices only: `make generate` runs `pod install`, builds use `Nichiji.xcworkspace`, and CI installs CocoaPods

## v0.21.0

- Add the paywall: `PaywallView` opens only when a locked Pro feature is tapped. It names that feature first, lists all four, notes what stays free, and offers "Unlock for <price>" from StoreKit, "Restore purchases" and a Family Sharing note. Pending, unavailable, unverified and failed purchases each get a one-line note, a cancelled purchase shows nothing, and the sheet closes once Pro unlocks. `PaywallModel` and `PaywallCopy` hold the state and the copy
- Locked "Export history" now opens the paywall instead of staying disabled. The widget guide's Lock screen card gets "Unlock lock screen widgets" while locked
- Locked lock-screen widgets read "Nichiji Pro" / "Tap to unlock" and open the new `nichiji://pro` link, which closes Settings and shows the paywall over Today. Unlocked widgets still open Today
- Settings gets a Nichiji Pro section: status, "Restore purchases" with its result, and a Debug-only "Developer unlock" toggle. It never opens the paywall
- Close ticket 059

## v0.20.0

- Add the Pro purchase service: `StoreKitPurchaseService` buys, restores and refreshes the "Nichiji Pro" non-consumable (`com.aten.nichiji.pro`) on StoreKit 2, with no server or SDK. Only verified, unrevoked entitlements unlock, family-shared ones included. Every refresh writes the result to App Group `UserDefaults`, so Pro holds offline and through relaunch, and the widget reads the same value
- Add `ProAccessModel`, injected from `NichijiApp`: it starts from the cache, restores on launch, follows `Transaction.updates`, and reloads widget timelines when access changes. A Debug-only dev unlock sits on its own key
- Gate the Pro features: without Pro, the three lock-screen families show a small locked placeholder and History's "Export history" stays disabled. `ProFeature` also names photo lookup and handwriting search for their build tickets. The paywall comes next
- Add `Config/Nichiji.storekit` for local runs (scheme run action) and tests, including `SKTestSession` tests of product info, purchase, clear, restore and outside purchases. CI sets `TEST_RUNNER_NICHIJI_SKIP_STOREKIT_TESTS` to skip that suite, because the session returned no products there (cause unknown). The StoreKit-backed source has no CI coverage
- Close ticket 058

## v0.19.0

- Add the Sources screen: Settings > About gets a Sources row below Privacy, and the Level screen's JLPT footer opens the same screen. It shows the note that the JLPT has published no official kanji lists since 2010, one card per attribution with a 44 pt link row for each source and licence, and the snapshot dates, all read from the bundled `DATA-SOURCES.md`
- `DATA-SOURCES.md` ships in the app and the widget. The generator now writes markdown links for every source and licence, links Waller's CC BY to the tanos sharing page because it states no version, names Waller's vocabulary lists, counts the OpenJLPT-estimated kanji from the built records and adds a Snapshots section with ISO dates
- Close ticket 052

## v0.18.0

- Add the You tab: a "LEARNING SINCE" caption, six stat tiles (day streak, longest streak, kanji learned, reviews done, got-it rate, days studied), the streak freeze row (ready or used this week, hidden when the setting is off), the 12-week activity grid, By level bars for the active level system, the seven milestones with a seal or a lock and progress bar, and Needs attention
- Add Your kanji: a Learned grid and a lazily loaded History list by day, both opening the shared `KanjiDetailView`, and an "Export history" `ShareLink` that shares the CSV from a temp file once it is ready
- The level-complete screen shows "<level> complete", kanji learned, days taken and got-it rate, with "Start <next level>" switching the study pool in one tap and "Open Settings" beside it. Custom pools keep the old copy
- The Review header shows "N DAY STREAK", and the This week dots read "studied" to VoiceOver
- Add `SecondaryButton` and `SecondaryButtonStyle`, `HeaderCaption`, `StudyLevel.title` and `LevelSequence.preferences(starting:from:)`
- Close ticket 049

## v0.17.0

- Add the stats service: `StatsService` and a pure `StatsCalculator` compute every You tab number from the study log and progress. That covers the day streak and longest streak with the streak freeze (one forgiven miss per locale week, recomputed, never stored), the freeze row, kanji learned, reviews done, got-it rate, days studied, learning since, the 12-week activity grid, By level bars, the seven milestones, Needs attention and the learned list
- Add history grouped by day, the history CSV export (`nichiji-history-YYYY-MM-DD.csv`, UTF-8 with a BOM), level-complete figures and `LevelSequence` for the "Start <next level>" button
- `LearnerStore` gains `studyLog()` and `allProgress()`. Older rows with an empty day count under their timestamp's day through `StudyLogRecord.day(using:)`
- The Review tab's This week dots now mark study days (learned or reviewed) through the shared `StudyDay` rule
- The level milestone follows the level system with a Custom pool too, so a Custom Jōyō pool reads "Finish Grade 1"
- Close ticket 048

## v0.16.0

- Add the lock-screen widgets: `accessoryCircular` (kanji glyph, small check once learned), `accessoryRectangular` (kanji, meaning, featured word and kana, "Learned" row) and `accessoryInline` (`学 study, learning`). They join the existing widget, so they share its midnight timeline and `WidgetRefresher` reloads. The kanji is `widgetAccentable`; the rest is vibrant monochrome
- Every state is covered: assigned, learned, level complete and before onboarding. Taps are read-only and open Today through `nichiji://today`
- Replace the Settings widget guide's lock-screen placeholder with previews of the three families and a lock-screen step list
- Close ticket 051

## v0.15.0

- Add Dictionary search: a search bar above the browse grid reads the query by script (kanji, then kana, then Latin as romaji plus English), folds both sides with one `SearchFolding`, and ranks Kanji and Words by tier, field, frequency and the new JMdict `rank`. It runs about 150 ms after the last keystroke, off the main actor, over an in-memory `DictionarySearchIndex` built once on first Dictionary open ("Preparing search…" while it builds)
- Add the "Which kanji?" sheet for word rows with two or more distinct kanji; a word with one kanji opens its detail directly, and a word with none is not tappable
- Generator: add `rank` to each `words.json` record and the app-only `kanji-search.json` (full readings, romaji and meanings per kanji); the app set is now 8.14 MB of its 8 MiB budget, and `project.yml` bundles the new file
- Draw to search stays out of v1.0, so the Dictionary has no draw button
- Close ticket 046

## v0.14.0

- Replace the Dictionary placeholder with a browse grid of all 2,383 kanji, grouped by the active level system (N5 to N1, or grade 1 to Secondary plus a "Name kanji" group for the 247 jinmeiyō kanji). It is built from the index through `KanjiContentStore.indexEntries()` and `KanjiBrowseGrouping`, so no records are decoded
- Add the shared `KanjiDetailView`, pushed from a Dictionary tile: hero, Details, Example words, Stroke order and "Practice this kanji"
- Add Forget it on kanji detail and Today: a quiet control for kanji past `new` that confirms, then calls `ServiceContainer.forgetIt`, which resets through `ReviewService` and rebuilds reminders
- Share `KanjiGridTile` between the Dictionary grid and the custom kanji picker, and the Grade label between Today and detail
- Close ticket 045

## v0.13.3

- Fix the empty stroke order grid: a new `StrokePathParser` reads compact KanjiVG path data (packed commands and minus signs, `S`/`s` smooth curves), and each cell draws the whole kanji faintly, earlier strokes muted and the current stroke in ink, with the number inside the cell as in the mockup

## v0.13.2

- Make CI manual only: drop the push-to-`main` and version-tag triggers, keeping `workflow_dispatch`, and update `docs/workflow.md` and the README IPA note

## v0.13.1

- Set the Dictionary search rules: the query's script picks the mode, romaji folds on both sides, exact/prefix/substring tiers with English at word starts only, Kanji and Words sections ranked by tier, field and frequency, a "Which kanji?" sheet for word rows, and an in-memory index built on first Dictionary open from `words.json` and a new app-only `kanji-search.json`
- Add a Dictionary search paragraph to `DESIGN.md`; point ticket 046 at the decision, including the generator change
- Close ticket 044

## v0.13.0

- Add the Review tab: the due count with up to six due kanji tiles and an "About N minutes" estimate, Start review, a Session options link to Review settings, Your kanji stage counts with a stage bar, Coming up (tomorrow, in 2 to 3 days, next week) and This week review dots
- Add the full-screen review session: tap to flip, swipe or buttons after flipping, card types rotating through the enabled types, the example word, a speaker that plays the reading, autoplay on flip, "Practice this kanji" on the answer side, a settings button, forgotten cards repeated once at the end, and a "Review complete" summary. Finishing or closing after an answer rebuilds reminders
- Move the flashcard flip, tilt, swipe, badges and answer buttons into a shared `SwipeFlashcard`, which the onboarding demo now uses too
- Add `ReviewDeck`, `ReviewHomeSummary` and `ReviewSessionModel` with their tests; close ticket 043

## v0.12.1

- Remove the live `AVSpeechPronunciationService` unit test: CI's simulator has a broken voice database, so the voice lookup stalled for 94 to 257 seconds before passing. The mocked pronunciation tests still cover the service contract

## v0.12.0

- Add the Practice sheet: "Practice this kanji" on Today opens a bottom sheet (70% and large detents) with a tracing pad, a faint guide kanji behind a Guide toggle, Undo, Clear, a "N strokes drawn · M in the kanji" counter and the stroke order grid; dismiss by drag, tapping outside or Done
- Add `PracticePad` (unit-coordinate stroke recorder) and `PracticeTarget`, plus the shared `practiceSheet(target:)` presenter that the review session and kanji detail will reuse
- Make `StrokeOrderCardView.onPractice` optional: nil hides the button, and the button is now enabled when set
- Add `Font.kanjiGuide(size:)` and `PracticeSheetTests`; close ticket 042

## v0.11.0

- Load the generated dataset: `BundledKanjiContentStore` reads `kanji-index.json` once, decodes `kanji/<hex>.json` on demand with caching and reads `stroke-order/<hex>.svg` lazily in the app; a missing record or SVG throws `contentMissing`, and Today shows a "stroke diagram is unavailable" line instead of failing
- Add `count(for:)` to `KanjiContentStore` so onboarding and the Level screen count from the index; drop the hardcoded grade-count fallback
- Drop `KanjiEntry.strokePaths` and the `ExampleWord` `max*` fields; move `SeedKanjiDataset` into `NichijiTests`
- Show "N1 (est.)" in the Details row for estimated levels and add the Level footer "JLPT levels are unofficial community lists."
- Wire `Dataset/` into `project.yml` (index and records in the app and widget, SVGs and `words.json` in the app only) and remove the three "from memory" caveats from `design-notes.md`; close ticket 038

## v0.10.0

- Add the dataset generator in `tools/dataset/`: `make dataset-fetch` downloads pinned KANJIDIC2, JMdict, KanjiVG and N-level inputs into untracked `.cache/` and writes `sources.lock.json`; `make dataset` builds the committed `Dataset/` bundle offline and deterministically
- Commit the first bundle: 2,383 kanji records, the index, minified stroke-order SVGs, an app-only `words.json` and a generated `DATA-SOURCES.md`; budgets are checked at 2.2 MB shared and 7.0 MB for the app
- Add `KanjiEntry.isJLPTLevelEstimated`, `KanjiIndexEntry.frequencyRank` and the `KanjiIndex` wrapper, plus `DatasetContractTests` that decode the bundle and assert the grade and N-level counts
- Add `make dataset-test` to CI; close ticket 037

## v0.9.3

- Register the `nichiji` URL scheme: the Nichiji target gains an `info:` block (`Config/Nichiji-Info.plist`) with `CFBundleURLTypes`, so Safari and Shortcuts can open `nichiji://today` on Today through the existing `onOpenURL` (device check still due)
- Add `AppDeepLinkTests.bundleRegistersScheme`; close ticket 053

## v0.9.2

- Fix the UI launch smoke test: `testLaunchShowsPrimaryAction` waits up to 15 s for the shared `primaryButton` or Today's "Learned today" seal, replacing the stale `"title"` wait
- Add `NichijiUITests` to the `Nichiji` scheme so `make test` and CI run it; close ticket 056

## v0.9.1

- Doc: automate the Phase 5 ticket flow with a Haiku audit of the Requirements Report, a subagent grilling run with a click-to-approve answer check, and a one-click merge question that merges and deletes the branch

## v0.9.0 — ✅ Released
---

- Add the Review settings screen: a Settings row summarizing cards per session and order opens `ReviewSettingsView` with card types, order, session size, example word, repeat forgotten, and audio settings, saved to shared `UserDefaults` on every change
- Add display copy, chip labels and `settingsSummary` to the review preference types; share the settings section header, divider and toggle row helpers
- Extend `SettingsPreferencesTests` for the review settings round trip, the last-card-type rule, and the saved order and size driving the due queue; close ticket 041

## v0.8.0

- Add the review engine: `ReviewService` (in `ServiceContainer`) over a pure `ReviewScheduler` with the Leitner table, a day-granular due queue ordered and capped by review preferences, first-answer-per-session verdicts, and `gotItReview` / `forgotItReview` log rows under the session day
- Add `ReviewPreferencesSnapshot` in shared `UserDefaults` with the mock defaults; the last card type cannot be turned off
- Today's and the widget's Got it schedule the first review for tomorrow through `GotItAction`; Forget it clears `nextReviewAt` and `lastReviewedAt`, keeps counts, and logs its calendar day
- Reminder window: a learned day's first reminder reads "N kanji due for review" when kanji are due that day
- Add `ReviewServiceTests` and `TestReviewService`; close ticket 040

## v0.7.2

- Set the review scheduling rules: Leitner table (learning +1d, familiar +3d, `known` graduates out of the due queue), day-granular due, first answer per session decides, Forget it lives on kanji detail and returns the kanji to the pool, review settings adopt the mock defaults in shared `UserDefaults`, and the reminder window gains review-due copy
- Update `CONTEXT.md` (Review session, Due, known graduates) and the `DESIGN.md` reminder paragraph
- Decide the lock-screen widgets: all three accessory families (circular kanji glyph, rectangular adds meaning and featured word, inline one line), read-only with taps opening Today, and a lock-screen section with previews and steps in the Settings widget guide
- Update the `DESIGN.md` widget section; point tickets 040, 041, 043 and 051 at their closed decisions
- Close tickets 039 and 050

## v0.7.1

- Fix the v1.0 feature boundary: release work (App Store metadata, privacy manifest, signing, TestFlight), per-release dataset regeneration, the `nichiji` URL scheme and the You CSV export are in; handwriting recognition, stroke-order checking, Duo/two-pane, configurable widgets, the onboarding Custom option, review cap and furigana toggle are out
- Rewrite `DESIGN.md` Non-goals to the v1.0 boundary; chart tickets 053-056 (URL scheme, release build, App Store metadata, UI launch smoke test)
- Keep the UI test target as a state-independent launch smoke test wired into the scheme and CI
- Close tickets 034 and 035

## v0.7.0

- Open the app on Today when the learner taps either widget: `AppDeepLink` builds and parses `nichiji://today`, the widgets set it with `.widgetURL`, and `MainTabView` selects Today and closes Settings in `onOpenURL`. The medium widget's Got it button keeps its AppIntent
- Add `AppDeepLinkTests`; close ticket 032

## v0.6.2

- Mark Slices 1-5 and 8-11 `tested` in `PROGRESS.md` and drop the stale "Not yet built or run" notes
- Point the `DESIGN.md` status line at v0.6.0 and the v1.0 map
- Retarget stale TODOs in `LevelCompleteView`, `MainTabView`, `SettingsSheet`, `SettingsSupportViews` and `NichijiWidgetBundle` to the v1.0 tickets that replace them; close ticket 031

## v0.6.1

- Archive the finished MVP map to `.plan/archive/` and chart the v1.0 map: 22 tickets across housekeeping, the real dataset, Review and Practice, Dictionary, You, and lock-screen widgets
- Close the JLPT list research ticket (033): Jonathan Waller's CC BY lists, pinned through OpenJLPT, labelled as an unofficial estimate

## v0.6.0 — ✅ Released
---

- Add the `NichijiWidget` extension with `systemSmall` and `systemMedium` daily kanji widgets, a single-entry timeline that reloads at the next local midnight, and quiet level-complete and open-app placeholders
- Add the interactive "Got it" `MarkTodaysKanjiLearnedIntent`, which marks today learned, rebuilds reminders, and reloads timelines, via a shared `GotItAction`
- Add `WidgetRefresher` and reload widget timelines after level changes, onboarding completion, time-zone changes, and Today's Got it
- Share one Add Widget step list between onboarding and Settings, render the onboarding preview from the real small widget view, and turn the lock-screen guide into a post-MVP placeholder
- Embed the widget in `project.yml` with the App Group entitlement and shared sources, add `Config/*.entitlements`, and drop the invalid principal class from the widget `Info.plist`
- Extend `WidgetTimelineTests` and `OnboardingFlowTests`; close the Slice 11 implementation ticket (030)

## v0.5.2

- Close Slice 11 requirements ticket (029) via delegated HITL grilling subagent
- Document Slice 11 success criteria, scope boundary, anticipated TODOs, and planned tests for the WidgetKit extension
- Open implementation ticket 030: `Implement Slice 11: WidgetKit Extension`
- Update `docs/PROGRESS.md` marking Slice 11 in progress

## v0.5.1

- Rewrite Phase 5 of `docs/workflow.md` as an autonomous ticket run with subagent reports, a Haiku audit, CI handling, stop conditions, and a merge-before-next-ticket rule
- Limit the user-confirmation commit rule in `AGENTS.md` and `.plan/map.md` to Phases 0-4

## v0.5.0

- Add `ReminderPlanBuilder`, a pure planner for the rolling 7-day reminder window with kanji-led, missed-day, and generic copy
- Implement `SystemReminderScheduler` scheduling and cancelling on `UNUserNotificationCenter`, adding the new window before pruning stale `nichiji.reminder.` requests
- Add `ReminderRefresher` so background rebuilds never prompt for permission
- Rebuild reminders on settings, level, order, pool, onboarding, launch, foreground, Got it, and time-zone changes
- Add planner, refresher, and trigger tests in `ReminderSchedulerTests` and `OnboardingFlowTests`
- Close Slice 10 requirements and implementation tickets (026 and 028), open the Slice 11 requirements ticket (029)

## v0.0.12

- Configure `.swiftlint.yml` rules (`todo`, `line_length`, `identifier_name`, `large_tuple`) for project conventions and Phase 3 scaffolding
- Fix `orphaned_doc_comment`, `multiple_closures_with_trailing_closure`, `implicit_optional_initialization`, `redundant_sendable`, `for_where`, and `line_length` SwiftLint violations across app and test targets

## v0.0.11

- Close Slice 5 requirements and implementation tickets (017 and 018)
- Implement `AVSpeechPronunciationService` with `AVSpeechSynthesizerDelegate` and `@MainActor` isolation
- Implement Japanese voice availability check and kana-preferred utterance synthesis
- Add unit test coverage in `PronunciationServiceTests` verifying speech playback, fallbacks, stops, and error throwing
- Update `docs/PROGRESS.md` marking Slice 5 done and log reports in `docs/IMPLOG.md`

## v0.0.10

- Close Slice 4 requirements and implementation tickets (015 and 016)
- Implement `SystemDayProvider` with date formatting and next-midnight computation
- Implement `DefaultDailyKanjiService` with lazy rollover, pool filtering, and deterministic daily selection
- Make `LearnerPreferencesSnapshot` and `DailyKanjiWidgetSnapshot` public across modules
- Add unit test coverage in `DailyKanjiServiceTests` verifying rollover, idempotency, deterministic ordering, and widget snapshots
- Update `docs/PROGRESS.md` marking Slice 4 done and log reports in `docs/IMPLOG.md`

## v0.0.9

- Close Slice 3 requirements and implementation tickets (013 and 014)
- Implement `SwiftDataLearnerStore` conforming to `LearnerStore` using `@ModelActor`
- Make `LearnerModels` public and implement `DailyAssignmentSnapshot` actor boundaries
- Implement rollover rules marking past assigned rows as missed while keeping stage new
- Add unit test suite in `LearnerStoreTests` with an in-memory `ModelContainer`
- Update `docs/PROGRESS.md` marking Slice 3 done and log reports in `docs/IMPLOG.md`

## v0.0.8

- Close Slice 2 requirements and implementation tickets (011 and 012)
- Implement `BundledKanjiContentStore` with thread-safe caching and offline `SeedKanjiDataset`
- Add `KanjiIndexEntry` summary model to `KanjiContent.swift`
- Align `TestKanjiContentStore` double with `KanjiContentStore` protocol contracts
- Add test coverage in `KanjiContentStoreTests` validating lookups, filtering, stroke paths, and typed errors
- Update `docs/PROGRESS.md` marking Slice 2 done and log reports in `docs/IMPLOG.md`

## v0.0.7

- Close Slice 1 requirements and implementation tickets (009 and 010)
- Implement Washi and Sumi dynamic semantic colors, typography tokens with fallback, and Apple HIG layout metrics
- Add `.minTouchTarget()` and `.continuousCornerRadius(_:)` modifiers
- Add `DesignTokensTests` suite verifying layout targets, font instantiation, hex color parsing, and dynamic traits
- Update `docs/PROGRESS.md` marking Slice 1 done and log reports in `docs/IMPLOG.md`

## v0.0.6

- Close Phase 4 testing suite planning and specification tickets (007 and 008)
- Document Phase 4 verification architecture and test invariants in `docs/IMPLEMENTATION.md`
- Create test doubles (`TestDayProvider`, `TestKanjiContentStore`, `TestPronunciationService`, `TestReminderScheduler`) under `NichijiTests/TestDoubles/`
- Add Swift Testing test suite stubs under `NichijiTests/Suites/` and update `docs/IMPLOG.md`
- Advance Wayfinder map to Phase 5 Slice 1 (Design Tokens & Typography)

## v0.0.5

- Close Phase 3 planning and implementation tickets (005 and 006)
- Add design system tokens and reusable UI components under `Nichiji/DesignSystem/`
- Add view skeletons and navigation coordination under `Nichiji/Views/` for Onboarding, Today, Settings, and tab shell
- Add `NichijiWidget` target stub to `project.yml` and populate in-code TODO comments
- Initialize `docs/PROGRESS.md` with 11 vertical slices for Phase 5 implementation and advance Wayfinder map to Phase 4

## v0.0.4

- Close the Phase 2 service interfaces and reminder-widget contracts tickets
- Define Phase 2 service protocols, `DailyAssignmentSnapshot`, `NichijiError`, and `ServiceContainer` stubs under `Nichiji/Services/`
- Document Phase 2 interfaces in `docs/IMPLEMENTATION.md` and update `docs/DESIGN.md`, `CONTEXT.md`, and `docs/IMPLOG.md`

## v0.0.3

- Close the verified kanji and stroke dataset research ticket

## v0.0.2

- Define Phase 1 data models for bundled kanji content, AppStorage preferences, SwiftData learner records, and navigation/widget snapshots
- Record the missed-day rollover rule returning unlearned daily kanji to the study pool with the missed-day reminder copy
- Initialize the Wayfinder `.plan/` map and close Phase 0 and Phase 1 planning tickets

## v0.0.1

- Approve Phase 0 design in `docs/DESIGN.md`
- Add workflow documentation skeletons (`docs/DESIGN.md`, `docs/IMPLEMENTATION.md`, `docs/PROGRESS.md`, `docs/IMPLOG.md`, `docs/CHANGELOG.md`, `CONTEXT.md`)
